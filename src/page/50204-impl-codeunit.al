codeunit 50204 "Sales Discount Validation"
{
    [EventSubscriber(
        ObjectType::Table,
        Database::"Sales Line",
        'OnAfterValidateEvent',
        'Line Discount %',
        false,
        false)]
    local procedure ValidateLineDiscount(var Rec: Record "Sales Line")
    var
        SetupMgt: Codeunit "Custom Setup Mgt.";
        MaxAllowedDiscount: Decimal;
    begin
        // 1️⃣ Check if custom logic is enabled
        if not SetupMgt.IsEnabled() then
            exit;

        // 2️⃣ Read max allowed discount from setup
        MaxAllowedDiscount := SetupMgt.GetMaxDiscount();

        // 3️⃣ Enforce the rule
        if Rec."Line Discount %" > MaxAllowedDiscount then
            Error(
                'Discount %1 exceeds the maximum allowed discount of %2.',
                Rec."Line Discount %",
                MaxAllowedDiscount);
    end;
}
