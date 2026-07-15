reportextension 50149 "Trial Balance Ext" extends "Trial Balance"
{
    dataset
    {
        modify("G/L Account")
        {
            trigger OnBeforeAfterGetRecord()
            begin
                // Skip all non-posting accounts
                if "Account Type" <> "Account Type"::Posting then
                    CurrReport.Skip();
            end;
        }
    }
}