pageextension 70838 "Item Templ. Card_Inc" extends "Item Templ. Card"
{
    layout
    {
        addafter("Item Category Code")
        {
            field("Item Payment Terms Type_Inc"; Rec."Item Payment Terms Type_Inc")
            {
                ApplicationArea = All;
            }
        }
    }
}
