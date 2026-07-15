codeunit 50205 "Minimum Stock Validation"
{
    [EventSubscriber(
        ObjectType::Table,
        Database::"Sales Line",
        'OnAfterValidateEvent',
        'Quantity',
        false,
        false)]
    local procedure ValidateMinimumStock(var Rec: Record "Sales Line")
    var
        SetupMgt: Codeunit "Custom Setup Mgt.";
        Item: Record Item;
        AvailableQty: Decimal;
        MinStock: Decimal;
    begin
        // 1️⃣ Only apply when custom logic is enabled
        if not SetupMgt.IsEnabled() then
            exit;

        // 2️⃣ Only for Item lines
        if Rec.Type <> Rec.Type::Item then
            exit;

        // 3️⃣ Ignore zero or negative quantity
        if Rec.Quantity <= 0 then
            exit;

        // 4️⃣ Get Item record
        if not Item.Get(Rec."No.") then
            exit;

        // 5️⃣ Get available inventory
        Item.CalcFields(Inventory);
        AvailableQty := Item.Inventory;

        // 6️⃣ Get minimum stock threshold from setup
        MinStock := SetupMgt.GetMinimumStockThreshold();

        // 7️⃣ Enforce rule
        if AvailableQty < MinStock then
            Error(
                'Item %1 has available stock %2, which is below the minimum allowed threshold of %3.',
                Item."No.",
                AvailableQty,
                MinStock);

    end;

}
