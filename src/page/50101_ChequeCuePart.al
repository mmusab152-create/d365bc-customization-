page 50100 "CLE Filtered By Batch"
{
    PageType = ListPart;
    SourceTable = "Cust. Ledger Entry";
    SourceTableTemporary = true;
    Caption = 'Customer Ledger Entries - BRV';

    layout
    {
        area(content)
        {
            // Filter area
            group(Filters)
            {
                ShowCaption = false;

                field(SelectedDate; SelectedDate)
                {
                    Caption = 'Select Posting Date';
                    ApplicationArea = All;
                    ToolTip = 'Leave blank to show all records. Select a date to filter.';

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

                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }

                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                }

                field("Posting Date"; Rec."Posting Date")
                {
                    ApplicationArea = All;
                }

                field(Amount; Rec.Amount)
                {
                    ApplicationArea = All;
                }

                field("Journal Batch Name"; Rec."Journal Batch Name")
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    var
        SelectedDate: Date;

    trigger OnOpenPage()
    begin
        // Do NOT set any date here
        // Blank date means: show ALL records
        FillTempTable();
    end;

    local procedure FillTempTable()
    var
        CLE: Record "Cust. Ledger Entry";
    begin
        // 1. Clear the temporary table
        Rec.Reset();
        Rec.DeleteAll();

        // 2. Base filter
        CLE.Reset();
        CLE.SetRange("Journal Batch Name", 'BRV');

        // 3. Apply Posting Date filter ONLY if user entered a date
        if SelectedDate <> 0D then
            CLE.SetRange("Posting Date", SelectedDate);

        // 4. Copy filtered records into the temporary table
        if CLE.FindSet() then
            repeat
                Rec := CLE;
                Rec.Insert();
            until CLE.Next() = 0;

        // 5. Position cursor
        if Rec.FindFirst() then;
    end;
}