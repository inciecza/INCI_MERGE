report 70804 "Bid Sales Quote DT_Inc"
{
    ApplicationArea = All;
    Caption = 'Bid Sales Quote DT';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './src/layout/Bid Sales Quote DT.rdlc';
    dataset
    {
        dataitem(BidQuoteLine; "Bid Quote Line-INC")
        {
            column(SelltoCustomerName; "Sell-to Customer Name")
            {
            }
            column(SelltoCustomerName2; '')
            {
            }
            column(SelltoCity; city)
            {
            }
            column(CompanyInfAddres; CompanyInformation.Address)
            { }
            column(CompanyInfAddres2; CompanyInformation."Address 2")
            { }
            column(CompanyInfPhone; CompanyInformation."Phone No.")
            { }
            column(CompanyInfFax; CompanyInformation."Fax No.")
            { }
            column(CompanyInfEMail; CompanyInfEMail)
            { }
            column(Description; "Item Description")
            { }

            column(Unit_of_Measure_Code; "Unit of Measure")
            { }
            column(Quantity; Quantity)
            { }
            column(Unit_Price; "Unit Price")
            { }
            column(Amount; "Line Amount")
            { }

            column(ManufacturerCode; ManufacturerCode)
            { }
            column(ItemBarcode; ItemBarcode)
            { }
            column(LineNo; "Document Line No.")
            { }
            column(Expiration_Date; ExpirationDateText)
            { }
            dataitem("Bid Header-INC"; "Bid Header-INC")
            {
                DataItemLinkReference = BidQuoteLine;
                DataItemLink = "No." = FIELD("Bid No.");

                column(InciEczaID; "Bid Registration No.")
                { }
                column(IsinAdi; "Bid Name")
                { }
                column(AlımTuru; "Bid Type")
                { }
                column(HastaAdi; "Patient Name")
                { }
                column(PaymentTermDays; PaymentTermDays)
                { }

                trigger OnAfterGetRecord()
                begin
                    // "120G" -> "120"
                    PaymentTermDays := DelChr("Payment Terms Code", '=', DelChr("Payment Terms Code", '=', '0123456789'));
                end;
            }
            trigger OnPreDataItem()
            begin
                SetRange("Bid No.", GeneralBidNo);
                SetRange("Sell-to Customer No.", CustomerNo);
            end;

            trigger OnAfterGetRecord()
            var
                LItem: Record Item;
                LVendor: Record Vendor;
                LManufacturer: Record Manufacturer;
            begin
                Clear(ManufacturerCode);
                Clear(ItemBarcode);
                Clear(LItem);
                Clear(LineNo);
                LItem.SetLoadFields("No.", "GTIN");
                if LItem.Get("Item No.") then begin
                    LineNo += 1;
                    ItemBarcode := LItem.GTIN;
                    Clear(LManufacturer);
                    if LManufacturer.Get(LItem."Manufacturer Code") then
                        ManufacturerCode := LManufacturer.Name;
                end;
                ExpirationDateText := GetExpirationDateText(BidQuoteLine);
            end;
        }

    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(GroupName)
                {
                }
            }
        }
        actions
        {
            area(Processing)
            {
            }
        }
    }
    trigger OnPreReport()
    begin
        Clear(CompanyInformation);
        CompanyInformation.get();
        CompanyInfEMail := 'ihale@incieczadeposu.com';
    end;

    procedure SetParameters(pBidNo: Code[20]; pCustomer: Code[20])
    begin
        GeneralBidNo := pBidNo;
        CustomerNo := pCustomer;
    end;

    // Satıra bağlı satın alma talep satırlarındaki en yakın miad tarihi; hiçbiri dolu değilse boş.
    local procedure GetExpirationDateText(pBidQuoteLine: Record "Bid Quote Line-INC"): Text[10]
    var
        LPurchReqLine: Record "Bid Purchase Request Line-INC";
        LExpirationDate: Date;
    begin
        LPurchReqLine.SetLoadFields("Expiration Date");
        LPurchReqLine.SetRange("Bid No.", pBidQuoteLine."Bid No.");
        LPurchReqLine.SetRange("Document Line No.", pBidQuoteLine."Document Line No.");
        LPurchReqLine.SetFilter("Expiration Date", '<>%1', 0D);
        if LPurchReqLine.FindSet() then
            repeat
                if (LExpirationDate = 0D) or (LPurchReqLine."Expiration Date" < LExpirationDate) then
                    LExpirationDate := LPurchReqLine."Expiration Date";
            until LPurchReqLine.Next() = 0;

        if LExpirationDate = 0D then
            exit('');
        exit(Format(LExpirationDate, 0, '<Day,2>.<Month,2>.<Year4>'));
    end;

    var
        CompanyInformation: Record "Company Information";
        CompanyInfEMail: Text[50];
        ManufacturerCode: Text[100];
        ItemBarcode: code[50];
        LineNo: Integer;
        GeneralBidNo: Code[20];
        CustomerNo: Code[20];
        PaymentTermDays: Text[10];
        ExpirationDateText: Text[10];
}
