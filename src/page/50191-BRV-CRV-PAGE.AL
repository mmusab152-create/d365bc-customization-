page 50191 "Cust Ledger Batch Cue Part"
{
    PageType = CardPart;
    SourceTable = "Cust Ledger Batch Cue";
    RefreshOnActivate = true;

    layout
    {
        area(Content)
        {
            cuegroup(Batches)
            {
                ShowCaption = false;

                field("BRV Count"; Rec."BRV Count")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"BRV Ledger Entry List");
                    end;
                }

                field("CRV Count"; Rec."CRV Count")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    begin
                        Page.Run(Page::"CRV Ledger Entry List");
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    begin
        // ✅ Ensure single record exists
        if not Rec.Get('DEFAULT') then begin
            Rec.Init();
            Rec."Primary Key" := 'DEFAULT';
            Rec.Insert();
        end;

        ApplyFilters();
    end;

    trigger OnAfterGetCurrRecord()
    begin
        ApplyFilters();
    end;

    local procedure ApplyFilters()
    begin
        // ✅ Correct FlowFilter usage
        Rec.SetFilter("Posting Date Filter", '%1', WorkDate());

        // ✅ Force FlowField calculation
        Rec.CalcFields("BRV Count", "CRV Count");
    end;
}