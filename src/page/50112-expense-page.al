page 50144 "Daily Expense Details Part"
{
    PageType = List;
    SourceTable = "G/L Account";
    Caption = 'Daily Expense Breakdown';
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                }
                field(Name; Rec.Name)
                {
                    ApplicationArea = All;
                }
                field("Net Change"; Rec."Net Change")
                {
                    ApplicationArea = All;
                    Caption = 'Amount Spent Today';
                    ToolTip = 'Shows the total movement for today. Positive values are expenses.';
                }
            }
        }
    }
}