report 50150 "Customer Statement Excel"
{
    ProcessingOnly = true;
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;

    dataset
    {
        dataitem(Customer; Customer)
        {
            trigger OnPreDataItem()
            begin
                // ✅ Filter single customer (from page)
                if CustomerNo <> '' then
                    SetRange("No.", CustomerNo);
            end;

            trigger OnAfterGetRecord()
            var
                ExportCU: Codeunit "Customer Excel Export CU";
            begin
                ExportCU.ExportCustomerStatementByDate(Customer, StartDate, EndDate);
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(content)
            {
                group("Filter")
                {
                    field(CustomerNo; CustomerNo)
                    {
                        ApplicationArea = All;
                        Caption = 'Customer No.';
                        TableRelation = Customer."No.";
                    }

                    field(StartDate; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                    }

                    field(EndDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                    }
                }
            }
        }
    }

    var
        CustomerNo: Code[20];
        StartDate: Date;
        EndDate: Date;
}
