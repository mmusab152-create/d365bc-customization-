codeunit 50112 "BRV CRV Processor test"
{
    procedure LoadData()
    var
        Ledger: Record "Cust. Ledger Entry";
        Buffer: Record "BRV CRV Buffer";
        Counter: Integer;
    begin
        Buffer.DeleteAll();

        Counter := 1;

        // IMPORTANT: remove filter first (test)
        Ledger.Reset();

        // simple test filter
        Ledger.SetRange("Posting Date", WorkDate());

        if Ledger.FindSet() then begin
            repeat
                Buffer.Init();
                Buffer."Entry No." := Counter;
                Buffer."Document No." := Ledger."Document No.";
                Buffer."Vendor/Customer No." := Ledger."Customer No.";
                Buffer."Posting Date" := Ledger."Posting Date";
                Buffer.Amount := Ledger.Amount;

                Buffer.Insert();

                Counter += 1;
            until Ledger.Next() = 0;
        end;
    end;
}