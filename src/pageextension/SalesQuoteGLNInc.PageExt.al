pageextension 70839 "Sales Quote GLN_Inc" extends "Sales Quote"
{
    layout
    {
        addafter("Sell-to Customer Name")
        {
            field("Customer GLN_Inc"; Rec."Customer GLN_Inc")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the GLN from the customer card.';
            }
            field("Customer Ship-to GLN_Inc"; Rec."Customer Ship-to GLN_Inc")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the ship-to GLN from the customer card.';
            }
            field(AvailableRisk_Inc; AvailableRisk)
            {
                ApplicationArea = All;
                Caption = 'Available Risk';
                ToolTip = 'Specifies the credit limit minus open invoices and the not yet invoiced amount of other released sales orders. This document is not deducted.';
                Editable = false;
                Visible = HasCreditLimit;
                StyleExpr = RiskStyle;
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        HasCreditLimit := Rec.GetAvailableRisk_Inc(AvailableRisk);
        if AvailableRisk < 0 then
            RiskStyle := 'Unfavorable'
        else
            RiskStyle := 'Standard';
    end;

    var
        AvailableRisk: Decimal;
        HasCreditLimit: Boolean;
        RiskStyle: Text;
}
