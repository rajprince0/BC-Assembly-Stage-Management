pageextension 60563 BCRAssemblyOrderSubformExt extends "Assembly Order Subform"
{
    layout
    {
        addafter(Description)
        {
            field("BCR Supply Method"; Rec."BCR Supply Method")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Supply Method field.';
            }
            field("BCR Component Type"; Rec."BCR Component Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Component Type field.';
            }
        }
        addafter(Quantity)
        {
            field("BCR Bulk Assembly Order No."; Rec."BCR Bulk Assembly Order No.")
            {
                Editable = false;
                Caption = 'Bulk Assembly Order No.';
                ToolTip = 'Specifies the latest posted bulk assembly order assigned to the assembly line.';
                ApplicationArea = All;
            }
            field("BCR Transfer Order No."; Rec."BCR Transfer Order No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Transfer Order No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    TransferHeader: Record "Transfer Header";
                begin
                    if Rec."BCR Transfer Order No." = '' then
                        exit;
                    TransferHeader.Get(Rec."BCR Transfer Order No.");
                    Page.Run(Page::"Transfer Order", TransferHeader);
                end;
            }
            field("BCR Purch. Order No."; Rec."BCR Purch. Order No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Purchase Order No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    PurchHeader: Record "Purchase Header";
                begin
                    if Rec."BCR Purch. Order No." = '' then
                        exit;
                    PurchHeader.Get(PurchHeader."Document Type"::Order, Rec."BCR Purch. Order No.");
                    Page.Run(Page::"Purchase Order", PurchHeader);
                end;
            }
            field("BCR PTS No."; Rec."BCR PTS No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Posted Transfer Shipment No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    TransferShipHeader: Record "Transfer Shipment Header";
                begin
                    if Rec."BCR PTS No." = '' then
                        exit;
                    TransferShipHeader.Get(Rec."BCR PTS No.");
                    Page.Run(Page::"Posted Transfer Shipment", TransferShipHeader);
                end;
            }
            field("BCR PTR No."; Rec."BCR PTR No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Posted Transfer Receipt No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    TransferRcptHeader: Record "Transfer Receipt Header";
                begin
                    if Rec."BCR PTR No." = '' then
                        exit;
                    TransferRcptHeader.Get(Rec."BCR PTR No.");
                    Page.Run(Page::"Posted Transfer Receipt", TransferRcptHeader);
                end;
            }
            field("BCR Purch. Receipt No."; Rec."BCR Purch. Receipt No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Posted Purchase Receipt No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    PurchRcptHeader: Record "Purch. Rcpt. Header";
                begin
                    if Rec."BCR Purch. Receipt No." = '' then
                        exit;
                    PurchRcptHeader.Get(Rec."BCR Purch. Receipt No.");
                    Page.Run(Page::"Posted Purchase Receipt", PurchRcptHeader);
                end;
            }
        }
    }
    actions
    {
        addafter("&Line")
        {
            group("Stage Process")
            {
                Caption = 'Stage Process';
                Image = Line;
                action(AssignBulkSupply)
                {
                    Caption = 'Assign Bulk Supply';
                    Image = Allocate;
                    ApplicationArea = All;
                    ToolTip = 'Assigns a posted bulk assembly order to the selected assembly component line.';
                    trigger OnAction()
                    var
                        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    begin
                        CurrPage.SaveRecord();
                        StageMgt.AssignBulkSupplyLookup(Rec."Document Type", Rec."Document No.", Rec."Line No.");
                        Rec.Get(Rec."Document Type", Rec."Document No.", Rec."Line No.");
                        CurrPage.Update(false);
                    end;
                }
                action(ViewBulkAllocations)
                {
                    ApplicationArea = All;
                    Caption = 'View Bulk Allocations';
                    Image = Entries;
                    trigger OnAction()
                    var
                        BulkSupply: Record "BCR Assembly Bulk Supply";
                    begin
                        BulkSupply.SetRange("Parent Document Type", Rec."Document Type");
                        BulkSupply.SetRange("Parent Assembly Order No.", Rec."Document No.");
                        BulkSupply.SetRange("Parent Assembly Line No.", Rec."Line No.");
                        Page.Run(Page::"BCR Assembly Bulk Supply", BulkSupply);
                    end;
                }
                action(UseExistingStock)
                {
                    Caption = 'Use Existing Stock';
                    ApplicationArea = All;
                    Image = Inventory;
                    ToolTip = 'Marks the selected component line as supplied from existing inventory.';
                    trigger OnAction()
                    var
                        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    begin
                        CurrPage.SaveRecord();
                        StageMgt.SetSupplyMethodToExistingStock(Rec."Document Type", Rec."Document No.", Rec."Line No.");
                        Rec.Get(Rec."Document Type", Rec."Document No.", Rec."Line No.");
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }
    trigger OnDeleteRecord(): Boolean
    begin
        CheckDeletionAllowed(Rec);
        exit(true);
    end;
    local procedure CheckDeletionAllowed(AsmLine: Record "Assembly Line")
    var
        PurchaseOrderDeleteErr: Label
        'Assembly line %1 cannot be deleted because a purchase order exists. Purchase Order No.: %2.',
        Comment = '%1 = Assembly Line No., %2 = Purchase Order No.';
        TransferOrderDeleteErr: Label
        'Assembly line %1 cannot be deleted because a transfer order exists. Transfer Order No.: %2.',
        Comment = '%1 = Assembly Line No., %2 = Transfer Order No.';
        TransferShipmentDeleteErr: Label
        'Assembly line %1 cannot be deleted because posted supply documents exist. Transfer Shipment No.: %2.',
        Comment = '%1 = Assembly Line No., %2 = Transfer Shipment No.';
        TransferReceiptDeleteErr: Label
        'Assembly line %1 cannot be deleted because posted supply documents exist. Transfer Receipt No.: %2.',
        Comment = '%1 = Assembly Line No., %2 = Transfer Receipt No.';
        PurchaseReceiptDeleteErr: Label
        'Assembly line %1 cannot be deleted because posted supply documents exist. Purchase Receipt No.: %2.',
        Comment = '%1 = Assembly Line No., %2 = Purchase Receipt No.';
    begin
        if AsmLine."BCR PTS No." <> '' then
            Error(TransferShipmentDeleteErr, AsmLine."Line No.", AsmLine."BCR PTS No.");
        if AsmLine."BCR PTR No." <> '' then
            Error(TransferReceiptDeleteErr, AsmLine."Line No.", AsmLine."BCR PTR No.");
        if AsmLine."BCR Purch. Receipt No." <> '' then
            Error(PurchaseReceiptDeleteErr, AsmLine."Line No.", AsmLine."BCR Purch. Receipt No.");
        if PurchaseSupplyLineExists(AsmLine) then
            Error(PurchaseOrderDeleteErr, AsmLine."Line No.", AsmLine."BCR Purch. Order No.");
        if TransferSupplyLineExists(AsmLine) then
            Error(TransferOrderDeleteErr, AsmLine."Line No.", AsmLine."BCR Transfer Order No.");
    end;
    local procedure PurchaseSupplyLineExists(AsmLine: Record "Assembly Line"): Boolean
    var
        PurchaseLine: Record "Purchase Line";
    begin
        if AsmLine."BCR Purch. Order No." = '' then
            exit(false);
        PurchaseLine.SetRange("Document Type", PurchaseLine."Document Type"::Order);
        PurchaseLine.SetRange("Document No.", AsmLine."BCR Purch. Order No.");
        if AsmLine."BCR Purch. Order Line No." <> 0 then
            PurchaseLine.SetRange("Line No.", AsmLine."BCR Purch. Order Line No.");
        exit(not PurchaseLine.IsEmpty());
    end;
    local procedure TransferSupplyLineExists(AsmLine: Record "Assembly Line"): Boolean
    var
        TransferLine: Record "Transfer Line";
    begin
        if AsmLine."BCR Transfer Order No." = '' then
            exit(false);
        TransferLine.SetRange("Document No.", AsmLine."BCR Transfer Order No.");
        if AsmLine."BCR Transfer Order Line No." <> 0 then
            TransferLine.SetRange("Line No.", AsmLine."BCR Transfer Order Line No.");
        exit(not TransferLine.IsEmpty());
    end;
}
