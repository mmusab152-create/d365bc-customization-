page 50141 "Due Customer Payments Cue Part"
{
    PageType = CardPart;
    SourceTable = "Due Customer Payments Cue";
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup(Payments)
            {
                ShowCaption = false;
                // Field definitions stay the same...
                field("Overdue or Due Today"; Rec."Overdue or Due Today")
                {
                    ApplicationArea = All;
                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"Due Sales Invoice List");
                    end;
                }

                field("Due Vendor Payments"; Rec."Due Vendor Payments")
                {
                    ApplicationArea = All;
                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"Due Purchase Invoice List");
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        if not Rec.Get('1') then begin
            Rec.Init();
            Rec."Primary Key" := '1';
            Rec.Insert();
        end;
    end;

    trigger OnAfterGetCurrRecord()
    begin
        // ✅ Set the range based on current WorkDate
        Rec.SetFilter("Date Filter", '..%1', WorkDate());

        // ✅ Force the SQL server to calculate the counts NOW
        Rec.CalcFields("Overdue or Due Today", "Due Vendor Payments");
    end;

    // This trigger is called every time the page is activated or records are fetched
    trigger OnAfterGetRecord()
    begin
        // ✅ If the count in the UI doesn't match the actual calculation, force a refresh
        if GuiAllowed then
            CurrPage.Update(false);
    end;
}