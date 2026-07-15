page 50142 "Due Sales Invoice List"
{
    PageType = List;
    SourceTable = "Cust. Ledger Entry";
    SourceTableTemporary = true; // ✅ Required for manual Name assignment
    Caption = 'Customer Due Sales Invoices';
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
                        FillTempTable();
                        CurrPage.Update(false);
                    end;
                }

                field(SelectedDate; SelectedDate)
                {
                    ApplicationArea = All;
                    Caption = 'Due Date To';
                    trigger OnValidate()
                    begin
                        FillTempTable();
                        CurrPage.Update(false);
                    end;
                }
            }

            repeater(Group)
            {
                Editable = false;
                field("Document No."; Rec."Document No.") { ApplicationArea = All; }
                field("Customer No."; Rec."Customer No.") { ApplicationArea = All; }
                field("Customer Name"; Rec."Customer Name") { ApplicationArea = All; } // ✅ Manually populated
                field("Posting Date"; Rec."Posting Date") { ApplicationArea = All; }
                field("Due Date"; Rec."Due Date") { ApplicationArea = All; }
                field("Remaining Amount"; Rec."Remaining Amount") { ApplicationArea = All; }
            }
        }
    }

    var
        FromDate: Date;
        SelectedDate: Date;

    trigger OnOpenPage()
    begin
        SelectedDate := WorkDate();
        FillTempTable();
    end;

    local procedure FillTempTable()
    var
        CLE: Record "Cust. Ledger Entry";
        Cust: Record Customer;
    begin
        // 1. Clear the temporary table
        Rec.Reset();
        Rec.DeleteAll();

        // 2. Set filters on the actual Database table
        CLE.Reset();
        CLE.SetRange(Open, true);
        CLE.SetFilter("Document Type", '%1|%2', CLE."Document Type"::Invoice, CLE."Document Type"::"Credit Memo");
        CLE.SetFilter("Document No.", 'STP*');

        // 3. Apply Date Filters
        if (FromDate <> 0D) and (SelectedDate <> 0D) then
            CLE.SetRange("Due Date", FromDate, SelectedDate)
        else if (SelectedDate <> 0D) then
            CLE.SetFilter("Due Date", '..%1', SelectedDate)
        else if (FromDate <> 0D) then
            CLE.SetFilter("Due Date", '%1..', FromDate);

        // 4. Manually fetch the name and insert into Temp Rec
        if CLE.FindSet() then
            repeat
                Rec := CLE;

                // ✅ This is the logic you prefer (Manual Table Read)
                if Cust.Get(CLE."Customer No.") then
                    Rec."Customer Name" := Cust.Name
                else
                    Rec."Customer Name" := '';

                Rec.Insert();
            until CLE.Next() = 0;

        // 5. Place cursor at top
        if Rec.FindFirst() then;
    end;
}