pageextension 50100 BankReconExportExt extends "Bank Acc. Reconciliation"
{
    actions
    {
        addlast(Processing)
        {
            action(ExportReconExcel)
            {
                Caption = 'Export Reconciliation (Excel)';
                ApplicationArea = All;
                Image = Export;

                trigger OnAction()
                var
                    ExportCU: Codeunit "Bank Recon Export CU";
                begin
                    ExportCU.ExportReconciliation(Rec);
                end;
            }
        }
    }
}