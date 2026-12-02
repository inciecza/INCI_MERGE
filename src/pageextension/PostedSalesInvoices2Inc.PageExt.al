pageextension 70835 "Posted Sales Invoices2_Inc" extends "Posted Sales Invoices"
{
    layout
    {
        addafter("No.")
        {
            field("Order/Document Type-B2F_Inc"; Rec."Order/Document Type-B2F")
            {
                ApplicationArea = All;
            }
        }
    }
}
