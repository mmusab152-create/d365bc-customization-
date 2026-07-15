reportextension 50131 "GJ Amount Words Ext" extends "General Journal - Test"
{
    dataset
    {
        // Add field at ROOT level (safe & stable)
        add("Gen. Journal Batch")
        {
            column(AmountInWordsText; AmountInWordsText)
            {
            }
        }
    }

    //--------------------------------------
    // Variables
    //--------------------------------------
    var
        AmountInWordsText: Text;

    //--------------------------------------
    // Calculate ONCE before report runs
    //--------------------------------------
    trigger OnPreReport()
    var
        GenJnlLine: Record "Gen. Journal Line";
        TotalAmount: Decimal;
    begin
        Clear(AmountInWordsText);
        TotalAmount := 0;

        // 1. Copy user filters from the request page (Batch, Date, etc.)
        GenJnlLine.CopyFilters("Gen. Journal Line");

        // 2. Filter for Bank Account types 
        GenJnlLine.SetFilter("Account Type", '%1|%2',
            GenJnlLine."Account Type"::"Bank Account",
            GenJnlLine."Bal. Account Type"::"Bank Account");

        // 3. NEW: Filter for NEGATIVE amounts only (< 0)
        // This ensures we only sum payments/credits leaving the bank
        GenJnlLine.SetFilter("Amount (LCY)", '<0');

        if not GenJnlLine.FindSet() then begin
            AmountInWordsText := 'No Negative Bank Account lines found.';
            exit;
        end;

        // 4. Sum the values
        repeat
            // We use Abs() because "Amount in Words" usually 
            // describes the volume of money, not the mathematical sign.
            TotalAmount += Abs(GenJnlLine."Amount (LCY)");
        until GenJnlLine.Next() = 0;

        if TotalAmount = 0 then begin
            AmountInWordsText := 'Total Negative Bank Amount is ZERO';
            exit;
        end;

        // 5. Convert to Words
        AmountInWordsText := ConvertAmountToWords(TotalAmount);
    end;//--------------------------------------
    // Convert Decimal to Words (CUSTOM LOGIC)
    //--------------------------------------
    local procedure ConvertAmountToWords(Amount: Decimal): Text
    var
        WholePart: BigInteger;
    begin
        WholePart := Abs(Round(Amount, 1, '='));

        if WholePart = 0 then
            exit('Zero');

        exit(FormatEnglish(WholePart) + ' Only');
    end;

    //--------------------------------------
    // English formatting
    //--------------------------------------
    local procedure FormatEnglish(N: BigInteger): Text
    begin
        if N < 20 then
            exit(GetUnitEn(N));

        if N < 100 then
            exit(GetTensEn(N div 10) + AddSpace(FormatEnglish(N mod 10)));

        if N < 1000 then
            exit(GetUnitEn(N div 100) + ' Hundred' + AddSpace(FormatEnglish(N mod 100)));

        if N < 1000000 then
            exit(FormatEnglish(N div 1000) + ' Thousand' + AddSpace(FormatEnglish(N mod 1000)));

        if N < 1000000000 then
            exit(FormatEnglish(N div 1000000) + ' Million' + AddSpace(FormatEnglish(N mod 1000000)));

        exit(Format(N));
    end;

    local procedure GetUnitEn(N: BigInteger): Text
    begin
        case N of
            1:
                exit('One');
            2:
                exit('Two');
            3:
                exit('Three');
            4:
                exit('Four');
            5:
                exit('Five');
            6:
                exit('Six');
            7:
                exit('Seven');
            8:
                exit('Eight');
            9:
                exit('Nine');
            10:
                exit('Ten');
            11:
                exit('Eleven');
            12:
                exit('Twelve');
            13:
                exit('Thirteen');
            14:
                exit('Fourteen');
            15:
                exit('Fifteen');
            16:
                exit('Sixteen');
            17:
                exit('Seventeen');
            18:
                exit('Eighteen');
            19:
                exit('Nineteen');
        end;
    end;

    local procedure GetTensEn(N: BigInteger): Text
    begin
        case N of
            2:
                exit('Twenty');
            3:
                exit('Thirty');
            4:
                exit('Forty');
            5:
                exit('Fifty');
            6:
                exit('Sixty');
            7:
                exit('Seventy');
            8:
                exit('Eighty');
            9:
                exit('Ninety');
        end;
    end;

    local procedure AddSpace(Value: Text): Text
    begin
        if Value = '' then
            exit('');
        exit(' ' + Value);
    end;
}