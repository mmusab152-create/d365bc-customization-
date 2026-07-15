tableextension 50101 "Sales Header Approval Ext" extends "Sales Header"
{
    fields
    {
        field(50100; "Custom Approval Status"; Enum "Custom Approval Status")
        {
            Caption = 'Custom Approval Status';
            DataClassification = SystemMetadata;
        }
    }
}