codeunit 50201 "Custom Setup Mgt."
{
    procedure GetSetup(var Setup: Record "Custom Setup")
    begin
        if not Setup.Get('SETUP') then begin
            Setup.Init();
            Setup."Primary Key" := 'SETUP';
            Setup.Insert();
        end;
    end;

    procedure IsEnabled(): Boolean
    var
        Setup: Record "Custom Setup";
    begin
        GetSetup(Setup);
        exit(Setup."Enable Custom Logic");
    end;

    procedure GetMaxDiscount(): Decimal
    var
        Setup: Record "Custom Setup";
    begin
        GetSetup(Setup);
        exit(Setup."Max Sales Discount %");
    end;

    procedure GetMinimumStockThreshold(): Decimal
    var
        Setup: Record "Custom Setup";
    begin
        GetSetup(Setup);
        exit(Setup."Minimum Stock Threshold");
    end;

    procedure GetApprovalAmount(): Decimal
    var
        Setup: Record "Custom Setup";
    begin
        GetSetup(Setup);
        exit(Setup."Approval Required Amount");
    end;
}