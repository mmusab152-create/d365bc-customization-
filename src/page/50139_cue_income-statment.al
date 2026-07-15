page 50139 IncomeStatementCue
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
                field(IncomeStatement; 1)
                {
                    Caption = 'Income Statement';

                    trigger OnDrillDown()
                    begin
                        Report.RunModal(
                            Report::"Income Statement",
                            false,   // Skip request page
                            true     // Preview mode
                        );
                    end;
                }
            }
        }
    }
}
