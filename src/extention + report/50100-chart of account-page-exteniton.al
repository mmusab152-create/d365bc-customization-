pageextension 50101 "ChartOfAccountsExcelExt" extends "Chart of Accounts"
{
    actions
    {
        // Adds the button to the "Reporting" section of the action bar
        addlast(reporting)
        {
            action(DownloadCustomExcel)
            {
                Caption = 'Download Detailed Excel';
                ToolTip = 'Select a date range to download your grouped G/L account transactions.';
                ApplicationArea = All;
                Image = Excel;

                trigger OnAction()
                begin
                    // This command opens the filter page first
                    Report.Run(Report::"Export G/L Detailed Excel");
                end;
            }
        }
    }
}