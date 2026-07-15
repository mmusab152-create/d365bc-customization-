page 50181 "BRV CRV Buffer List"
{
    PageType = List;
    SourceTable = "BRV CRV Buffer";

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.") { }
                field("Document No."; Rec."Document No.") { }
                field("Vendor/Customer No."; Rec."Vendor/Customer No.") { }
                field("Posting Date"; Rec."Posting Date") { }
                field(Amount; Rec.Amount) { }
            }
        }
    }
}