codeunit 50102 "Bank Recon Export CU1"
{
    procedure ExportMultipleReconciliations(var ReconHeader: Record "Bank Acc. Reconciliation")
    var
        ExcelBuffer: Record "Excel Buffer";
    begin
        ExcelBuffer.DeleteAll();

        // ✅ Create ONE workbook
        ExcelBuffer.CreateNewBook('Bank Reconciliation');

        if ReconHeader.FindSet() then
            repeat
                ExportSingleReconciliation(ExcelBuffer, ReconHeader);
            until ReconHeader.Next() = 0;

        ExcelBuffer.CloseBook();
        ExcelBuffer.OpenExcel();
    end;


    // ✅ SINGLE STATEMENT LOGIC (YOUR OLD CODE MOVED HERE)
    local procedure ExportSingleReconciliation(var ExcelBuffer: Record "Excel Buffer"; ReconHeader: Record "Bank Acc. Reconciliation")
    var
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

        SheetName: Text;
    begin
        RowNo := 1;

        // ===== TITLE =====
        AddCell(ExcelBuffer, RowNo, 1, 'Bank Reconciliation Report', true, false);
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

        RowNo += 2;

        // ===== TABLE HEADER =====
        AddCell(ExcelBuffer, RowNo, 1, 'Bank Date', true, false);
        AddCell(ExcelBuffer, RowNo, 2, 'Description', true, false);
        AddCell(ExcelBuffer, RowNo, 3, 'Amount', true, false);

        AddCell(ExcelBuffer, RowNo, 5, 'Ledger Date', true, false);
        AddCell(ExcelBuffer, RowNo, 6, 'Description', true, false);
        AddCell(ExcelBuffer, RowNo, 7, 'Amount', true, false);

        AddCell(ExcelBuffer, RowNo, 9, 'Status', true, false);

        RowNo += 1;

        // ===== FILTERS =====
        BankLine.SetRange("Statement No.", ReconHeader."Statement No.");

        LedgerEntry.SetRange("Bank Account No.", ReconHeader."Bank Account No.");
        LedgerEntry.SetRange("Posting Date", 0D, ReconHeader."Statement Date");
        LedgerEntry.SetRange(Open, true);

        BankActive := BankLine.FindFirst();
        LedgerActive := LedgerEntry.FindFirst();

        // ===== LOOP =====
        while BankActive or LedgerActive do begin

            if BankActive then begin
                AddCell(ExcelBuffer, RowNo, 1, BankLine."Transaction Date", false, false);
                AddCell(ExcelBuffer, RowNo, 2, BankLine.Description, false, false);
                AddCell(ExcelBuffer, RowNo, 3, BankLine."Statement Amount", false, false);

                if BankLine."Difference" <> 0 then
                    StatusText := 'UNMATCHED'
                else
                    StatusText := 'MATCHED';

                AddCell(ExcelBuffer, RowNo, 9, StatusText, false, false);

                TotalBank += BankLine."Statement Amount";
                AppliedTotal += BankLine."Applied Amount";

                BankActive := BankLine.Next() <> 0;
            end;

            if LedgerActive then begin
                AddCell(ExcelBuffer, RowNo, 5, LedgerEntry."Posting Date", false, false);
                AddCell(ExcelBuffer, RowNo, 6, LedgerEntry.Description, false, false);
                AddCell(ExcelBuffer, RowNo, 7, LedgerEntry.Amount, false, false);

                TotalLedger += LedgerEntry.Amount;
                LedgerActive := LedgerEntry.Next() <> 0;
            end;

            RowNo += 1;
        end;

        TotalDifference := TotalBank - AppliedTotal;

        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'TOTAL', true, false);
        AddCell(ExcelBuffer, RowNo, 3, TotalBank, true, false);
        AddCell(ExcelBuffer, RowNo, 5, 'TOTAL', true, false);
        AddCell(ExcelBuffer, RowNo, 7, TotalLedger, true, false);

        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'Difference', true, false);
        AddCell(ExcelBuffer, RowNo, 3, TotalDifference, true, false);

        // ✅ Create sheet
        SheetName := 'Stmt_' + Format(ReconHeader."Statement No.");
        ExcelBuffer.WriteSheet(SheetName, CompanyName(), UserId());

        // ✅ IMPORTANT: Clear for next sheet
        ExcelBuffer.DeleteAll();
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

        ExcelBuffer."Cell Value as Text" := Format(CellValue);
        ExcelBuffer.Bold := Bold;
        ExcelBuffer.Underline := UnderLine;

        ExcelBuffer.Insert();
    end;
}