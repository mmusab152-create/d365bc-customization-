page 50200 "Finance General Cue Page"
{
    PageType = CardPart;
    SourceTable = "Finance Cue 1"; // ✅ your table

    layout
    {
        area(content)
        {
            cuegroup("Financial Reports")
            {
                field("General Journals"; Rec."General Journal Count")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        GenJnlLine: Record "Gen. Journal Line";
                    begin
                        // ✅ Prepare record with your values
                        GenJnlLine.Init();
                        GenJnlLine."Journal Template Name" := 'GENERAL';
                        GenJnlLine."Journal Batch Name" := 'MONTHLY';
                        GenJnlLine."Posting Date" := Today;
                        GenJnlLine.Description := 'this is me';
                        GenJnlLine.Amount := 13;

                        // ✅ Insert the line
                        GenJnlLine.Insert(true);

                        // ✅ Open page already filtered to MONTHLY batch
                        GenJnlLine.Reset();
                        GenJnlLine.SetRange("Journal Template Name", 'GENERAL');
                        GenJnlLine.SetRange("Journal Batch Name", 'MONTHLY');

                        PAGE.Run(PAGE::"General Journal", GenJnlLine);
                    end;
                }
            }
        }
    }

    trigger OnOpenPage()
    var
        GenJnlLine: Record "Gen. Journal Line";
    begin
        Rec."General Journal Count" := GenJnlLine.Count;
    end;
}
