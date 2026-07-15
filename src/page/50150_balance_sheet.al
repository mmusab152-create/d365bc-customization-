page 50150 BalanceSheetCue
{
    PageType = CardPart;
    ApplicationArea = All;
    Caption = 'Reports';

    layout
    {
        area(content)
        {
            cuegroup("Financial Reports")
            {
                field(BalanceSheet; 1)
                {
                    Caption = 'Balance Sheet';

                    trigger OnDrillDown()
                    begin
                        Report.RunModal(
                            Report::"Balance Sheet",
                            false,   // Skip request page
                            true     // Open directly in Preview mode
                        );
                    end;
                }
            }
        }
    }
}