codeunit 50120 "Customer Excel Export CU"
{
    procedure ExportCustomerStatementByDate(
        var Cust: Record Customer;
        StartDate: Date;
        EndDate: Date)
    var
        DtldCustLedg: Record "Detailed Cust. Ledg. Entry";
        CustLedg: Record "Cust. Ledger Entry";
        ExcelBuffer: Record "Excel Buffer";
        RowNo: Integer;
        RunningTotal: Decimal;
        OpeningBalance: Decimal;
        CurrencyCode: Code[10];
    begin
        ExcelBuffer.DeleteAll();
        RowNo := 1;
        RunningTotal := 0;
        OpeningBalance := 0;

        // ================= HEADER =================
        AddCell(ExcelBuffer, RowNo, 1, 'Customer Statement', true);
        RowNo += 2;

        AddCell(ExcelBuffer, RowNo, 1, 'Customer No:', true);
        AddCell(ExcelBuffer, RowNo, 2, Cust."No.", false);
        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'Customer Name:', true);
        AddCell(ExcelBuffer, RowNo, 2, Cust.Name, false);
        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'Start Date:', true);
        AddCell(ExcelBuffer, RowNo, 2, StartDate, false);
        RowNo += 1;

        AddCell(ExcelBuffer, RowNo, 1, 'End Date:', true);
        AddCell(ExcelBuffer, RowNo, 2, EndDate, false);

        RowNo += 2;

        // ================= OPENING BALANCE =================
        CustLedg.SetRange("Customer No.", Cust."No.");
        CustLedg.SetFilter("Posting Date", '..%1', StartDate - 1);

        if CustLedg.FindSet() then
            repeat
                OpeningBalance += CustLedg.Amount;
            until CustLedg.Next() = 0;

        RunningTotal := OpeningBalance;

        AddCell(ExcelBuffer, RowNo, 1, 'Opening Balance', true);
        AddCell(ExcelBuffer, RowNo, 7, OpeningBalance, true);
        RowNo += 2;

        // ================= TABLE HEADER =================
        AddCell(ExcelBuffer, RowNo, 1, 'Posting Date', true);
        AddCell(ExcelBuffer, RowNo, 2, 'Document No.', true);
        AddCell(ExcelBuffer, RowNo, 3, 'Description', true);
        AddCell(ExcelBuffer, RowNo, 4, 'Due Date', true);
        AddCell(ExcelBuffer, RowNo, 5, 'Original Amount', true);
        AddCell(ExcelBuffer, RowNo, 6, 'Remaining Amount', true);
        AddCell(ExcelBuffer, RowNo, 7, 'Running Total', true);

        RowNo += 1;

        // ================= DETAILED ENTRIES =================
        DtldCustLedg.SetRange("Customer No.", Cust."No.");
        DtldCustLedg.SetRange("Posting Date", StartDate, EndDate);
        DtldCustLedg.SetCurrentKey("Posting Date");

        if DtldCustLedg.FindSet() then begin

            CurrencyCode := DtldCustLedg."Currency Code";

            // ✅ Currency Header
            AddCell(ExcelBuffer, RowNo, 1, 'Entries ' + CurrencyCode, true);
            AddCell(ExcelBuffer, RowNo, 7, RunningTotal, true);
            RowNo += 1;

            repeat
                // ✅ Get parent ledger entry
                if CustLedg.Get(DtldCustLedg."Cust. Ledger Entry No.") then begin

                    RunningTotal += DtldCustLedg.Amount;

                    AddCell(ExcelBuffer, RowNo, 1, DtldCustLedg."Posting Date", false);
                    AddCell(ExcelBuffer, RowNo, 2, CustLedg."Document No.", false);
                    AddCell(ExcelBuffer, RowNo, 3, CustLedg.Description, false);
                    AddCell(ExcelBuffer, RowNo, 4, CustLedg."Due Date", false);
                    AddCell(ExcelBuffer, RowNo, 5, DtldCustLedg.Amount, false);
                    AddCell(ExcelBuffer, RowNo, 6, CustLedg."Remaining Amount", false);
                    AddCell(ExcelBuffer, RowNo, 7, RunningTotal, false);

                    RowNo += 1;
                end;

            until DtldCustLedg.Next() = 0;
        end;

        // ================= TOTAL =================
        RowNo += 1;
        AddCell(ExcelBuffer, RowNo, 6, 'Total', true);
        AddCell(ExcelBuffer, RowNo, 7, RunningTotal, true);

        // ================= EXPORT =================
        ExcelBuffer.CreateNewBook('Customer Statement');
        ExcelBuffer.WriteSheet('Statement', CompanyName(), UserId());

        ExcelBuffer.SetColumnWidth('A', 15);
        ExcelBuffer.SetColumnWidth('B', 20);
        ExcelBuffer.SetColumnWidth('C', 45);
        ExcelBuffer.SetColumnWidth('D', 15);
        ExcelBuffer.SetColumnWidth('E', 18);
        ExcelBuffer.SetColumnWidth('F', 18);
        ExcelBuffer.SetColumnWidth('G', 18);

        ExcelBuffer.CloseBook();
        ExcelBuffer.SetFriendlyFilename(
            'Customer_Statement_' + Cust."No." + '.xlsx');

        ExcelBuffer.OpenExcel();
    end;

    // ===== HELPER =====
    local procedure AddCell(
        var ExcelBuffer: Record "Excel Buffer";
        RowNo: Integer;
        ColNo: Integer;
        Value: Variant;
        Bold: Boolean)
    begin
        ExcelBuffer.Init();
        ExcelBuffer.Validate("Row No.", RowNo);
        ExcelBuffer.Validate("Column No.", ColNo);

        if Value.IsDecimal then
            ExcelBuffer."Cell Type" := ExcelBuffer."Cell Type"::Number
        else
            ExcelBuffer."Cell Type" := ExcelBuffer."Cell Type"::Text;

        ExcelBuffer."Cell Value as Text" := Format(Value);
        ExcelBuffer.Bold := Bold;

        ExcelBuffer.Insert();
    end;
}