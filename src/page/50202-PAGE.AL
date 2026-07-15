page 50202 "Custom Setup"
{
    PageType = Card;
    SourceTable = "Custom Setup";
    Caption = 'Custom Setup';
    UsageCategory = Administration;
    ApplicationArea = All;

    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(content)
        {
            group(General)
            {
                field("Enable Custom Logic"; Rec."Enable Custom Logic") { }
                field("Minimum Stock Threshold"; Rec."Minimum Stock Threshold") { }
                field("Max Sales Discount %"; Rec."Max Sales Discount %") { }
                field("Approval Required Amount"; Rec."Approval Required Amount") { }
            }
        }
    }

    trigger OnOpenPage()
    var
        SetupMgt: Codeunit "Custom Setup Mgt.";
    begin
        SetupMgt.GetSetup(Rec);
        CurrPage.Update(false);
    end;
}