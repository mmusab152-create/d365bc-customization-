page 50103 "Sales Orders Pending Approval"
{
    PageType = List;
    SourceTable = "Sales Header";
    ApplicationArea = All;
    UsageCategory = Lists;
    Caption = 'Sales Orders Pending Approval';
    Editable = false;

    SourceTableView = where(
        "Document Type" = const(Order),
        "Custom Approval Status" = const(Pending)
    );

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("No."; Rec."No.") { ApplicationArea = All; }
                field("Sell-to Customer Name"; Rec."Sell-to Customer Name") { ApplicationArea = All; }
                field(Amount; Rec.Amount) { ApplicationArea = All; }
                field("Custom Approval Status"; Rec."Custom Approval Status") { ApplicationArea = All; }
            }
        }
    }

    actions
    {
        area(processing)
        {
            action(Approve)
            {
                Caption = 'Approve';
                Image = Approve;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Custom Approval Status" :=
                        Rec."Custom Approval Status"::Approved;
                    Rec.Modify(true);
                    Message('Sales Order %1 approved.', Rec."No.");
                end;
            }

            action(Reject)
            {
                Caption = 'Reject';
                Image = Reject;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                ApplicationArea = All;

                trigger OnAction()
                begin
                    Rec."Custom Approval Status" :=
                        Rec."Custom Approval Status"::Rejected;
                    Rec.Modify(true);
                    Message('Sales Order %1 rejected.', Rec."No.");
                end;
            }
        }
    }
}
