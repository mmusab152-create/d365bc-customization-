pageextension 50102 "Team Member RC Ext" extends "Team Member Role Center"
{
    layout
    {
        addbefore(Control7)
        {
            part(CustLedgerBatchCue; "Cust Ledger Batch Cue Part")
            {
                ApplicationArea = All;
            }

            part(DueCustomerCue; "Due Customer Payments Cue Part")
            {
                ApplicationArea = All;
            }

            part(DailyExpenseTile; "Daily Expense Tile Part")
            {
                ApplicationArea = All;
            }

            part(IncomeStatementCue; IncomeStatementCue)
            {
                ApplicationArea = All;
            }

            part(BalanceSheetCue; BalanceSheetCue)
            {
                ApplicationArea = All;
            }

            part(CashFlowStatementCue; CashFlowStatementCue)
            {
                ApplicationArea = All;
            }

            part(BRVCRVDataList; "BRV CRV Buffer List")
            {
                ApplicationArea = All;
            }


            part(CustomerFinanceCue; "Customer Finance Cue")
            {
                ApplicationArea = All;
            }


        }
    }


}