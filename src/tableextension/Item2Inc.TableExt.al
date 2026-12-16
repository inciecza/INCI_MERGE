tableextension 70811 "Item2_Inc" extends Item
{
    fields
    {
        field(70800; "Manufacturer Name2_Inc"; Text[100])
        {
            Caption = 'Manufacturer Name2';
            fieldClass = FlowField;
            CalcFormula = lookup("Manufacturer Place-INC".Description where("code" = field("Manufacturer Place-INC")));
        }
    }
}
