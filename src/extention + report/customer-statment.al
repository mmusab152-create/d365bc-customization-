pageextension 50140 CustomerCardExt extends "Customer Card"
{
    actions
    {
        addlast(Reporting)
        {
            action(CustomerStatementExcel)
            {
                Caption = 'Customer Statement Excel';
                ApplicationArea = All;
                Image = Export;

                Promoted = true;
                PromotedCategory = Report;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    ReportCust: Record Customer;
                begin
                    // ✅ Pass current customer
                    ReportCust.SetRange("No.", Rec."No.");

                    Report.RunModal(50150, true, false, ReportCust);
                end;
            }
        }
    }
}
