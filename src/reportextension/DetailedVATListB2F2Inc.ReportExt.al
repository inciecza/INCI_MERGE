reportextension 70800 "Detailed VAT List-B2F2_Inc" extends "Detailed VAT List-B2F"
{

    dataset
    {
        add("Integer")
        {
            column(Quantity_Inc; QuantityInc)
            {
            }
        }
        modify("Integer")
        {
            trigger OnAfterAfterGetRecord()
            begin
                // Type, Document_Type ve Document_Code temel raporun protected değişkenleridir.
                QuantityInc := GetLineQuantityText();
            end;
        }
    }

    rendering
    {
        layout(DetailedVATListInc)
        {
            Type = RDLC;
            LayoutFile = 'src/layout/DetailedVATList_Inc.rdlc';
            Caption = 'Detailed VAT List (Inci)';
            Summary = 'Miktarı fatura satırlarından ölçü birimi bazında toplar.';
        }
    }

    var
        QuantityInc: Text;

    local procedure GetLineQuantityText(): Text
    var
        QtyByUoM: Dictionary of [Text, Decimal];
    begin
        if Document_Code = '' then
            exit('');

        case true of
            (Type = Type::Purchase) and (Document_Type = Document_Type::Invoice):
                SumPurchInvLines(QtyByUoM);
            (Type = Type::Purchase) and (Document_Type = Document_Type::"Credit Memo"):
                SumPurchCrMemoLines(QtyByUoM);
            (Type = Type::Sale) and (Document_Type = Document_Type::Invoice):
                SumSalesInvLines(QtyByUoM);
            (Type = Type::Sale) and (Document_Type = Document_Type::"Credit Memo"):
                SumSalesCrMemoLines(QtyByUoM);
        end;

        exit(FormatQuantities(QtyByUoM));
    end;

    local procedure SumPurchInvLines(var QtyByUoM: Dictionary of [Text, Decimal])
    var
        PurchInvLine: Record "Purch. Inv. Line";
    begin
        PurchInvLine.SetLoadFields(Quantity, "Unit of Measure");
        PurchInvLine.SetRange("Document No.", Document_Code);
        PurchInvLine.SetFilter(Type, '<>%1', PurchInvLine.Type::" ");
        PurchInvLine.SetFilter(Quantity, '<>0');
        if PurchInvLine.FindSet() then
            repeat
                AddQuantity(QtyByUoM, PurchInvLine."Unit of Measure", PurchInvLine.Quantity);
            until PurchInvLine.Next() = 0;
    end;

    local procedure SumPurchCrMemoLines(var QtyByUoM: Dictionary of [Text, Decimal])
    var
        PurchCrMemoLine: Record "Purch. Cr. Memo Line";
    begin
        PurchCrMemoLine.SetLoadFields(Quantity, "Unit of Measure");
        PurchCrMemoLine.SetRange("Document No.", Document_Code);
        PurchCrMemoLine.SetFilter(Type, '<>%1', PurchCrMemoLine.Type::" ");
        PurchCrMemoLine.SetFilter(Quantity, '<>0');
        if PurchCrMemoLine.FindSet() then
            repeat
                AddQuantity(QtyByUoM, PurchCrMemoLine."Unit of Measure", PurchCrMemoLine.Quantity);
            until PurchCrMemoLine.Next() = 0;
    end;

    local procedure SumSalesInvLines(var QtyByUoM: Dictionary of [Text, Decimal])
    var
        SalesInvoiceLine: Record "Sales Invoice Line";
    begin
        SalesInvoiceLine.SetLoadFields(Quantity, "Unit of Measure");
        SalesInvoiceLine.SetRange("Document No.", Document_Code);
        SalesInvoiceLine.SetFilter(Type, '<>%1', SalesInvoiceLine.Type::" ");
        SalesInvoiceLine.SetFilter(Quantity, '<>0');
        if SalesInvoiceLine.FindSet() then
            repeat
                AddQuantity(QtyByUoM, SalesInvoiceLine."Unit of Measure", SalesInvoiceLine.Quantity);
            until SalesInvoiceLine.Next() = 0;
    end;

    local procedure SumSalesCrMemoLines(var QtyByUoM: Dictionary of [Text, Decimal])
    var
        SalesCrMemoLine: Record "Sales Cr.Memo Line";
    begin
        SalesCrMemoLine.SetLoadFields(Quantity, "Unit of Measure");
        SalesCrMemoLine.SetRange("Document No.", Document_Code);
        SalesCrMemoLine.SetFilter(Type, '<>%1', SalesCrMemoLine.Type::" ");
        SalesCrMemoLine.SetFilter(Quantity, '<>0');
        if SalesCrMemoLine.FindSet() then
            repeat
                AddQuantity(QtyByUoM, SalesCrMemoLine."Unit of Measure", SalesCrMemoLine.Quantity);
            until SalesCrMemoLine.Next() = 0;
    end;

    local procedure AddQuantity(var QtyByUoM: Dictionary of [Text, Decimal]; UoM: Text; Qty: Decimal)
    begin
        if QtyByUoM.ContainsKey(UoM) then
            QtyByUoM.Set(UoM, QtyByUoM.Get(UoM) + Qty)
        else
            QtyByUoM.Add(UoM, Qty);
    end;

    local procedure FormatQuantities(QtyByUoM: Dictionary of [Text, Decimal]) Result: Text
    var
        UoM: Text;
    begin
        foreach UoM in QtyByUoM.Keys() do begin
            if Result <> '' then
                Result += ', ';
            Result += DelChr(Format(QtyByUoM.Get(UoM)) + ' ' + UoM, '>', ' ');
        end;
    end;
}
