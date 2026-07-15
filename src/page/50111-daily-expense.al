page 50111 "Daily Expense Tile Part"
{
    PageType = CardPart;
    SourceTable = "Daily Expense Buffer";

    layout
    {
        area(Content)
        {
            cuegroup(ExpenseGroup)
            {
                ShowCaption = false;
                field("Total Daily Expenses"; Rec."Total Daily Expenses")
                {
                    ApplicationArea = All;
                    ToolTip = 'Total expenses recorded today. Click to see details by account.';

                    trigger OnDrillDown()
                    var
                        GLAccount: Record "G/L Account";
                    begin
                        // When the tile is clicked, open the Detailed List Page
                        GLAccount.SetRange("Account Type", GLAccount."Account Type"::Posting);
                        GLAccount.SetRange("Income/Balance", GLAccount."Income/Balance"::"Income Statement");
                        GLAccount.SetRange("Date Filter", WorkDate());
                        GLAccount.SetFilter("Net Change", '<>0');

                        // This opens the "Details" page we discussed
                        Page.Run(Page::"Daily Expense Details Part", GLAccount);
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        GLAccount: Record "G/L Account";
        FilterTxt: Text;
    begin
        Rec.Reset();
        if not Rec.Get() then begin
            Rec.Init();
            Rec.Insert();
        end;

        // Build the filter for all Expense accounts
        GLAccount.SetRange("Income/Balance", GLAccount."Income/Balance"::"Income Statement");
        if GLAccount.FindSet() then begin
            repeat
                if FilterTxt = '' then FilterTxt := GLAccount."No." else FilterTxt += '|' + GLAccount."No.";
            until GLAccount.Next() = 0;
        end;

        Rec.SetFilter("Account Filter", FilterTxt);
        Rec.SetRange("Date Filter", WorkDate());
    end;
}