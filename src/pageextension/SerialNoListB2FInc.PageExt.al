pageextension 70834 "Serial No. List-B2F_Inc" extends "Serial No. List-B2F"
{
    layout
    {
        addafter("Customer No.")
        {
            field("Customer Name_Inc"; Rec."Customer Name_Inc")
            {
                ApplicationArea = All;
            }
            field(QRCode_Inc; QRCodeTxt)
            {
                ApplicationArea = All;
                Caption = 'QRCode';
                ToolTip = 'GS1 text: 01<GTIN>21<Serial No.>;17<YYMMDD>10<Lot No.>';
                Editable = false;
            }
        }
    }

    trigger OnAfterGetRecord()
    var
        LItem: Record Item;
        LInciGeneral2: Codeunit InciGeneral2_Inc;
    begin
        LItem.SetLoadFields(GTIN);
        if not LItem.Get(Rec."Item No.") then
            Clear(LItem);
        QRCodeTxt := LInciGeneral2.GetSerialNoQRCodeTxt(Rec, LItem.GTIN);
    end;

    var
        QRCodeTxt: Text;
}
