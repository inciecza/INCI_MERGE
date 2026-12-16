pageextension 70836 "Guaranty Card B2F_Inc" extends "Guaranty Card-B2F"
{
    layout
    {
        addafter("Letter of Guaranty")
        {
            group(BankLimitInfo_Inc)
            {
                Caption = 'Bank Limit Information';
                Visible = Rec.Type = Rec.Type::Sent;

                field(CashLimit_Inc; CashLimit)
                {
                    ApplicationArea = All;
                    Caption = 'Cash Limit';
                    ToolTip = 'Specifies the total cash limit of the selected bank.';
                    Editable = false;
                }
                field(NonCashLimit_Inc; NonCashLimit)
                {
                    ApplicationArea = All;
                    Caption = 'Non-Cash Limit';
                    ToolTip = 'Specifies the total non-cash limit of the selected bank.';
                    Editable = false;
                }
                field(TotalLimit_Inc; TotalLimit)
                {
                    ApplicationArea = All;
                    Caption = 'Total Limit';
                    ToolTip = 'Specifies the sum of the cash and non-cash limits of the selected bank.';
                    Editable = false;
                }
                field(UsedCash_Inc; UsedCash)
                {
                    ApplicationArea = All;
                    Caption = 'Used Cash Credit';
                    ToolTip = 'Specifies the used amount of the active sent guaranties classified as cash for the selected bank.';
                    Editable = false;
                }
                field(UsedNonCash_Inc; UsedNonCash)
                {
                    ApplicationArea = All;
                    Caption = 'Used Non-Cash Credit';
                    ToolTip = 'Specifies the used amount of the active sent guaranties classified as non-cash for the selected bank.';
                    Editable = false;
                }
                field(CashRemaining_Inc; CashRemaining)
                {
                    ApplicationArea = All;
                    Caption = 'Cash Remaining Limit';
                    ToolTip = 'Specifies the remaining cash limit of the selected bank.';
                    Editable = false;
                }
                field(NonCashRemaining_Inc; NonCashRemaining)
                {
                    ApplicationArea = All;
                    Caption = 'Non-Cash Remaining Limit';
                    ToolTip = 'Specifies the remaining non-cash limit of the selected bank.';
                    Editable = false;
                }
                field(TotalRemaining_Inc; TotalRemaining)
                {
                    ApplicationArea = All;
                    Caption = 'Total Remaining Limit';
                    ToolTip = 'Specifies the total remaining limit of the selected bank.';
                    Editable = false;
                }
            }
        }
        modify("Bank Code")
        {
            trigger OnAfterValidate()
            begin
                CalcBankLimits();
                CurrPage.Update(true);
            end;
        }
    }

    actions
    {
        modify(Release)
        {
            trigger OnBeforeAction()
            var
                GuarantyLimitMgt: Codeunit "Guaranty Limit Mgt_Inc";
            begin
                GuarantyLimitMgt.CheckLimitOnRelease(Rec);
            end;
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        CalcBankLimits();
    end;

    local procedure CalcBankLimits()
    var
        GuarantyLimitMgt: Codeunit "Guaranty Limit Mgt_Inc";
    begin
        GuarantyLimitMgt.CalcBankLimits(Rec."Bank Code", CashLimit, NonCashLimit, UsedCash, UsedNonCash);
        TotalLimit := CashLimit + NonCashLimit;
        CashRemaining := CashLimit + UsedCash;
        NonCashRemaining := NonCashLimit + UsedNonCash;
        TotalRemaining := CashRemaining + NonCashRemaining;
    end;

    var
        CashLimit: Decimal;
        NonCashLimit: Decimal;
        UsedCash: Decimal;
        UsedNonCash: Decimal;
        TotalLimit: Decimal;
        CashRemaining: Decimal;
        NonCashRemaining: Decimal;
        TotalRemaining: Decimal;
}
