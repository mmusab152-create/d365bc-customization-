// pageextension 50103 BankReconListExportExt extends "Bank Acc. Reconciliations"
// {
//     actions
//     {
//         addlast(Processing)
//         {
//             action(ExportMultiReconExcel)
//             {
//                 Caption = 'Export Selected Recon (Excel)';
//                 ApplicationArea = All;
//                 Image = Export;

//                 trigger OnAction()
//                 var
//                     ReconHeader: Record "Bank Acc. Reconciliation";
//                     ExportCU: Codeunit "Bank Recon Export CU1";
//                 begin
//                     // ✅ Get selected records from list page
//                     CurrPage.SetSelectionFilter(ReconHeader);

//                     if ReconHeader.IsEmpty() then
//                         Error('Please select at least one record.');

//                     // ✅ Call new multi export function
//                     ExportCU.ExportMultipleReconciliations(ReconHeader);
//                 end;
//             }
//         }
//     }
// }