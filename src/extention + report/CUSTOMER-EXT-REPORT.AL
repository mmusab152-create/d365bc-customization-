// reportextension 50110 CustomerStatementExcelExt extends 1316
// {
//     requestpage
//     {
//         actions
//         {
//             addlast(Processing)
//             {
//                 action(ExportToExcel)
//                 {
//                     Caption = 'Export to Excel';
//                     ApplicationArea = All;
//                     Image = Export;

//                     Promoted = true;
//                     PromotedCategory = Process;

//                     trigger OnAction()
//                     var
//                         Cust: Record Customer;
//                         ExportCU: Codeunit "Customer Excel Export CU";
//                     begin
//                         // ✅ Get filters from report
//                         Cust.CopyFilters(Rec);

//                         ExportCU.ExportCustomerStatement(Cust);
//                     end;
//                 }
//             }
//         }
//     }
// }
