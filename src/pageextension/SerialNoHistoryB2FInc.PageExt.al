pageextension 70837 "Serial No. History-B2F_Inc" extends "Serial No. History-B2F"
{
    layout
    {
        addafter("Source No.")
        {
            field(SourceName_Inc; SourceNameTxt)
            {
                ApplicationArea = All;
                Caption = 'Source Name';
                ToolTip = 'Specifies the name of the customer or vendor of the movement.';
                Editable = false;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SourceNameTxt := GetSourceName_Inc();
    end;

    local procedure GetSourceName_Inc(): Text[100]
    var
        LCustomer: Record Customer;
        LVendor: Record Vendor;
    begin
        case Rec."Source Type" of
            Rec."Source Type"::Customer:
                begin
                    LCustomer.SetLoadFields(Name);
                    if LCustomer.Get(Rec."Source No.") then
                        exit(LCustomer.Name);
                end;
            Rec."Source Type"::Vendor:
                begin
                    LVendor.SetLoadFields(Name);
                    if LVendor.Get(Rec."Source No.") then
                        exit(LVendor.Name);
                end;
        end;
        exit('');
    end;

    var
        SourceNameTxt: Text[100];
}
