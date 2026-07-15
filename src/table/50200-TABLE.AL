table 50200 "Custom Setup"
{
    Caption = 'Custom Setup';
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
        }

        field(10; "Enable Custom Logic"; Boolean)
        {
            Caption = 'Enable Custom Logic';
        }

        field(20; "Minimum Stock Threshold"; Decimal)
        {
            Caption = 'Minimum Stock Threshold';

            trigger OnValidate()
            begin
                if "Minimum Stock Threshold" < 0 then
                    Error('Minimum Stock Threshold must be zero or greater.');
            end;
        }

        field(30; "Max Sales Discount %"; Decimal)
        {
            Caption = 'Max Sales Discount %';

            trigger OnValidate()
            begin
                if ("Max Sales Discount %" < 0) or ("Max Sales Discount %" > 100) then
                    Error('Max Sales Discount % must be between 0 and 100.');
            end;
        }

        field(40; "Approval Required Amount"; Decimal)
        {
            Caption = 'Approval Required Amount';

            trigger OnValidate()
            begin
                if "Approval Required Amount" < 0 then
                    Error('Approval Required Amount must be zero or greater.');
            end;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}