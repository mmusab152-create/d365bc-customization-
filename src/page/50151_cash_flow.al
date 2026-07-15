page 50151 CashFlowStatementCue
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
                field(CashFlowStatement; 1)
                {
                    Caption = 'Statement of Cash Flow';

                    trigger OnDrillDown()
                    var
                        CashFlowReport: Report "Statement of Cashflows";
                        StartingDate: Date;
                        EndingDate: Date;
                    begin
                        // 1. Define your date range (Example: Current Month)
                        StartingDate := CalcDate('<-CM>', WorkDate());
                        EndingDate := CalcDate('<CM>', WorkDate());

                        // 2. Run the report with the Request Page disabled
                        // We use Report.Run instead of RunModal to pass specific parameters
                        CashFlowReport.UseRequestPage(false);

                        // Note: Some standard reports require a 'SetParameters' function 
                        // if they don't take filters from the header. 
                        // If Report 155 is customized, you'd call a function here to set dates.

                        Report.Run(155, false, true);
                    end;

                }
            }
        }
    }
}
