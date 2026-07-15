codeunit 50101 "Bank Recon Export CU"
{
    procedure ExportReconciliation(ReconHeader: Record "Bank Acc. Reconciliation")
    var
        ExcelBuffer: Record "Excel Buffer";
        BankLine: Record "Bank Acc. Reconciliation Line";
        LedgerEntry: Record "Bank Account Ledger Entry";

        RowNo: Integer;

        TotalBank: Decimal;
        TotalLedger: Decimal;

        AppliedTotal: Decimal;
        TotalDifference: Decimal;

        StatusText: Text;

        BankActive: Boolean;
        LedgerActive: Boolean;
    begin
        ExcelBuffer.DeleteAll();
        RowNo := 1;

        // ===== TITLE =====
        AddCell(ExcelBuffer, RowNo, 1, 'Bank Reconciliation Report', true, false);
        RowNo += 2;

        // ===== LEGEND =====
        AddCell(ExcelBuffer, RowNo, 1, 'Legend:', true, false);
        RowNo += 1;
        AddCell(ExcelBuffer, RowNo, 1, 'MATCHED = OK', false, false);
        RowNo += 1;
        AddCell(ExcelBuffer, RowNo, 1, 'UNMATCHED = Needs Review', false, false);
        RowNo += 2;

        // ===== HEADER INFO =====
        AddCell(ExcelBuffer, RowNo, 1, 'Bank Account No.', true, false);
        AddCell(ExcelBuffer, RowNo, 2, ReconHeader."Bank Account No.", false, false);
        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'Statement No.', true, false);
        AddCell(ExcelBuffer, RowNo, 2, ReconHeader."Statement No.", false, false);
        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'Statement Date', true, false);
        AddCell(ExcelBuffer, RowNo, 2, Format(ReconHeader."Statement Date"), false, false);
        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'Statement Ending Balance', true, false);
        AddCell(ExcelBuffer, RowNo, 2, ReconHeader."Statement Ending Balance", false, false);

        RowNo += 2;

        // ===== TABLE HEADER =====
        AddCell(ExcelBuffer, RowNo, 1, 'Bank Date', true, false);
        AddCell(ExcelBuffer, RowNo, 2, 'Bank Description', true, false);
        AddCell(ExcelBuffer, RowNo, 3, 'Bank Amount', true, false);

        AddCell(ExcelBuffer, RowNo, 4, '', false, false); // space

        AddCell(ExcelBuffer, RowNo, 5, 'Ledger Date', true, false);
        AddCell(ExcelBuffer, RowNo, 6, 'Ledger Description', true, false);
        AddCell(ExcelBuffer, RowNo, 7, 'Ledger Amount', true, false);

        AddCell(ExcelBuffer, RowNo, 8, '', false, false); // ✅ GAP COLUMN
        AddCell(ExcelBuffer, RowNo, 9, 'Bank Status', true, false); // ✅ STATUS COLUMN

        RowNo += 1;

        // ===== FILTERS =====
        BankLine.SetRange("Statement No.", ReconHeader."Statement No.");
        LedgerEntry.SetRange("Bank Account No.", ReconHeader."Bank Account No.");
        LedgerEntry.SetRange("Posting Date", 0D, ReconHeader."Statement Date");
        LedgerEntry.SetRange(Open, true);

        BankActive := BankLine.FindFirst();
        LedgerActive := LedgerEntry.FindFirst();

        // ===== MAIN LOOP (FINAL CLEAN VERSION)
        while BankActive or LedgerActive do begin

            if BankActive then begin
                // ---- BANK ----
                AddCell(ExcelBuffer, RowNo, 1, BankLine."Transaction Date", false, false);
                AddCell(ExcelBuffer, RowNo, 2, BankLine.Description, false, false);
                AddCell(ExcelBuffer, RowNo, 3, BankLine."Statement Amount", false, false);

                // ✅ STATUS (ONLY FOR BANK ROW)
                if BankLine."Difference" <> 0 then
                    StatusText := 'UNMATCHED'
                else
                    StatusText := 'MATCHED';

                AddCell(ExcelBuffer, RowNo, 9, StatusText, false, false);

                TotalBank += BankLine."Statement Amount";
                AppliedTotal += BankLine."Applied Amount";

                BankActive := BankLine.Next() <> 0;

                // ---- LEDGER SAME ROW ----
                if LedgerActive then begin
                    AddCell(ExcelBuffer, RowNo, 5, LedgerEntry."Posting Date", false, false);
                    AddCell(ExcelBuffer, RowNo, 6, LedgerEntry.Description, false, false);
                    AddCell(ExcelBuffer, RowNo, 7, LedgerEntry.Amount, false, false);

                    TotalLedger += LedgerEntry.Amount;
                    LedgerActive := LedgerEntry.Next() <> 0;
                end;
            end
            else begin
                // ---- EXTRA LEDGER ROW (NO STATUS ✅)
                if LedgerActive then begin
                    AddCell(ExcelBuffer, RowNo, 5, LedgerEntry."Posting Date", false, false);
                    AddCell(ExcelBuffer, RowNo, 6, LedgerEntry.Description, false, false);
                    AddCell(ExcelBuffer, RowNo, 7, LedgerEntry.Amount, false, false);

                    TotalLedger += LedgerEntry.Amount;
                    LedgerActive := LedgerEntry.Next() <> 0;
                end;
            end;

            RowNo += 1;
        end;

        // ===== DIFFERENCE =====
        TotalDifference := TotalBank - AppliedTotal;

        // ===== TOTAL =====
        AddCell(ExcelBuffer, RowNo, 1, 'TOTAL', true, false);
        AddCell(ExcelBuffer, RowNo, 3, TotalBank, true, false);

        AddCell(ExcelBuffer, RowNo, 5, 'TOTAL', true, false);
        AddCell(ExcelBuffer, RowNo, 7, TotalLedger, true, false);

        RowNo += 2;

        AddCell(ExcelBuffer, RowNo, 1, 'Total Difference', true, false);
        AddCell(ExcelBuffer, RowNo, 3, TotalDifference, true, false);

        // ===== EXPORT =====
        ExcelBuffer.CreateNewBook('Bank Reconciliation');
        ExcelBuffer.WriteSheet('Reconciliation', CompanyName(), UserId());

        ExcelBuffer.SetColumnWidth('A', 15);
        ExcelBuffer.SetColumnWidth('B', 45);
        ExcelBuffer.SetColumnWidth('C', 18);
        ExcelBuffer.SetColumnWidth('D', 5);
        ExcelBuffer.SetColumnWidth('E', 15);
        ExcelBuffer.SetColumnWidth('F', 50);
        ExcelBuffer.SetColumnWidth('G', 18);
        ExcelBuffer.SetColumnWidth('H', 5);   // ✅ GAP
        ExcelBuffer.SetColumnWidth('I', 25);  // ✅ STATUS

        ExcelBuffer.CloseBook();

        ExcelBuffer.SetFriendlyFilename(
            'Recon_' + ReconHeader."Bank Account No." + '_' + Format(ReconHeader."Statement No.") + '.xlsx');

        ExcelBuffer.OpenExcel();
    end;


    // ===== HELPER =====
    local procedure AddCell(
        var ExcelBuffer: Record "Excel Buffer";
        RowNo: Integer;
        ColNo: Integer;
        CellValue: Variant;
        Bold: Boolean;
        UnderLine: Boolean)
    begin
        ExcelBuffer.Init();
        ExcelBuffer.Validate("Row No.", RowNo);
        ExcelBuffer.Validate("Column No.", ColNo);

        case true of
            CellValue.IsDecimal, CellValue.IsInteger:
                begin
                    ExcelBuffer."Cell Type" := ExcelBuffer."Cell Type"::Number;
                    ExcelBuffer."Cell Value as Text" := Format(CellValue, 0, 9);
                end;

            CellValue.IsDate:
                begin
                    ExcelBuffer."Cell Type" := ExcelBuffer."Cell Type"::Date;
                    ExcelBuffer."Cell Value as Text" := Format(CellValue, 0, 9);
                end;

            else begin
                ExcelBuffer."Cell Type" := ExcelBuffer."Cell Type"::Text;
                ExcelBuffer."Cell Value as Text" := Format(CellValue);
            end;
        end;

        ExcelBuffer.Bold := Bold;
        ExcelBuffer.Underline := UnderLine;
        ExcelBuffer.Insert();
    end;
}
