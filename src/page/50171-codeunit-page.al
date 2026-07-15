page 50171 "Customer Finance Cue"
{
    PageType = CardPart;
    ApplicationArea = All;
    Caption = 'Customer Finance';

    layout
    {
        area(content)
        {
            cuegroup("Customer Overview")
            {
                field(OpenInvoiceAmount; OpenInvoiceAmount)
                {
                    Caption = 'Open Sales Invoices (LCY)';
                    DrillDown = true;
                    ToolTip = 'Shows total open customer invoices.';
                }
            }
        }
    }

    var
        OpenInvoiceAmount: Decimal;
        CustLedgerCalc: Codeunit "Customer Ledger Calculator";

    trigger OnOpenPage()
    begin
        // ✅ Ask the codeunit for the number
        OpenInvoiceAmount := CustLedgerCalc.GetOpenAmountLCY_BRV();
    end;
}