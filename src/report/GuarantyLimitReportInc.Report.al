report 70828 "Guaranty Limit Report_Inc"
{
    ApplicationArea = All;
    Caption = 'Guaranty Limit Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/layout/Guaranty Limit Report.rdlc';

    dataset
    {
        dataitem(Guaranty; "Guaranty-B2F")
        {
            DataItemTableView = sorting("No.") where(Type = const(Sent), "Posting Status" = filter(<> Inactive));
            RequestFilterFields = "Bank Code", "Guaranty Type", "Posting Status";

            trigger OnPreDataItem()
            begin
                LoadBankLimits();
            end;

            trigger OnAfterGetRecord()
            begin
                ProcessGuaranty();
            end;
        }
        dataitem(Buffer; "Guaranty Limit Buffer_Inc")
        {
            DataItemTableView = sorting(Section, "Bank Code", "Guaranty Type", "Row Level", Description);

            column(RowLevel; ReportLevel)
            {
            }
            column(BankName; Buffer."Bank Name")
            {
            }
            column(TypeName; Buffer."Type Name")
            {
            }
            column(DetailName; Buffer.Description)
            {
            }
            column(TotalLimit; Buffer."Total Limit")
            {
            }
            column(CashLimit; Buffer."Cash Limit")
            {
            }
            column(NonCashLimit; Buffer."Non-Cash Limit")
            {
            }
            column(UsedCashCredit; Buffer."Used Cash Credit")
            {
            }
            column(UsedNonCashCredit; Buffer."Used Non-Cash Credit")
            {
            }
            column(TotalRemainingLimit; Buffer."Total Remaining Limit")
            {
            }
            column(CashRemainingLimit; Buffer."Cash Remaining Limit")
            {
            }
            column(NonCashRemainingLimit; Buffer."Non-Cash Remaining Limit")
            {
            }

            trigger OnPreDataItem()
            begin
                CalcDerivedAmounts();
            end;

            trigger OnAfterGetRecord()
            begin
                if (not ShowDetail) and (Buffer."Row Level" = 2) then
                    CurrReport.Skip();
                if Buffer.Section = 1 then
                    ReportLevel := 3
                else
                    ReportLevel := Buffer."Row Level";
            end;
        }
    }

    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';
                    field(ShowDetail; ShowDetail)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Detail';
                        ToolTip = 'Specifies whether the detail lines are shown under each guaranty type.';
                    }
                }
            }
        }
    }

    local procedure LoadBankLimits()
    var
        BankLimit: Record "Bank Limit-B2F";
        GuarantyType: Record "Guaranty Type-B2F";
        LimitCodes: List of [Code[20]];
        TypeFilter: Text;
    begin
        // Banka limit tablosundaki tum kayitlar, teminatta kullanilmasa da raporda gorunur
        if Guaranty.GetFilter("Bank Code") <> '' then
            BankLimit.SetFilter("Bank Code", Guaranty.GetFilter("Bank Code"));

        TypeFilter := Guaranty.GetFilter("Guaranty Type");
        if TypeFilter <> '' then begin
            GuarantyType.SetFilter(Code, TypeFilter);
            if GuarantyType.FindSet() then
                repeat
                    LimitCodes.Add(GuarantyType."Bank Limit Type");
                until GuarantyType.Next() = 0;
        end;

        if BankLimit.FindSet() then
            repeat
                if (TypeFilter = '') or LimitCodes.Contains(BankLimit."Limit Code") then
                    AddBankLimit(BankLimit);
            until BankLimit.Next() = 0;
    end;

    local procedure AddBankLimit(BankLimit: Record "Bank Limit-B2F")
    var
        CashLimit: Decimal;
        NonCashLimit: Decimal;
    begin
        if IsCashLimit(BankLimit."Limit Code") then
            CashLimit := BankLimit."Limit Amount"
        else
            NonCashLimit := BankLimit."Limit Amount";

        SetBankName(BankLimit."Bank Code", BankLimit."Bank Name");
        SetTypeName(BankLimit."Bank Code", BankLimit."Limit Code", GetLimitTypeName(BankLimit."Limit Code"));

        AddAmounts(0, BankLimit."Bank Code", BankLimit."Limit Code", 1, '', CashLimit, NonCashLimit, 0, 0);
        AddAmounts(0, BankLimit."Bank Code", '', 0, '', CashLimit, NonCashLimit, 0, 0);
        AddAmounts(1, '', '', 0, '', CashLimit, NonCashLimit, 0, 0);
    end;

    local procedure ProcessGuaranty()
    var
        GuarantyType: Record "Guaranty Type-B2F";
        GuarantyLedgerEntry: Record "Guaranty Ledger Entry-B2F";
        LimitCode: Code[20];
        TypeCode: Code[20];
        UsedCash: Decimal;
        UsedNonCash: Decimal;
        TypeName: Text[100];
        SourceName: Text[100];
    begin
        // Teminat tipi -> Banka limit tipi -> Nakit / Gayri Nakit siniflandirmasi
        TypeName := Guaranty."Guaranty Type";
        if GuarantyType.Get(Guaranty."Guaranty Type") then begin
            LimitCode := GuarantyType."Bank Limit Type";
            if GuarantyType.Description <> '' then
                TypeName := GuarantyType.Description;
        end;
        if LimitCode = '' then
            LimitCode := Guaranty."Bank Limit Type";

        // Teminat tipi satiri limit koduna gore gruplanir; boylece her limit bir kez sayilir
        TypeCode := LimitCode;
        if TypeCode = '' then
            TypeCode := Guaranty."Guaranty Type";

        // Kullanilan kredi (teminat hareketleri) raporda eksi gosterilir
        GuarantyLedgerEntry.SetRange("Guaranty No.", Guaranty."No.");
        GuarantyLedgerEntry.CalcSums("Amount (LCY)");
        if IsCashLimit(LimitCode) then
            UsedCash := -GuarantyLedgerEntry."Amount (LCY)"
        else
            UsedNonCash := -GuarantyLedgerEntry."Amount (LCY)";

        SetBankName(Guaranty."Bank Code", Guaranty."Bank Name");
        GetRow(0, Guaranty."Bank Code", TypeCode, 1, '');
        if Buffer."Type Name" = '' then
            SetTypeName(Guaranty."Bank Code", TypeCode, TypeName);

        // Aciklama satiri (Seviye 2, kaynak adi) ve ust toplamlar
        SourceName := CopyStr(Guaranty."Source Name", 1, 100);
        AddAmounts(0, Guaranty."Bank Code", TypeCode, 2, SourceName, 0, 0, UsedCash, UsedNonCash);
        AddAmounts(0, Guaranty."Bank Code", TypeCode, 1, '', 0, 0, UsedCash, UsedNonCash);
        AddAmounts(0, Guaranty."Bank Code", '', 0, '', 0, 0, UsedCash, UsedNonCash);
        AddAmounts(1, '', '', 0, '', 0, 0, UsedCash, UsedNonCash);
    end;

    local procedure IsCashLimit(LimitCode: Code[20]): Boolean
    var
        BankLimitType: Record "Bank Limit Type-B2F";
    begin
        if LimitCode <> '' then
            if BankLimitType.Get(LimitCode) then
                exit(BankLimitType.Classification = BankLimitType.Classification::Cash);
        exit(true);
    end;

    local procedure GetLimitTypeName(LimitCode: Code[20]): Text[100]
    var
        GuarantyType: Record "Guaranty Type-B2F";
        BankLimitType: Record "Bank Limit Type-B2F";
    begin
        // Limit koduna tek teminat tipi bagliysa onun adi, degilse limit tipinin adi kullanilir
        GuarantyType.SetRange("Bank Limit Type", LimitCode);
        if GuarantyType.Count() = 1 then
            if GuarantyType.FindFirst() then
                if GuarantyType.Description <> '' then
                    exit(GuarantyType.Description);
        if BankLimitType.Get(LimitCode) then
            if BankLimitType.Description <> '' then
                exit(BankLimitType.Description);
        exit(LimitCode);
    end;

    local procedure SetBankName(BankCode: Code[3]; BankName: Text)
    begin
        GetRow(0, BankCode, '', 0, '');
        if Buffer."Bank Name" <> '' then
            exit;
        Buffer."Bank Name" := CopyStr(BankName, 1, MaxStrLen(Buffer."Bank Name"));
        Buffer.Modify();
    end;

    local procedure SetTypeName(BankCode: Code[3]; TypeCode: Code[20]; TypeName: Text[100])
    begin
        GetRow(0, BankCode, TypeCode, 1, '');
        Buffer."Type Name" := TypeName;
        Buffer.Modify();
    end;

    local procedure GetRow(pSection: Integer; pBankCode: Code[3]; pTypeCode: Code[20]; pLevel: Integer; pDescription: Text[100])
    begin
        if Buffer.Get(pSection, pBankCode, pTypeCode, pLevel, pDescription) then
            exit;
        Buffer.Init();
        Buffer.Section := pSection;
        Buffer."Bank Code" := pBankCode;
        Buffer."Guaranty Type" := pTypeCode;
        Buffer."Row Level" := pLevel;
        Buffer.Description := pDescription;
        Buffer.Insert();
    end;

    local procedure AddAmounts(pSection: Integer; pBankCode: Code[3]; pTypeCode: Code[20]; pLevel: Integer; pDescription: Text[100]; pCashLimit: Decimal; pNonCashLimit: Decimal; pUsedCash: Decimal; pUsedNonCash: Decimal)
    begin
        GetRow(pSection, pBankCode, pTypeCode, pLevel, pDescription);
        Buffer."Cash Limit" += pCashLimit;
        Buffer."Non-Cash Limit" += pNonCashLimit;
        Buffer."Used Cash Credit" += pUsedCash;
        Buffer."Used Non-Cash Credit" += pUsedNonCash;
        Buffer.Modify();
    end;

    local procedure CalcDerivedAmounts()
    begin
        // Excel formulleri:
        //   Limit Toplam            = Nakti Limit + G.Nakti Limit
        //   Nakti Kredi Kalan Limit = Nakti Limit + Kullanilan Nakti Kredi
        //   G.Nakti Kalan Limit     = G.Nakti Limit + Kullanilan G.Nakti Kredi
        //   Toplam Kalan Limit      = Nakti Kalan + G.Nakti Kalan
        Buffer.Reset();
        if Buffer.FindSet() then
            repeat
                Buffer."Total Limit" := Buffer."Cash Limit" + Buffer."Non-Cash Limit";
                Buffer."Cash Remaining Limit" := Buffer."Cash Limit" + Buffer."Used Cash Credit";
                Buffer."Non-Cash Remaining Limit" := Buffer."Non-Cash Limit" + Buffer."Used Non-Cash Credit";
                Buffer."Total Remaining Limit" := Buffer."Cash Remaining Limit" + Buffer."Non-Cash Remaining Limit";
                Buffer.Modify();
            until Buffer.Next() = 0;
        Buffer.Reset();
    end;

    var
        ReportLevel: Integer;
        ShowDetail: Boolean;
}
