codeunit 70803 "Guaranty Limit Mgt_Inc"
{
    /// <summary>
    /// Banka bazinda Nakti / Gayri Nakti limit toplamlarini ve Verilen + Aktif teminatlarin
    /// kullanilan tutarlarini hesaplar. Kullanilan tutar, teminat hareketlerindeki Amount (LCY)
    /// toplaminin ters isaretlisidir, yani eksi doner (kalan = limit + kullanilan).
    /// </summary>
    procedure CalcBankLimits(pBankCode: Code[3]; var pCashLimit: Decimal; var pNonCashLimit: Decimal; var pUsedCash: Decimal; var pUsedNonCash: Decimal)
    var
        BankLimit: Record "Bank Limit-B2F";
        Guaranty: Record "Guaranty-B2F";
        GuarantyLedgerEntry: Record "Guaranty Ledger Entry-B2F";
    begin
        pCashLimit := 0;
        pNonCashLimit := 0;
        pUsedCash := 0;
        pUsedNonCash := 0;
        if pBankCode = '' then
            exit;

        BankLimit.SetRange("Bank Code", pBankCode);
        BankLimit.SetRange("Limit Classification", BankLimit."Limit Classification"::Cash);
        BankLimit.CalcSums("Limit Amount");
        pCashLimit := BankLimit."Limit Amount";

        BankLimit.SetRange("Limit Classification", BankLimit."Limit Classification"::"Non-Cash");
        BankLimit.CalcSums("Limit Amount");
        pNonCashLimit := BankLimit."Limit Amount";

        Guaranty.SetRange(Type, Guaranty.Type::Sent);
        Guaranty.SetRange("Posting Status", Guaranty."Posting Status"::Active);
        Guaranty.SetRange("Bank Code", pBankCode);
        if Guaranty.FindSet() then
            repeat
                GuarantyLedgerEntry.Reset();
                GuarantyLedgerEntry.SetRange("Guaranty No.", Guaranty."No.");
                GuarantyLedgerEntry.CalcSums("Amount (LCY)");
                if IsCashGuaranty(Guaranty) then
                    pUsedCash -= GuarantyLedgerEntry."Amount (LCY)"
                else
                    pUsedNonCash -= GuarantyLedgerEntry."Amount (LCY)";
            until Guaranty.Next() = 0;
    end;

    /// <summary>Teminat tipinin banka limit tipi Nakti ise true (bulunamazsa Nakti kabul edilir).</summary>
    procedure IsCashGuaranty(var pGuaranty: Record "Guaranty-B2F"): Boolean
    var
        GuarantyType: Record "Guaranty Type-B2F";
        BankLimitType: Record "Bank Limit Type-B2F";
        LimitCode: Code[20];
    begin
        if GuarantyType.Get(pGuaranty."Guaranty Type") then
            LimitCode := GuarantyType."Bank Limit Type";
        if LimitCode = '' then
            LimitCode := pGuaranty."Bank Limit Type";
        if LimitCode = '' then
            exit(true);
        if BankLimitType.Get(LimitCode) then
            exit(BankLimitType.Classification = BankLimitType.Classification::Cash);
        exit(true);
    end;

    /// <summary>Release oncesi kontrol: Verilen teminatin tutari banka kalan limitini asiyorsa hata verir.</summary>
    procedure CheckLimitOnRelease(var pGuaranty: Record "Guaranty-B2F")
    var
        BankLimit: Record "Bank Limit-B2F";
        CashLimit: Decimal;
        NonCashLimit: Decimal;
        UsedCash: Decimal;
        UsedNonCash: Decimal;
        Remaining: Decimal;
        AmountLCY: Decimal;
        IsCash: Boolean;
        LimitErr: Label '%2 bankasının %1 limiti yetersiz.\Kalan limit: %3\Teminat tutarı: %4', Comment = '%1 = Cash or Non-Cash, %2 = bank, %3 = remaining, %4 = amount';
        CashTxt: Label 'nakti';
        NonCashTxt: Label 'gayri nakti';
        NoBankErr: Label 'Verilen teminatı Release etmeden önce Banka Kodu girilmelidir.';
    begin
        if pGuaranty.Type <> pGuaranty.Type::Sent then
            exit;
        if pGuaranty."Bank Code" = '' then
            Error(NoBankErr);

        IsCash := IsCashGuaranty(pGuaranty);

        // Banka limit tablosunda bu banka ve siniflandirma icin limit tanimi yoksa kontrol yapilmaz
        BankLimit.SetRange("Bank Code", pGuaranty."Bank Code");
        if IsCash then
            BankLimit.SetRange("Limit Classification", BankLimit."Limit Classification"::Cash)
        else
            BankLimit.SetRange("Limit Classification", BankLimit."Limit Classification"::"Non-Cash");
        if BankLimit.IsEmpty() then
            exit;

        CalcBankLimits(pGuaranty."Bank Code", CashLimit, NonCashLimit, UsedCash, UsedNonCash);

        AmountLCY := pGuaranty.Amount;
        if (pGuaranty."Currency Code" <> '') and (pGuaranty."Currency Factor" <> 0) then
            AmountLCY := pGuaranty.Amount / pGuaranty."Currency Factor";

        if IsCash then begin
            Remaining := CashLimit + UsedCash;
            if AmountLCY > Remaining then
                Error(LimitErr, CashTxt, pGuaranty."Bank Code", Format(Remaining, 0, '<Precision,2:2><Standard Format,0>'), Format(AmountLCY, 0, '<Precision,2:2><Standard Format,0>'));
        end else begin
            Remaining := NonCashLimit + UsedNonCash;
            if AmountLCY > Remaining then
                Error(LimitErr, NonCashTxt, pGuaranty."Bank Code", Format(Remaining, 0, '<Precision,2:2><Standard Format,0>'), Format(AmountLCY, 0, '<Precision,2:2><Standard Format,0>'));
        end;
    end;
}
