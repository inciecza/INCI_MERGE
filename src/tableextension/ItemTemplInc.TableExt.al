tableextension 70812 "Item Templ._Inc" extends "Item Templ."
{
    fields
    {
        field(70535; "Item Payment Terms Type_Inc"; code[20])
        {
            Caption = 'Item Payment Terms Type';
            DataClassification = ToBeClassified;
            TableRelation = "Item Payment Terms_Inc";
        }
    }
}
