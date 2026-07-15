codeunit 50170 "Customer Ledger Calculator"
{
    procedure GetOpenAmountLCY_BRV(): Decimal
    var
        CustLedgEntry: Record "Cust. Ledger Entry";
        TotalAmount: Decimal;
    begin
        TotalAmount := 0;

        CustLedgEntry.Reset();

        // ✅ ONLY Journal Batch filter
        CustLedgEntry.SetRange("Journal Batch Name", 'BRV');

        // ✅ Optional: keep only open entries
        CustLedgEntry.SetRange(Open, true);

        // ✅ FlowField → must calculate per record
        if CustLedgEntry.FindSet() then
            repeat
                CustLedgEntry.CalcFields("Remaining Amt. (LCY)");
                TotalAmount += CustLedgEntry."Remaining Amt. (LCY)";
            until CustLedgEntry.Next() = 0;

        exit(TotalAmount);
    end;
}
