page 50131 "CRV Filtered By Batch"
{
    PageType = ListPart;
    SourceTable = "Cust. Ledger Entry";
    SourceTableTemporary = true;
    Caption = 'Cash Receipt Entries - CRV';

    layout
    {
        area(content)
        {
            group(Filters)
            {
                ShowCaption = false;

                field(FromDate; FromDate)
                {
                    Caption = 'From Date';
                    ApplicationArea = All;
                    ToolTip = 'Enter the starting posting date. Leave blank to ignore.';

                    trigger OnValidate()
                    begin
                        FillTempTable();
                        CurrPage.Update(false);
                    end;
                }

                field(ToDate; ToDate)
                {
                    Caption = 'To Date';
                    ApplicationArea = All;
                    ToolTip = 'Enter the ending posting date. Leave blank to ignore.';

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
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Document No."; Rec."Document No.") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field("Journal Batch Name"; Rec."Journal Batch Name") { ApplicationArea = All; }
            }
        }
    }

    var
        FromDate: Date;
        ToDate: Date;

    trigger OnOpenPage()
    begin
        // ✅ Default To Date = Work Date
        ToDate := WorkDate();
        FillTempTable();
    end;

    local procedure FillTempTable()
    var
        CLE: Record "Cust. Ledger Entry";
    begin
        // Clear temporary data
        Rec.Reset();
        Rec.DeleteAll();

        // Base filter
        CLE.Reset();
        CLE.SetRange("Journal Batch Name", 'CRV');

        // Date filter logic
        if (FromDate <> 0D) and (ToDate <> 0D) then
            // From + To entered → range
            CLE.SetRange("Posting Date", FromDate, ToDate)
        else
            if ToDate <> 0D then
                // Only To Date entered → exact date
                CLE.SetRange("Posting Date", ToDate);

        // Load records into temp table
        if CLE.FindSet() then
            repeat
                Rec := CLE;
                Rec.Insert();
            until CLE.Next() = 0;

        // Position cursor
        if Rec.FindFirst() then;
    end;
}
