report 50102 "Export GL Detailed Layout V2"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    ProcessingOnly = false;
    DefaultLayout = Excel;
    ExcelLayout = 'GL_Detailed_Template_V2.xlsx';
    Caption = 'Export G/L Details Modern V2';

    dataset
    {
        dataitem(GLAccount; "G/L Account")
        {
            RequestFilterFields = "No.";
            DataItemTableView = sorting("No.");

            dataitem(OutputLine; Integer)
            {
                DataItemTableView = sorting(Number);

                // Header / banner fields
                column(Header_Company_Name; HeaderCompanyName) { }
                column(Header_Location; HeaderLocation) { }
                column(Header_Printed_DateTime; HeaderPrintedDateTime) { }
                column(Header_User; HeaderUser) { }
                column(Header_Period; HeaderPeriod) { }
                column(Header_Time_Zone; HeaderTimeZone) { }
                column(Header_Report_Title; HeaderReportTitle) { }
                column(Header_GL_Account_Filter; HeaderGLAccountFilter) { }

                // Body fields
                column(Line_Type; LineType) { }
                column(Account_No_Name; AccountNoName) { }
                column(Month_Date; MonthDateText) { }
                column(Document_No; DocumentNo) { }
                column(Description; LineDescription) { }
                column(Debit; DebitAmount) { }
                column(Credit; CreditAmount) { }
                column(Balance; BalanceAmount) { }
                column(Running_Balance; BalanceAmount) { }
                column(Entry_No; EntryNo) { }

                trigger OnPreDataItem()
                begin
                    BuildAccountLines();

                    if LineCount = 0 then
                        CurrReport.Break();

                    SetRange(Number, 1, LineCount);
                end;

                trigger OnAfterGetRecord()
                begin
                    LoadLine(Number);
                end;
            }
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filters)
                {
                    field(PostingDateFilter; PostingDateFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Posting Date Filter';
                        ToolTip = 'Enter posting date filter. Example: 01/01/2026..31/01/2026';
                    }
                }
            }
        }
    }

    trigger OnPreReport()
    begin
        CompanyInfo.Get();

        HeaderCompanyName := CompanyInfo.Name;

        HeaderLocation := '';
        if CompanyInfo.City <> '' then
            HeaderLocation := CompanyInfo.City;

        if CompanyInfo."Country/Region Code" <> '' then begin
            if HeaderLocation <> '' then
                HeaderLocation := HeaderLocation + ', ' + CompanyInfo."Country/Region Code"
            else
                HeaderLocation := CompanyInfo."Country/Region Code";
        end;

        HeaderPrintedDateTime := CurrentDateTime;
        HeaderUser := UserId;

        if PostingDateFilter <> '' then
            HeaderPeriod := PostingDateFilter
        else
            HeaderPeriod := 'All Dates';

        HeaderTimeZone := 'UTC+05:00';
        HeaderReportTitle := 'G/L Detailed Report';

        HeaderGLAccountFilter := GLAccount.GetFilter("No.");
        if HeaderGLAccountFilter = '' then
            HeaderGLAccountFilter := 'All Accounts';
    end;

    var
        GLEntry: Record "G/L Entry";
        CompanyInfo: Record "Company Information";

        // Header fields
        HeaderCompanyName: Text[100];
        HeaderLocation: Text[150];
        HeaderPrintedDateTime: DateTime;
        HeaderUser: Text[100];
        HeaderPeriod: Text[100];
        HeaderTimeZone: Text[50];
        HeaderReportTitle: Text[100];
        HeaderGLAccountFilter: Text[100];

        // Current output line fields
        LineType: Text[30];
        AccountNoName: Text[150];
        MonthDateText: Text[30];
        DocumentNo: Code[20];
        LineDescription: Text[100];
        DebitAmount: Decimal;
        CreditAmount: Decimal;
        BalanceAmount: Decimal;
        EntryNo: Integer;

        // Account totals
        RunningBalance: Decimal;
        AccountDebitTotal: Decimal;
        AccountCreditTotal: Decimal;
        EntryCount: Integer;

        // Request filter
        PostingDateFilter: Text[100];

        // Temporary output storage
        LineCount: Integer;
        LineTypeList: List of [Text];
        AccountNoNameList: List of [Text];
        MonthDateTextList: List of [Text];
        DocumentNoList: List of [Text];
        DescriptionList: List of [Text];
        DebitList: List of [Decimal];
        CreditList: List of [Decimal];
        BalanceList: List of [Decimal];
        EntryNoList: List of [Integer];

    local procedure BuildAccountLines()
    var
        DetailDebit: Decimal;
        DetailCredit: Decimal;
    begin
        ClearLists();

        RunningBalance := 0;
        AccountDebitTotal := 0;
        AccountCreditTotal := 0;
        EntryCount := 0;

        GLEntry.Reset();
        GLEntry.SetCurrentKey("G/L Account No.", "Posting Date", "Entry No.");
        GLEntry.SetRange("G/L Account No.", GLAccount."No.");

        if PostingDateFilter <> '' then
            GLEntry.SetFilter("Posting Date", PostingDateFilter);

        if not GLEntry.FindSet() then
            exit;

        // Account heading row
        AddLine(
            'ACCOUNT_HEADER',
            GLAccount."No." + '  ' + GLAccount.Name,
            '',
            '',
            '',
            0,
            0,
            0,
            0);

        // Column heading row
        AddLine(
            'COLUMN_HEADER',
            '',
            'Month/Date',
            'Document No.',
            'Description',
            0,
            0,
            0,
            0);

        repeat
            EntryCount += 1;

            if GLEntry.Amount >= 0 then begin
                DetailDebit := GLEntry.Amount;
                DetailCredit := 0;
            end else begin
                DetailDebit := 0;
                DetailCredit := Abs(GLEntry.Amount);
            end;

            AccountDebitTotal += DetailDebit;
            AccountCreditTotal += DetailCredit;

            RunningBalance += GLEntry.Amount;

            // Detail row
            AddLine(
                'DETAIL',
                '',
                Format(GLEntry."Posting Date"),
                GLEntry."Document No.",
                GLEntry.Description,
                DetailDebit,
                DetailCredit,
                RunningBalance,
                GLEntry."Entry No.");

        until GLEntry.Next() = 0;

        // Total row after one complete account
        AddLine(
            'TOTAL',
            '',
            '',
            '',
            StrSubstNo('Total (%1 entries)', EntryCount),
            AccountDebitTotal,
            AccountCreditTotal,
            RunningBalance,
            0);

        // Blank row after total
        AddLine(
            'BLANK',
            '',
            '',
            '',
            '',
            0,
            0,
            0,
            0);
    end;

    local procedure AddLine(
        NewLineType: Text;
        NewAccountNoName: Text;
        NewMonthDateText: Text;
        NewDocumentNo: Text;
        NewDescription: Text;
        NewDebit: Decimal;
        NewCredit: Decimal;
        NewBalance: Decimal;
        NewEntryNo: Integer)
    begin
        LineTypeList.Add(NewLineType);
        AccountNoNameList.Add(NewAccountNoName);
        MonthDateTextList.Add(NewMonthDateText);
        DocumentNoList.Add(NewDocumentNo);
        DescriptionList.Add(NewDescription);
        DebitList.Add(NewDebit);
        CreditList.Add(NewCredit);
        BalanceList.Add(NewBalance);
        EntryNoList.Add(NewEntryNo);

        LineCount += 1;
    end;

    local procedure LoadLine(Index: Integer)
    begin
        LineType := CopyStr(LineTypeList.Get(Index), 1, MaxStrLen(LineType));
        AccountNoName := CopyStr(AccountNoNameList.Get(Index), 1, MaxStrLen(AccountNoName));
        MonthDateText := CopyStr(MonthDateTextList.Get(Index), 1, MaxStrLen(MonthDateText));
        DocumentNo := CopyStr(DocumentNoList.Get(Index), 1, MaxStrLen(DocumentNo));
        LineDescription := CopyStr(DescriptionList.Get(Index), 1, MaxStrLen(LineDescription));
        DebitAmount := DebitList.Get(Index);
        CreditAmount := CreditList.Get(Index);
        BalanceAmount := BalanceList.Get(Index);
        EntryNo := EntryNoList.Get(Index);
    end;

    local procedure ClearLists()
    begin
        Clear(LineTypeList);
        Clear(AccountNoNameList);
        Clear(MonthDateTextList);
        Clear(DocumentNoList);
        Clear(DescriptionList);
        Clear(DebitList);
        Clear(CreditList);
        Clear(BalanceList);
        Clear(EntryNoList);

        LineCount := 0;
    end;
}