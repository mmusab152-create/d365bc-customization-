table 50130 "Cash Cue"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }

        field(2; "Cash Payments"; Integer)
        {
            FieldClass = FlowField;
            Caption = 'Cash Payments (CRV)';

            CalcFormula = count("Cust. Ledger Entry" WHERE(
                "Source Code" = CONST('CRV'),
                "Posting Date" = FIELD("Date Filter")
            ));
        }

        field(3; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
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