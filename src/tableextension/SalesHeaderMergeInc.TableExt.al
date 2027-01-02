tableextension 70813 "Sales Header Merge_Inc" extends "Sales Header"
{
    fields
    {
        field(70800; "Customer GLN_Inc"; Code[13])
        {
            Caption = 'GLN';
            FieldClass = FlowField;
            CalcFormula = lookup(Customer.GLN where("No." = field("Sell-to Customer No.")));
            Editable = false;
        }
        field(70801; "Customer Ship-to GLN_Inc"; Code[13])
        {
            Caption = 'Ship-to GLN';
            FieldClass = FlowField;
            CalcFormula = lookup(Customer."Ship-to GLN-B2F" where("No." = field("Sell-to Customer No.")));
            Editable = false;
        }
    }

    /// <summary>
    /// Returns the customer's credit limit minus the open invoices and the not yet invoiced amount
    /// of the other released sales orders (LCY, including VAT). The current document is not deducted.
    /// Returns false if the customer has no credit limit.
    /// </summary>
    procedure GetAvailableRisk_Inc(var pAvailableRisk: Decimal): Boolean
    var
        LCustomer: Record Customer;
        LCustLedgerEntry: Record "Cust. Ledger Entry";
        LSalesHeader: Record "Sales Header";
        LSalesLine: Record "Sales Line";
    begin
        pAvailableRisk := 0;
        if not LCustomer.Get(Rec."Sell-to Customer No.") then
            exit(false);
        // 0 means no credit limit defined
        if LCustomer."Credit Limit (LCY)" = 0 then
            exit(false);

        pAvailableRisk := LCustomer."Credit Limit (LCY)";

        LCustLedgerEntry.SetRange("Customer No.", LCustomer."No.");
        LCustLedgerEntry.SetRange("Document Type", LCustLedgerEntry."Document Type"::Invoice);
        LCustLedgerEntry.SetRange(Open, true);
        LCustLedgerEntry.SetAutoCalcFields("Remaining Amt. (LCY)");
        if LCustLedgerEntry.FindSet() then
            repeat
                pAvailableRisk -= LCustLedgerEntry."Remaining Amt. (LCY)";
            until LCustLedgerEntry.Next() = 0;

        LSalesHeader.SetRange("Document Type", LSalesHeader."Document Type"::Order);
        LSalesHeader.SetRange("Sell-to Customer No.", LCustomer."No.");
        LSalesHeader.SetRange(Status, LSalesHeader.Status::Released);
        if Rec."Document Type" = Rec."Document Type"::Order then
            LSalesHeader.SetFilter("No.", '<>%1', Rec."No.");
        if LSalesHeader.FindSet() then
            repeat
                LSalesLine.SetRange("Document Type", LSalesHeader."Document Type");
                LSalesLine.SetRange("Document No.", LSalesHeader."No.");
                // Invoiced quantities are already in the ledger entries, so only the rest is counted
                LSalesLine.CalcSums("Outstanding Amount (LCY)", "Shipped Not Invoiced (LCY)");
                pAvailableRisk -= LSalesLine."Outstanding Amount (LCY)" + LSalesLine."Shipped Not Invoiced (LCY)";
            until LSalesHeader.Next() = 0;

        exit(true);
    end;
}
