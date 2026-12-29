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
            DataItemTableView = sorting("No.") where(Type = const(Sent));
            RequestFilterFields = "Bank Code", "Guaranty Type", "Posting Status";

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
            }
        }
    }

    local procedure ProcessGuaranty()
    var
        GuarantyType: Record "Guaranty Type-B2F";
        BankLimitType: Record "Bank Limit Type-B2F";
        BankLimit: Record "Bank Limit-B2F";
        GuarantyLedgerEntry: Record "Guaranty Ledger Entry-B2F";
        LimitCode: Code[20];
        IsCash: Boolean;
        TypeLimit: Decimal;
        UsedAmount: Decimal;
        TypeName: Text[100];
        SourceName: Text[100];
    begin
        // Teminat tipi -> Banka limit tipi -> Nakit / Gayri Nakit siniflandirmasi
        LimitCode := '';
        TypeName := Guaranty."Guaranty Type";
        if GuarantyType.Get(Guaranty."Guaranty Type") then begin
            LimitCode := GuarantyType."Bank Limit Type";
            if GuarantyType.Description <> '' then
                TypeName := GuarantyType.Description;
        end;
        if LimitCode = '' then
            LimitCode := Guaranty."Bank Limit Type";

        IsCash := true;
        if LimitCode <> '' then
            if BankLimitType.Get(LimitCode) then
                IsCash := BankLimitType.Classification = BankLimitType.Classification::Cash;

        // Kullanilan kredi (teminat hareketleri)
        GuarantyLedgerEntry.Reset();
        GuarantyLedgerEntry.SetRange("Guaranty No.", Guaranty."No.");
        GuarantyLedgerEntry.CalcSums("Amount (LCY)");
        UsedAmount := GuarantyLedgerEntry."Amount (LCY)";

        // Banka satiri (Seviye 0)
        GetRow(0, Guaranty."Bank Code", '', 0, '');
        if Buffer."Bank Name" = '' then begin
            Buffer."Bank Name" := Guaranty."Bank Name";
            Buffer.Modify();
        end;

        // Teminat tipi satiri (Seviye 1): limit banka + tip bazinda bir kez alinir
        if not Buffer.Get(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 1, '') then begin
            TypeLimit := 0;
            if LimitCode <> '' then begin
                BankLimit.Reset();
                BankLimit.SetRange("Bank Code", Guaranty."Bank Code");
                BankLimit.SetRange("Limit Code", LimitCode);
                BankLimit.CalcSums("Limit Amount");
                TypeLimit := BankLimit."Limit Amount";
            end;
            GetRow(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 1, '');
            Buffer."Type Name" := TypeName;
            Buffer.Modify();

            if IsCash then begin
                AddAmounts(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 1, '', TypeLimit, 0, 0, 0);
                AddAmounts(0, Guaranty."Bank Code", '', 0, '', TypeLimit, 0, 0, 0);
                AddAmounts(1, '', '', 0, '', TypeLimit, 0, 0, 0);
            end else begin
                AddAmounts(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 1, '', 0, TypeLimit, 0, 0);
                AddAmounts(0, Guaranty."Bank Code", '', 0, '', 0, TypeLimit, 0, 0);
                AddAmounts(1, '', '', 0, '', 0, TypeLimit, 0, 0);
            end;
        end;

        // Aciklama satiri (Seviye 2, kaynak adi) ve kullanilan krediler
        SourceName := CopyStr(Guaranty."Source Name", 1, 100);
        if IsCash then begin
            AddAmounts(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 2, SourceName, 0, 0, UsedAmount, 0);
            AddAmounts(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 1, '', 0, 0, UsedAmount, 0);
            AddAmounts(0, Guaranty."Bank Code", '', 0, '', 0, 0, UsedAmount, 0);
            AddAmounts(1, '', '', 0, '', 0, 0, UsedAmount, 0);
        end else begin
            AddAmounts(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 2, SourceName, 0, 0, 0, UsedAmount);
            AddAmounts(0, Guaranty."Bank Code", Guaranty."Guaranty Type", 1, '', 0, 0, 0, UsedAmount);
            AddAmounts(0, Guaranty."Bank Code", '', 0, '', 0, 0, 0, UsedAmount);
            AddAmounts(1, '', '', 0, '', 0, 0, 0, UsedAmount);
        end;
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
        Buffer."Used Cash Credit" := Buffer."Used Cash Credit" * -1;
        Buffer."Used Non-Cash Credit" += pUsedNonCash;
        Buffer."Used Non-Cash Credit" := Buffer."Used Non-Cash Credit" * -1;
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
}
