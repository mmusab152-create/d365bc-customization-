codeunit 50100 "BRV Drilldown Logic"
{
    procedure OpenDrilldown()
    var
        CLE: Record "Cust. Ledger Entry";
    begin
        ApplyFilters(CLE);
        Page.Run(Page::"Customer Ledger Entries", CLE);
    end;

    procedure CalculateCountAndSum(var EntryCount: Integer; var TotalAmount: Decimal)
    var
        CLE: Record "Cust. Ledger Entry";
    begin
        EntryCount := 0;
        TotalAmount := 0;

        ApplyFilters(CLE);

        if CLE.FindSet() then
            repeat
                EntryCount += 1;
                TotalAmount += CLE."Amount (LCY)";
            until CLE.Next() = 0;
    end;

    local procedure ApplyFilters(var CLE: Record "Cust. Ledger Entry")
    begin
        CLE.Reset();
        CLE.SetRange("Journal Batch Name", 'BRV');
        CLE.SetRange("Posting Date", WorkDate());
    end;
}
