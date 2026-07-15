table 50110 "Daily Expense Buffer"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            DataClassification = SystemMetadata;
        }
        field(2; "Total Daily Expenses"; Decimal)
        {
            FieldClass = FlowField;
            // Sums the Amount for Today across all Income Statement accounts
            CalcFormula = sum("G/L Entry".Amount WHERE("Posting Date" = FIELD("Date Filter"),
                                                       "G/L Account No." = FIELD("Account Filter")));
            Caption = 'Total Daily Expenses';
        }
        field(3; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
        field(4; "Account Filter"; Code[250])
        {
            FieldClass = FlowFilter;
        }
    }

    keys
    {
        key(PK; "Primary Key") { Clustered = true; }
    }
}