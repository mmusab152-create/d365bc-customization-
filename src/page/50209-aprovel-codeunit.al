codeunit 50209 "Simple Sales Approval Posting"
{
    [EventSubscriber(
        ObjectType::Codeunit,
        Codeunit::"Sales-Post",
        'OnBeforePostSalesDoc',
        '',
        false, false)]
    local procedure CheckApprovalBeforePosting(
        var SalesHeader: Record "Sales Header";
        var IsHandled: Boolean)
    begin
        // Only Sales Orders
        if SalesHeader."Document Type" <> SalesHeader."Document Type"::Order then
            exit;

        // Rejected → permanently blocked
        if SalesHeader."Custom Approval Status" =
           SalesHeader."Custom Approval Status"::Rejected then begin
            COMMIT;
            Error('This Sales Order has been rejected and cannot be posted.');
        end;

        // Approved → allow posting
        if SalesHeader."Custom Approval Status" =
           SalesHeader."Custom Approval Status"::Approved then
            exit;

        // Not approved → force Pending Approval
        SalesHeader."Custom Approval Status" :=
            SalesHeader."Custom Approval Status"::Pending;
        SalesHeader.Modify(true);

        // Save status before stopping posting
        COMMIT;

        Error('Sales Order requires approval before posting.');
    end;
}