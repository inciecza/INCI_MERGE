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
        }
    }
}
