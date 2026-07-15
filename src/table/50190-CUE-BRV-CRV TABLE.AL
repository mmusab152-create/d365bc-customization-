table 50100 "Cust Ledger Batch Cue"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }

        // ✅ FlowFilter (used to control FlowField calculation)
        field(2; "Posting Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }

        // ✅ BRV Count (FlowField)
        field(10; "BRV Count"; Integer)
        {
            FieldClass = FlowField;

            CalcFormula = count("Cust. Ledger Entry"
                where(
                    "Journal Batch Name" = filter('BRV*'),
                    "Posting Date" = field("Posting Date Filter")
                ));

            Caption = 'BRV Entries';
        }

        // ✅ CRV Count (FlowField)
        field(20; "CRV Count"; Integer)
        {
            FieldClass = FlowField;

            CalcFormula = count("Cust. Ledger Entry"
                where(
                    "Journal Batch Name" = filter('CRV*'),
                    "Posting Date" = field("Posting Date Filter")
                ));

            Caption = 'CRV Entries';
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