codeunit 70801 "InciGeneral2_Inc"
{
    Permissions = TableData 17 = rimd,
                  TableData 21 = rimd,
                  TableData 25 = rimd,
                  TableData 32 = rimd,
                  TableData 45 = rimd,
                  TableData 112 = rimd,
                  TableData 113 = rimd,
                  TableData 115 = rimd,
                  TableData 123 = rimd,
                  TableData 125 = rimd,
                  TableData 169 = rimd,
                  TableData 203 = rimd,
                  TableData 271 = rimd,
                  TableData 379 = rimd,
                  TableData 380 = rimd,
                  TableData 480 = rimd,
                  TableData 5601 = rimd,
                  TableData 5802 = rimd;

    procedure InsertDimSetEntryIfMissing(prmDimCode: Code[20]; prmDimValue: Code[20]; prmEntryNo: Integer; prmDimSetID: Integer): Boolean
    var
        recDimSetEntry: Record "Dimension Set Entry";
    begin
        IF recDimSetEntry.GET(prmDimSetID, prmDimCode) THEN
            EXIT(FALSE); //Bu Set ID'de bu boyut kodu zaten var, dokunma

        recDimSetEntry.INIT();
        recDimSetEntry."Dimension Set ID" := prmDimSetID;
        recDimSetEntry."Dimension Code" := prmDimCode;
        recDimSetEntry.VALIDATE("Dimension Value Code", prmDimValue);
        recDimSetEntry.INSERT(TRUE);
        EXIT(TRUE);
    end;

    procedure CreateSerialNoTxt(pEntryNo: Integer; PItemLedgerEntryType: Enum "Item Ledger Entry Type")
    var
        LSerialNoMaster: Record "Serial No. Master-B2F";
        LItem: Record Item;
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        FileName: Text;
        QRCodeTxt: Text;
        HasLines: Boolean;
    begin
        LSerialNoMaster.SetRange("Last ILE Entry No.", pEntryNo);
        LSerialNoMaster.SetRange("Last Entry Type", PItemLedgerEntryType);

        if LSerialNoMaster.FindSet() then begin
            TempBlob.CreateOutStream(OutStr, TextEncoding::UTF8);
            repeat
                LItem.Get(LSerialNoMaster."Item No.");

                QRCodeTxt := GetSerialNoQRCodeTxt(LSerialNoMaster, LItem.GTIN);
                if QRCodeTxt <> '' then begin
                    OutStr.WriteText(QRCodeTxt);
                    OutStr.WriteText(); // satır sonu (CRLF)
                    HasLines := true;
                end;
            until LSerialNoMaster.Next() = 0;
        end;

        if HasLines then begin
            TempBlob.CreateInStream(InStr, TextEncoding::UTF8);
            FileName := StrSubstNo('SerialNo_%1.txt', pEntryNo);
            DownloadFromStream(InStr, 'Seri No Txt', '', '', FileName);
        end;
    end;

    // 01 + GTIN + 21 + Serial + ;17 + SKT (YYMMDD) + 10 + Lot
    // Değerlerden biri boşsa karekod üretilmez, boş döner.
    procedure GetSerialNoQRCodeTxt(pSerialNoMaster: Record "Serial No. Master-B2F"; pGTIN: Code[14]): Text
    begin
        if (pGTIN = '') or
           (pSerialNoMaster."Serial No." = '') or
           (pSerialNoMaster."Expiration Date" = 0D) or
           (pSerialNoMaster."Lot No." = '')
        then
            exit('');

        // 31.01.2029 -> 290131
        exit(
            '01' + pGTIN +
            '21' + pSerialNoMaster."Serial No." +
            ';17' + Format(pSerialNoMaster."Expiration Date", 0, '<Year,2><Month,2><Day,2>') +
            '10' + pSerialNoMaster."Lot No.");
    end;

    #region InspectionPlanStatusMail
    // pStatusType: 1 = Yeni (IPLN), 2 = Geliştiriliyor (IPLG), 3 = Onaylandı (IPLO)
    procedure InspectionPlanStatusMailSend(pInspectionCode: Code[20]; pDescription: Text; pStatusType: Integer): Boolean
    var
        LMailingGroup: Record "Mailing Group";
        LInciGeneral: Codeunit InciGeneral_Inc;
        LBody: TextBuilder;
        AttchInStream: InStream; // boş, ek yok
        lSendTo: List of [Text];
        lCCTo: List of [Text];
        lBCCTo: List of [Text];
        LMailGroupCode: Code[10];
        LSubject: Text[250];
        LStatusLine: Text;
        Text_Body1_Lbl: Label 'Merhaba,', Locked = true;
        Text_Body3_Lbl: Label 'İyi Çalışmalar.', Locked = true;
        Text_NewSubj_Lbl: Label 'İnceleme Planı Yeni Bilgisi Hk.', Locked = true;
        Text_DevSubj_Lbl: Label 'İnceleme Planı Geliştiriliyor Bilgisi Hk.', Locked = true;
        Text_CertSubj_Lbl: Label 'İnceleme Planı Onaylandı Bilgisi Hk.', Locked = true;
        Text_NewLine_Lbl: Label 'İnceleme Planı Yeni durumundadır.', Locked = true;
        Text_DevLine_Lbl: Label 'İnceleme Planı Geliştiriliyor durumuna alınmıştır.', Locked = true;
        Text_CertLine_Lbl: Label 'İnceleme Planı Onaylandı durumuna alınmıştır.', Locked = true;
        Text_Code_Lbl: Label 'İnceleme Kodu', Locked = true;
        Text_Desc_Lbl: Label 'İnceleme Açıklaması', Locked = true;
    begin
        case pStatusType of
            1:
                begin
                    LMailGroupCode := 'IPLN';
                    LSubject := Text_NewSubj_Lbl;
                    LStatusLine := Text_NewLine_Lbl;
                end;
            2:
                begin
                    LMailGroupCode := 'IPLG';
                    LSubject := Text_DevSubj_Lbl;
                    LStatusLine := Text_DevLine_Lbl;
                end;
            3:
                begin
                    LMailGroupCode := 'IPLO';
                    LSubject := Text_CertSubj_Lbl;
                    LStatusLine := Text_CertLine_Lbl;
                end;
            else
                exit(false);
        end;

        if not LMailingGroup.Get(LMailGroupCode) then
            exit(false);
        if LMailingGroup.TO_Inc = '' then
            exit(false);

        lSendTo := LMailingGroup.TO_Inc.Split(';');
        if LMailingGroup.CC_Inc <> '' then
            lCCTo := LMailingGroup.CC_Inc.Split(';');
        if LMailingGroup.BCC_Inc <> '' then
            lBCCTo := LMailingGroup.BCC_Inc.Split(';');

        LBody.Append(Text_Body1_Lbl + '<br><br>');
        LBody.Append('<b>' + Text_Code_Lbl + ':</b> ' + pInspectionCode + '<br>');
        LBody.Append('<b>' + Text_Desc_Lbl + ':</b> ' + pDescription + '<br><br>');
        LBody.Append(LStatusLine + '<br><br>');
        LBody.Append(Text_Body3_Lbl);

        exit(LInciGeneral.SendEmailviaSMTP(lSendTo, lCCTo, lBCCTo, LSubject, LBody.ToText(), AttchInStream, ''));
    end;
    #endregion InspectionPlanStatusMail

    procedure SetBidTransactionStatus(pInvoiceNo: Code[20]; pStatus: Boolean): Boolean
    var
        LHeader: Record "Sales Invoice Header";
    begin
        if not LHeader.Get(pInvoiceNo) then
            exit(false);
        if LHeader."Bid Transaction Status_Inc" = pStatus then
            exit(false);

        LHeader."Bid Transaction Status_Inc" := pStatus;
        LHeader.Modify(true);
        exit(true);
    end;
}
