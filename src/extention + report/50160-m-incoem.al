report 50160 "M-Income Income Statement"
{
    Caption = 'Income Statement (M-INCOME)';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;

    DefaultLayout = RDLC;
    RDLCLayout = 'MIncomeIncomeStatement.rdlc';

    dataset
    {
        dataitem(AccSchedLine; "Acc. Schedule Line")
        {
            RequestFilterFields = "Date Filter";

            DataItemTableView =
                sorting("Schedule Name", "Line No.")
                where(
                    "Schedule Name" = const('M-INCOME'),
                    Show = filter(<> No)
                );

            column(RowNo; "Row No.") { }
            column(Description; Description) { }
            column(NetChange; NetChange) { }
            column(Indentation; Indentation) { }
            column(IsBold; Bold) { }

            trigger OnAfterGetRecord()
            var
                Amount: Decimal;
            begin
                Amount :=
                    AccSchedManagement.CalcCell(
                        AccSchedLine,
                        TempColumnLayout,
                        false);

                if AccSchedLine."Show Opposite Sign" then
                    Amount := -Amount;

                NetChange := Amount;

                // ✅ REQUIRED: keep schedule state for next rows
                AccSchedManagement.ForceRecalculate(false);
            end;

        }
    }

    trigger OnPreReport()
    begin
        TempFinancialReport.Init();
        TempFinancialReport."Financial Report Row Group" := 'M-INCOME';
        TempFinancialReport."Financial Report Column Group" := 'M-NETCHANG';
        TempFinancialReport.UseAmountsInAddCurrency := false;

        AccSchedManagement.CopyColumnsToTemp(
            TempFinancialReport."Financial Report Column Group",
            TempColumnLayout);

        AccSchedManagement.OpenColumns(
            TempFinancialReport."Financial Report Column Group",
            TempColumnLayout);

        AccSchedManagement.OpenSchedule(
            TempFinancialReport."Financial Report Row Group",
            AccSchedLine);
    end;

    var
        AccSchedManagement: Codeunit AccSchedManagement;
        TempColumnLayout: Record "Column Layout" temporary;
        TempFinancialReport: Record "Financial Report" temporary;
        NetChange: Decimal;
}