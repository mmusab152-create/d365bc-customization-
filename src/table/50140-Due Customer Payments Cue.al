table 50140 "Due Customer Payments Cue"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }

        field(3; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }

        field(2; "Overdue or Due Today"; Integer)
        {
            FieldClass = FlowField;
            // logic for Customer (if needed)
            CalcFormula = count("Cust. Ledger Entry"
                WHERE(
                    "Document Type" = FILTER(Invoice | "Credit Memo"),
                    Open = CONST(true),
                    "Due Date" = FIELD("Date Filter"),
                    "Document No." = FILTER('STP*')
                ));
            Caption = 'Overdue / Due Today';
        }

        field(4; "Due Vendor Payments"; Integer)
        {
            FieldClass = FlowField;
            // ✅ UPDATED: Set to Invoice only + broad CASH exclusion
            CalcFormula = count("Vendor Ledger Entry"
        WHERE(
            "Document Type" = CONST(Invoice),
            Open = CONST(true),
            "Due Date" = FIELD("Date Filter"),
            "Document No." = FILTER('<>STP*&<>*CASH*')
        ));
            Caption = 'Due Vendor Payments';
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