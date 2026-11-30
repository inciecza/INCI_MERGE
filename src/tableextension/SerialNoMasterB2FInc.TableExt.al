tableextension 70810 "Serial No. Master-B2F_Inc" extends "Serial No. Master-B2F"
{
    fields
    {
        field(70800; "Customer Name_Inc"; Text[100])
        {
            Caption = 'Customer Name';
            FieldClass = FlowField;
            CalcFormula = Lookup(Customer."Name" where("No." = field("Customer No.")));
        }
    }
}
