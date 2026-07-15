page 50101 "BRV Ledger Entry List"
{
    PageType = ListPart;
    SourceTable = "Cust. Ledger Entry";
    SourceTableTemporary = true;

    layout
    {
        area(content)
        {
            group(Filters)
            {
                ShowCaption = false;
                field(FromDate; FromDate)
                {
                    ApplicationArea = All;
                    Caption = 'From Date';
                    trigger OnValidate()
                    begin
                        FillTempTable();
                        CurrPage.Update(false);
                    end;
                }
                field(ToDate; ToDate)
                {
                    ApplicationArea = All;
                    Caption = 'To Date';
                    trigger OnValidate()
                    begin
                        FillTempTable();
                        CurrPage.Update(false);
                    end;
                }
            }
            repeater(Group)
            {
                Editable = false;
                field("Entry No."; Rec."Entry No.") { ApplicationArea = All; }
                field("Customer No."; Rec."Customer No.") { ApplicationArea = All; }
                field("Customer Name"; Rec."Customer Name") { ApplicationArea = All; }
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
            }
        }
    }

    var
        FromDate: Date;
        ToDate: Date;

    trigger OnOpenPage()
    begin
        ToDate := WorkDate();
        FillTempTable();
    end;

    local procedure FillTempTable()
    var
        CLE: Record "Cust. Ledger Entry";
        Cust: Record Customer;
    begin
        Rec.Reset();
        Rec.DeleteAll();

        CLE.Reset();
        CLE.SetFilter("Journal Batch Name", 'BRV*');

        // ✅ LOGIC: If FromDate is empty, filter by EXACT ToDate
        if (FromDate <> 0D) and (ToDate <> 0D) then
            CLE.SetRange("Posting Date", FromDate, ToDate)
        else if (ToDate <> 0D) then
            CLE.SetRange("Posting Date", ToDate)
        else if (FromDate <> 0D) then
            CLE.SetRange("Posting Date", FromDate);

        if CLE.FindSet() then
            repeat
                Rec := CLE;
                // Manual Name Lookup for Production Stability
                if Cust.Get(CLE."Customer No.") then
                    Rec."Customer Name" := Cust.Name;
                Rec.Insert();
            until CLE.Next() = 0;

        if Rec.FindFirst() then;
    end;
}