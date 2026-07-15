table 50150 "Finance Cue 1"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "General Journal Count"; Integer)
        {
            Caption = 'General Journals';
        }
    }

    procedure GetGeneralJournalCount(): Integer
    var
        GenJnlLine: Record "Gen. Journal Line";
    begin
        exit(GenJnlLine.Count);
    end;
}
