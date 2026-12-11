pageextension 70825 "Item Ledger Entries2_Inc" extends "Item Ledger Entries"
{
    actions
    {
        addfirst("Ent&ry")
        {
            action(QRCode_Inc)
            {
                ApplicationArea = All;
                Caption = 'Download QR Code List';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = CreateSerialNo;
                trigger OnAction()
                var
                    InciGeneral2Inc: Codeunit "InciGeneral2_Inc";
                begin
                    Clear(InciGeneral2Inc);
                    InciGeneral2Inc.CreateSerialNoTxt(Rec."Entry No.", Rec."Entry Type");
                end;
            }
            action(ItemIdentificationLabel_Inc)
            {
                ApplicationArea = All;
                Caption = 'Print Item Identification Label';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Print;
                trigger OnAction()
                var
                    IncItemIdentLabel: Report "Inc Item Identification Label";
                begin
                    IncItemIdentLabel.SetEntryNo(Rec."Entry No.");
                    IncItemIdentLabel.RunModal();
                end;
            }
            action(PackagingLabel_Inc)
            {
                ApplicationArea = All;
                Caption = 'Print Packaging Label';
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;
                Image = Print;
                ToolTip = 'Prints the packaging label for the selected item ledger entries.';

                trigger OnAction()
                var
                    SelectedItemLedgerEntry: Record "Item Ledger Entry";
                    TempTrackingSpecification: Record "Tracking Specification" temporary;
                    IncPackagingLabel: Report "Inc Packaging Label_Inc";
                begin
                    // Seçili madde defteri kayıtlarından geçici izleme satırları oluşturulur
                    CurrPage.SetSelectionFilter(SelectedItemLedgerEntry);
                    if SelectedItemLedgerEntry.FindSet() then
                        repeat
                            TempTrackingSpecification.Init();
                            TempTrackingSpecification."Entry No." := SelectedItemLedgerEntry."Entry No.";
                            TempTrackingSpecification."Item No." := SelectedItemLedgerEntry."Item No.";
                            TempTrackingSpecification."Variant Code" := SelectedItemLedgerEntry."Variant Code";
                            TempTrackingSpecification."Location Code" := SelectedItemLedgerEntry."Location Code";
                            TempTrackingSpecification."Lot No." := SelectedItemLedgerEntry."Lot No.";
                            TempTrackingSpecification."Serial No." := SelectedItemLedgerEntry."Serial No.";
                            TempTrackingSpecification."Expiration Date" := SelectedItemLedgerEntry."Expiration Date";
                            TempTrackingSpecification."Quantity (Base)" := SelectedItemLedgerEntry.Quantity;
                            TempTrackingSpecification.Insert();
                        until SelectedItemLedgerEntry.Next() = 0;

                    IncPackagingLabel.SetTrackingSpecification(TempTrackingSpecification);
                    IncPackagingLabel.RunModal();
                end;
            }
        }
    }
}
