report 50100 "Export G/L Detailed Excel"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = true;
    Caption = 'Export G/L Details to Excel';

    dataset
    {
        dataitem(GLEntry; "G/L Entry")
        {
            RequestFilterFields = "Posting Date", "G/L Account No.";
        }
    }

    trigger OnPostReport()
    begin
        ExportToExcel();
    end;

    local procedure ExportToExcel()
    var
        ExcelBuffer: Record "Excel Buffer" temporary;
        GLEntryRec: Record "G/L Entry";
        GLAccount: Record "G/L Account";
        StartRow: Integer;
        EndRow: Integer;
        RowNo: Integer;
        EntryCount: Integer;
        FilterText: Text;
        RunningBalance: Decimal;
        DebitAmount: Decimal;
        CreditAmount: Decimal;
    begin
        ExcelBuffer.DeleteAll();
        RowNo := 0;

        // Copy request page filters from report dataitem
        GLEntryRec.CopyFilters(GLEntry);

        // IMPORTANT FIX:
        // Apply G/L Account No. filter also on G/L Account table
        // because main loop is running on GLAccount, not directly on G/L Entry.
        if GLEntry.GetFilter("G/L Account No.") <> '' then
            GLAccount.SetFilter("No.", GLEntry.GetFilter("G/L Account No."));

        // ─── REPORT TITLE Row 1 ─────────────────────────────────────────────
        ExcelBuffer.NewRow();
        RowNo += 1;
        ExcelBuffer.AddColumn('G/L Account Detailed Ledger Report', false, '', true, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

        // ─── META INFO Row 2 ────────────────────────────────────────────────
        ExcelBuffer.NewRow();
        RowNo += 1;
        ExcelBuffer.AddColumn('Company: ' + CompanyName, false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Printed: ' + Format(Today, 0, '<Day,2>/<Month,2>/<Year4>'), false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('Printed By: ' + UserId, false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);

        // ─── POSTING DATE FILTER Row 3 ─────────────────────────────────────
        ExcelBuffer.NewRow();
        RowNo += 1;

        FilterText := GLEntryRec.GetFilter("Posting Date");

        ExcelBuffer.AddColumn('Posting Date:', false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);

        if FilterText <> '' then
            ExcelBuffer.AddColumn(FilterText, false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text)
        else
            ExcelBuffer.AddColumn('All Dates', false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);

        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

        // ─── G/L ACCOUNT FILTER Row 4 ──────────────────────────────────────
        ExcelBuffer.NewRow();
        RowNo += 1;

        FilterText := GLEntryRec.GetFilter("G/L Account No.");

        ExcelBuffer.AddColumn('G/L Account:', false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);

        if FilterText <> '' then
            ExcelBuffer.AddColumn(FilterText, false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text)
        else
            ExcelBuffer.AddColumn('All Accounts', false, '', false, true, false, '', ExcelBuffer."Cell Type"::Text);

        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
        ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

        // ─── BLANK SEPARATOR Row 5 ─────────────────────────────────────────
        ExcelBuffer.NewRow();
        RowNo += 1;

        // ════════════════════════════════════════════════════════════════════
        // MAIN DATA LOOP
        // ════════════════════════════════════════════════════════════════════
        if GLAccount.FindSet() then begin
            repeat
                // This is okay now because GLAccount itself is filtered above.
                GLEntryRec.SetRange("G/L Account No.", GLAccount."No.");

                if GLEntryRec.FindFirst() then begin

                    // ── ACCOUNT NAME HEADER ─────────────────────────────────
                    ExcelBuffer.NewRow();
                    RowNo += 1;

                    ExcelBuffer.AddColumn(
                        GLAccount."No." + '   ' + UpperCase(GLAccount.Name),
                        false, '', true, false, true, '', ExcelBuffer."Cell Type"::Text);

                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                    // ── COLUMN HEADERS ──────────────────────────────────────
                    ExcelBuffer.NewRow();
                    RowNo += 1;

                    ExcelBuffer.AddColumn('Month/Date', false, '', true, true, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('Document No.', false, '', true, true, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('Description', false, '', true, true, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('Debit', false, '', true, true, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('Credit', false, '', true, true, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('Balance', false, '', true, true, false, '', ExcelBuffer."Cell Type"::Text);

                    StartRow := RowNo + 1;
                    EntryCount := 0;
                    RunningBalance := 0;

                    // ── DATA ROWS ───────────────────────────────────────────
                    GLEntryRec.SetCurrentKey("Entry No.");

                    if GLEntryRec.FindSet() then
                        repeat
                            EntryCount += 1;

                            ExcelBuffer.NewRow();
                            RowNo += 1;

                            // Split Amount into Debit and Credit
                            if GLEntryRec.Amount >= 0 then begin
                                DebitAmount := GLEntryRec.Amount;
                                CreditAmount := 0;
                            end else begin
                                DebitAmount := 0;
                                CreditAmount := Abs(GLEntryRec.Amount);
                            end;

                            RunningBalance += GLEntryRec.Amount;

                            // A — Date
                            ExcelBuffer.AddColumn(
                                Format(GLEntryRec."Posting Date", 0, '<Day,2><Month Text,3><Year,2>'),
                                false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                            // B — Document No.
                            ExcelBuffer.AddColumn(
                                GLEntryRec."Document No.",
                                false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                            // C — Description
                            ExcelBuffer.AddColumn(
                                GLEntryRec.Description,
                                false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                            // D — Gap
                            ExcelBuffer.AddColumn(
                                '',
                                false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                            // E — Debit
                            if DebitAmount <> 0 then
                                ExcelBuffer.AddColumn(
                                    DebitAmount,
                                    false, '', false, false, false, '#,##0.00', ExcelBuffer."Cell Type"::Number)
                            else
                                ExcelBuffer.AddColumn(
                                    '',
                                    false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                            // F — Credit
                            if CreditAmount <> 0 then
                                ExcelBuffer.AddColumn(
                                    CreditAmount,
                                    false, '', false, false, false, '#,##0.00', ExcelBuffer."Cell Type"::Number)
                            else
                                ExcelBuffer.AddColumn(
                                    '',
                                    false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                            // G — Running Balance
                            ExcelBuffer.AddColumn(
                                RunningBalance,
                                false, '', false, false, false, '#,##0.00;-#,##0.00', ExcelBuffer."Cell Type"::Number);

                        until GLEntryRec.Next() = 0;

                    EndRow := RowNo;

                    // ── TOTAL ROW ───────────────────────────────────────────
                    ExcelBuffer.NewRow();
                    RowNo += 1;

                    ExcelBuffer.AddColumn(
                        'Total (' + Format(EntryCount) + ' entries)',
                        false, '', true, false, false, '', ExcelBuffer."Cell Type"::Text);

                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);
                    ExcelBuffer.AddColumn('', false, '', false, false, false, '', ExcelBuffer."Cell Type"::Text);

                    // E — Total Debit
                    ExcelBuffer.AddColumn(
                        '=SUM(E' + Format(StartRow) + ':E' + Format(EndRow) + ')',
                        true, '', true, false, false, '#,##0.00', ExcelBuffer."Cell Type"::Number);

                    // F — Total Credit
                    ExcelBuffer.AddColumn(
                        '=SUM(F' + Format(StartRow) + ':F' + Format(EndRow) + ')',
                        true, '', true, false, false, '#,##0.00', ExcelBuffer."Cell Type"::Number);

                    // G — Net Balance
                    ExcelBuffer.AddColumn(
                        RunningBalance,
                        false, '', true, false, false, '#,##0.00;-#,##0.00', ExcelBuffer."Cell Type"::Number);

                    // ── BLANK SPACER BETWEEN ACCOUNTS ───────────────────────
                    ExcelBuffer.NewRow();
                    RowNo += 1;
                end;

            until GLAccount.Next() = 0;
        end;

        // ════════════════════════════════════════════════════════════════════
        // CREATE, FORMAT AND OPEN WORKBOOK
        // ════════════════════════════════════════════════════════════════════
        ExcelBuffer.CreateNewBook('GL_Detailed_Export');
        ExcelBuffer.WriteSheet('G/L Details', CompanyName, UserId);

        // Column widths
        ExcelBuffer.SetColumnWidth('A', 16);
        ExcelBuffer.SetColumnWidth('B', 20);
        ExcelBuffer.SetColumnWidth('C', 45);
        ExcelBuffer.SetColumnWidth('D', 3);
        ExcelBuffer.SetColumnWidth('E', 18);
        ExcelBuffer.SetColumnWidth('F', 18);
        ExcelBuffer.SetColumnWidth('G', 18);

        ExcelBuffer.CloseBook();
        ExcelBuffer.OpenExcel();
    end;
}
