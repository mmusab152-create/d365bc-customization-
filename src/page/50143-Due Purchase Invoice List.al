page 50143 "Due Purchase Invoice List"
{
    PageType = List;
    SourceTable = "Vendor Ledger Entry";
    Caption = 'Vendor Due Purchase Invoices';
    ApplicationArea = All;
    UsageCategory = Lists;

    layout
    {
        area(Content)
        {
            group(Filters)
            {
                ShowCaption = false;

                field(FromDate; FromDate)
                {
                    ApplicationArea = All;
                    Caption = 'Due Date From';

                    trigger OnValidate()
                    begin
                        ApplyFilters();
                        CurrPage.Update(false);
                    end;
                }

                field(SelectedDate; SelectedDate)
                {
                    ApplicationArea = All;
                    Caption = 'Due Date To';

                    trigger OnValidate()
                    begin
                        ApplyFilters();
                        CurrPage.Update(false);
                    end;
                }
            }

            repeater(Group)
            {
                Editable = false;

                field("Document No."; Rec."Document No.") { ApplicationArea = All; }
                field("Vendor No."; Rec."Vendor No.") { ApplicationArea = All; }
                field("Vendor Name"; Rec."Vendor Name") { ApplicationArea = All; }
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field("Remaining Amount"; Rec."Remaining Amount") { ApplicationArea = All; }
            }
        }
    }

    var
        FromDate: Date;
        SelectedDate: Date; // TO date

    trigger OnOpenPage()
    begin
        // ✅ Default: overdue + due today
        SelectedDate := Today();
        ApplyFilters();
    end;

    local procedure ApplyFilters()
    begin
        Rec.Reset();

        // ✅ Sort by Posting Date Descending
        Rec.SetCurrentKey("Posting Date");
        Rec.Ascending(false);

        // ✅ Open entries only
        Rec.SetRange(Open, true);

        // ✅ Allow only Invoices
        Rec.SetRange("Document Type", Rec."Document Type"::Invoice);

        // ✅ Exclude STP## and CASH##
        Rec.SetFilter("Document No.", '<>%1&<>%2', 'STP*', 'CASH*');

        // ✅ Due Date filter logic
        if (FromDate <> 0D) and (SelectedDate <> 0D) then
            Rec.SetFilter("Due Date", '%1..%2', FromDate, SelectedDate)
        else
            if (SelectedDate <> 0D) then
                Rec.SetFilter("Due Date", '..%1', SelectedDate);
    end;

}