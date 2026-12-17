codeunit 60521 "BCR Assembly Stage Mgt."
{
    procedure UpdateHeaderStage(var AssemblyHeader: Record "Assembly Header")
    var
        NewStage: Enum "BCR Assembly Stage";
    begin
        NewStage := GetHeaderStage(AssemblyHeader);
        if AssemblyHeader."BCR Assembly Stage" <> NewStage then begin
            AssemblyHeader."BCR Assembly Stage" := NewStage;
            AssemblyHeader.Modify(false);
        end;
    end;
    procedure UpdateHeaderStageFromAssemblyLine(AssemblyLine: Record "Assembly Line")
    var
        AssemblyHeader: Record "Assembly Header";
    begin
        if AssemblyHeader.Get(AssemblyLine."Document Type", AssemblyLine."Document No.") then
            UpdateHeaderStage(AssemblyHeader);
    end;
    local procedure GetHeaderStage(AssemblyHeader: Record "Assembly Header"): Enum "BCR Assembly Stage"
    begin
        if IsReadyForManufacturing(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Ready for Manufacturing");
        if IsPartiallyReady(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Partially Ready");
        if HasIncompleteBulkSupply(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Waiting for Bulk");
        if HasAnyTransferReceipt(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Transfer Received");
        if HasAnyPurchaseReceipt(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"PO Received");
        if HasAnyTransferShipment(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Transfer Shipped");
        if AreAllRelevantTransferLinesFullyPicked(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::Picked);
        if IsPartiallyPicked(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Partially Picked");
        if HasAnyWarehouseShipment(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Shipment Created");
        if HasTransferAndPurchaseSupply(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"Supply In Progress");
        if HasAnyTONo(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"TO Created");
        if HasAnyPONo(AssemblyHeader) then
            exit(AssemblyHeader."BCR Assembly Stage"::"PO Created");
        exit(AssemblyHeader."BCR Assembly Stage"::"Under Planning");
    end;
    local procedure HasAnyTransferReceipt(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        TransferReceiptLine: Record "Transfer Receipt Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Supply Method", AssemblyLine."BCR Supply Method"::Transfer);
        if AssemblyLine.FindSet() then
            repeat
                TransferReceiptLine.Reset();
                TransferReceiptLine.SetRange("BCR Assembly Order No.", AssemblyLine."Document No.");
                TransferReceiptLine.SetRange("BCR Assembly Line No.", AssemblyLine."Line No.");
                TransferReceiptLine.SetFilter(Quantity, '<>%1', 0);
                if not TransferReceiptLine.IsEmpty() then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure HasAnyPurchaseReceipt(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        PurchRcptLine: Record "Purch. Rcpt. Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Supply Method", AssemblyLine."BCR Supply Method"::Purchase);
        if AssemblyLine.FindSet() then
            repeat
                PurchRcptLine.Reset();
                PurchRcptLine.SetRange("BCR Assembly Order No.", AssemblyLine."Document No.");
                PurchRcptLine.SetRange("BCR Assembly Line No.", AssemblyLine."Line No.");
                PurchRcptLine.SetFilter(Quantity, '<>%1', 0);
                if not PurchRcptLine.IsEmpty() then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure HasAnyTransferShipment(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        TransferShipmentLine: Record "Transfer Shipment Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Supply Method", AssemblyLine."BCR Supply Method"::Transfer);
        if AssemblyLine.FindSet() then
            repeat
                TransferShipmentLine.Reset();
                TransferShipmentLine.SetRange("BCR Assembly Order No.", AssemblyLine."Document No.");
                TransferShipmentLine.SetRange("BCR Assembly Line No.", AssemblyLine."Line No.");
                TransferShipmentLine.SetFilter(Quantity, '<>%1', 0);
                if not TransferShipmentLine.IsEmpty() then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure HasTransferAndPurchaseSupply(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        HasTransferSupplyDocument: Boolean;
        HasPurchaseSupplyDocument: Boolean;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        if AssemblyLine.FindSet() then
            repeat
                case AssemblyLine."BCR Supply Method" of
                    AssemblyLine."BCR Supply Method"::Transfer:
                        if AssemblyLine."BCR Transfer Order No." <> '' then
                            HasTransferSupplyDocument := true;
                    AssemblyLine."BCR Supply Method"::Purchase:
                        if AssemblyLine."BCR Purch. Order No." <> '' then
                            HasPurchaseSupplyDocument := true;
                end;
                if HasTransferSupplyDocument and HasPurchaseSupplyDocument then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure HasAnyWarehouseShipment(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        WhseShipmentLine: Record "Warehouse Shipment Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Supply Method", AssemblyLine."BCR Supply Method"::Transfer);
        AssemblyLine.SetFilter("BCR Transfer Order No.", '<>%1', '');
        AssemblyLine.SetFilter("BCR Transfer Order Line No.", '<>%1', 0);
        if AssemblyLine.FindSet() then
            repeat
                WhseShipmentLine.Reset();
                WhseShipmentLine.SetRange("Source Type", Database::"Transfer Line");
                WhseShipmentLine.SetRange("Source No.", AssemblyLine."BCR Transfer Order No.");
                WhseShipmentLine.SetRange("Source Line No.", AssemblyLine."BCR Transfer Order Line No.");
                if not WhseShipmentLine.IsEmpty() then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure HasAnyPONo(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetFilter("BCR Purch. Order No.", '<>%1', '');
        exit(not AssemblyLine.IsEmpty());
    end;
    local procedure HasAnyTONo(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetFilter("BCR Transfer Order No.", '<>%1', '');
        exit(not AssemblyLine.IsEmpty());
    end;
    local procedure HasIncompleteBulkSupply(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        BulkLabel: Label 'Bulk';
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Component Type", BulkLabel);
        if AssemblyLine.FindSet() then
            repeat
                if not IsBulkLineFullySupplied(AssemblyLine) then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure IsSupplyRelevantLine(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        if AssemblyLine.Type <> AssemblyLine.Type::Item then
            exit(false);
        if AssemblyLine."No." = '' then
            exit(false);
        if AssemblyLine."Quantity to Consume" <= 0 then
            exit(false);
        exit(true);
    end;
    local procedure IsPartiallyReady(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        ReadyQty: Decimal;
        HasReadyQty: Boolean;
        HasIncompleteLine: Boolean;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        if not AssemblyLine.FindSet() then
            exit(false);
        repeat
            if IsSupplyRelevantLine(AssemblyLine) then begin
                ReadyQty := GetLineReadyQty(AssemblyLine);
                if ReadyQty > 0 then
                    HasReadyQty := true;
                if not IsQtyFullyCovered(ReadyQty, AssemblyLine."Quantity to Consume") then
                    HasIncompleteLine := true;
            end;
            if HasReadyQty and HasIncompleteLine then
                exit(true);
        until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure IsAssemblyLineFullyReady(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        if AssemblyLine."Quantity to Consume" <= 0 then
            exit(true);
        case AssemblyLine."BCR Supply Method" of
            AssemblyLine."BCR Supply Method"::Transfer:
                exit(IsQtyFullyCovered(GetTransferReadyQty(AssemblyLine), AssemblyLine."Quantity to Consume"));
            AssemblyLine."BCR Supply Method"::Purchase:
                exit(IsPurchaseLineFullyReceived(AssemblyLine));
            AssemblyLine."BCR Supply Method"::"Existing Stock":
                exit(IsExistingStockAvailable(AssemblyLine));
            AssemblyLine."BCR Supply Method"::"Bulk Assembly":
                exit(IsBulkLineFullySupplied(AssemblyLine));
        end;
        exit(false);
    end;
    local procedure GetPurchaseReceivedQty(AssemblyLine: Record "Assembly Line"): Decimal
    var
        PurchRcptLine: Record "Purch. Rcpt. Line";
        ReceivedQty: Decimal;
    begin
        PurchRcptLine.Reset();
        PurchRcptLine.SetRange("BCR Assembly Order No.", AssemblyLine."Document No.");
        PurchRcptLine.SetRange("BCR Assembly Line No.", AssemblyLine."Line No.");
        PurchRcptLine.SetRange("No.", AssemblyLine."No.");
        if AssemblyLine."BCR Purch. Order No." <> '' then
            PurchRcptLine.SetRange("Order No.", AssemblyLine."BCR Purch. Order No.");
        if PurchRcptLine.FindSet() then
            repeat
                ReceivedQty += PurchRcptLine.Quantity;
            until PurchRcptLine.Next() = 0;
        exit(ReceivedQty);
    end;
    local procedure GetTransferReceivedQty(AssemblyLine: Record "Assembly Line"): Decimal
    var
        TransferReceiptLine: Record "Transfer Receipt Line";
        ReceivedQty: Decimal;
    begin
        TransferReceiptLine.Reset();
        TransferReceiptLine.SetRange("BCR Assembly Order No.", AssemblyLine."Document No.");
        TransferReceiptLine.SetRange("BCR Assembly Line No.", AssemblyLine."Line No.");
        TransferReceiptLine.SetRange("Item No.", AssemblyLine."No.");
        if AssemblyLine."BCR Transfer Order No." <> '' then
            TransferReceiptLine.SetRange("Transfer Order No.", AssemblyLine."BCR Transfer Order No.");
        if TransferReceiptLine.FindSet() then
            repeat
                ReceivedQty += TransferReceiptLine.Quantity;
            until TransferReceiptLine.Next() = 0;
        exit(ReceivedQty);
    end;
    local procedure IsReadyForManufacturing(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        HasRelevantLine: Boolean;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        if not AssemblyLine.FindSet() then
            exit(false);
        repeat
            if IsSupplyRelevantLine(AssemblyLine) then begin
                HasRelevantLine := true;
                if not IsAssemblyLineFullyReady(AssemblyLine) then
                    exit(false);
            end;
        until AssemblyLine.Next() = 0;
        exit(HasRelevantLine);
    end;
    local procedure IsPartiallyPicked(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        PickedQty: Decimal;
        RequiredQty: Decimal;
        HasPickedQty: Boolean;
        HasOutstandingQty: Boolean;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Supply Method", AssemblyLine."BCR Supply Method"::Transfer);
        AssemblyLine.SetFilter("BCR Transfer Order No.", '<>%1', '');
        if not AssemblyLine.FindSet() then
            exit(false);
        repeat
            if IsWarehousePickRelevant(AssemblyLine) then begin
                RequiredQty := AssemblyLine."Quantity to Consume";
                PickedQty := GetRegisteredPickedQty(AssemblyLine);
                if PickedQty > 0 then
                    HasPickedQty := true;
                if PickedQty < RequiredQty then
                    HasOutstandingQty := true;
                if HasPickedQty and HasOutstandingQty then
                    exit(true);
            end;
        until AssemblyLine.Next() = 0;
        exit(false);
    end;
    local procedure GetLineReadyQty(AssemblyLine: Record "Assembly Line"): Decimal
    var
        ReadyQty: Decimal;
    begin
        if AssemblyLine."Quantity to Consume" <= 0 then
            exit(0);
        case AssemblyLine."BCR Supply Method" of
            AssemblyLine."BCR Supply Method"::Purchase:
                ReadyQty := GetPurchaseReceivedQty(AssemblyLine);
            AssemblyLine."BCR Supply Method"::Transfer:
                ReadyQty := GetTransferReadyQty(AssemblyLine);
            AssemblyLine."BCR Supply Method"::"Existing Stock":
                ReadyQty := GetExistingStockReadyQty(AssemblyLine);
            AssemblyLine."BCR Supply Method"::"Bulk Assembly":
                ReadyQty := GetBulkSuppliedQty(AssemblyLine);
        end;
        if ReadyQty < 0 then
            ReadyQty := 0;
        if ReadyQty > AssemblyLine."Quantity to Consume" then
            ReadyQty := AssemblyLine."Quantity to Consume";
        exit(ReadyQty);
    end;
    local procedure GetExistingStockReadyQty(AssemblyLine: Record "Assembly Line"): Decimal
    var
        Item: Record Item;
        InventoryQty: Decimal;
    begin
        if AssemblyLine."No." = '' then
            exit(0);
        if AssemblyLine."Location Code" = '' then
            exit(0);
        if not Item.Get(AssemblyLine."No.") then
            exit(0);
        Item.SetRange("Location Filter", AssemblyLine."Location Code");
        if AssemblyLine."Variant Code" <> '' then
            Item.SetRange("Variant Filter", AssemblyLine."Variant Code");
        Item.CalcFields(Inventory);
        InventoryQty := Item.Inventory;
        if InventoryQty <= 0 then
            exit(0);
        if InventoryQty > AssemblyLine."Quantity to Consume" then
            exit(AssemblyLine."Quantity to Consume");
        exit(InventoryQty);
    end;
    local procedure IsWarehousePickRelevant(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit(AssemblyLine."BCR Supply Method" = AssemblyLine."BCR Supply Method"::Transfer);
    end;
    local procedure GetRegisteredPickedQty(AssemblyLine: Record "Assembly Line"): Decimal
    var
        RegWhseActivityLine: Record "Registered Whse. Activity Line";
        PickedQty: Decimal;
    begin
        if AssemblyLine."BCR Transfer Order No." = '' then
            exit(0);
        if AssemblyLine."BCR Transfer Order Line No." = 0 then
            exit(0);
        RegWhseActivityLine.Reset();
        RegWhseActivityLine.SetRange("Activity Type", RegWhseActivityLine."Activity Type"::Pick);
        RegWhseActivityLine.SetRange("Action Type", RegWhseActivityLine."Action Type"::Take);
        RegWhseActivityLine.SetRange("Source Type", Database::"Transfer Line");
        RegWhseActivityLine.SetRange("Source No.", AssemblyLine."BCR Transfer Order No.");
        RegWhseActivityLine.SetRange("Source Line No.", AssemblyLine."BCR Transfer Order Line No.");
        if RegWhseActivityLine.FindSet() then
            repeat
                PickedQty += RegWhseActivityLine.Quantity;
            until RegWhseActivityLine.Next() = 0;
        exit(PickedQty);
    end;
    local procedure AreAllRelevantTransferLinesFullyPicked(AssemblyHeader: Record "Assembly Header"): Boolean
    var
        AssemblyLine: Record "Assembly Line";
        RequiredQty: Decimal;
        HasRelevantTransferLine: Boolean;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange("BCR Supply Method", AssemblyLine."BCR Supply Method"::Transfer);
        AssemblyLine.SetFilter("BCR Transfer Order No.", '<>%1', '');
        if not AssemblyLine.FindSet() then
            exit(false);
        repeat
            if AssemblyLine."BCR Transfer Order Line No." <> 0 then begin
                HasRelevantTransferLine := true;
                RequiredQty := AssemblyLine."Quantity to Consume";
                if GetRegisteredPickedQty(AssemblyLine) < RequiredQty then
                    exit(false);
            end;
        until AssemblyLine.Next() = 0;
        exit(HasRelevantTransferLine);
    end;
    procedure CreateTOfromMultipleAO(var TransHeader: Record "Transfer Header"; var AssemblyLine: Record "Assembly Line")
    var
        AssemblyLine1: Record "Assembly Line";
        ErrorText: Label 'Please select assembly lines for transfer order creation.';
        AssemblyHeader: Record "Assembly Header";
    begin
        if AssemblyLine.FindSet(true) then begin
            repeat
                AssemblyLine.TestField("Document Type", AssemblyLine."Document Type"::Order);
                AssemblyLine.TestField(Type, AssemblyLine.Type::Item);
                AssemblyLine.TestField("BCR Transfer Order No.", '');
                AssemblyLine.TestField("BCR Purch. Order No.", '');
                AssemblyLine.TestField("BCR Component Type");
                if AssemblyLine."Quantity to Consume" <= 0 then
                    Error('Quantity to consume must be positive.');
                if AssemblyLine."BCR Supply Method" = AssemblyLine."BCR Supply Method"::"Existing Stock" then
                    Error('Clear existing stock supply before ordering components.');
                TransHeader.TestField("Transfer-to Code", AssemblyLine."Location Code");
                if IsBulkComponentLine(AssemblyLine) then
                    Error('Assembly line %1 for item %2 is a BULK component. A Transfer Order cannot be created for this line.', AssemblyLine."Line No.", AssemblyLine."No.");
                if IsPurchaseComponentLine(AssemblyLine) then
                    Error('Assembly line %1 for item %2 is a Purchase component. A Transfer Order cannot be created for this line.', AssemblyLine."Line No.", AssemblyLine."No.");
                if AssemblyLine."BCR PTR No." <> '' then
                    Error('Assembly order %1, line %2 already has Transfer Receipt %3 and cannot be assigned to another Transfer Order.', AssemblyLine."Document No.", AssemblyLine."Line No.", AssemblyLine."BCR PTR No.");
                if AssemblyLine."BCR PTS No." <> '' then
                    Error('Assembly order %1, line %2 already has Transfer Shipment %3 and cannot be assigned to another Transfer Order.', AssemblyLine."Document No.", AssemblyLine."Line No.", AssemblyLine."BCR PTS No.");
                if AssemblyLine."BCR Transfer Order No." <> '' then
                    Error('Assembly order %1, line %2 is already linked to Transfer Order %3.', AssemblyLine."Document No.", AssemblyLine."Line No.", AssemblyLine."BCR Transfer Order No.");
                AssemblyHeader.Get(AssemblyLine."Document Type", AssemblyLine."Document No.");
                AssemblyLine1 := AssemblyLine;
                AssemblyLine1."BCR Transfer Order No." := TransHeader."No.";
                AssemblyLine1.Validate("BCR Supply Method", AssemblyLine1."BCR Supply Method"::Transfer);
                AssemblyLine1."BCR Transfer Order Line No." := CreateTransferLine(TransHeader, AssemblyLine, AssemblyHeader);


                AssemblyLine1.Modify();
                UpdateHeaderStageFromAssemblyLine(AssemblyLine1);
            until AssemblyLine.Next() = 0;
        end else
            Error(ErrorText);
    end;
    local procedure CreateTransferLine(var TransHeader: Record "Transfer Header"; var AssemblyLine: Record "Assembly Line"; AssemblyHeader: Record "Assembly Header"): Integer
    var
        TransLine: Record "Transfer Line";
    begin
        TransLine.Init();
        TransLine.Validate("Document No.", TransHeader."No.");
        TransLine."Line No." := GetNextTransferLineNo(TransHeader);
        TransLine.Insert(true);
        TransLine.Validate("Item No.", AssemblyLine."No.");
        TransLine.Validate("Unit of Measure Code", AssemblyLine."Unit of Measure Code");
        if AssemblyLine."Variant Code" <> '' then
            TransLine.Validate("Variant Code", AssemblyLine."Variant Code");
        TransLine.Validate(Quantity, AssemblyLine."Quantity to Consume");
        TransLine."BCR PR No." := AssemblyHeader."BCR PR Code";
        TransLine."BCR Q. Needed" := AssemblyLine."Quantity to Consume";
        TransLine."BCR Assembly Order No." := AssemblyLine."Document No.";
        TransLine."BCR Assembly Line No." := AssemblyLine."Line No.";
        TransLine.Modify(true);
        exit(TransLine."Line No.");
    end;
    procedure CreatePOfromMultipleAO(var PurchaseHeader: Record "Purchase Header"; var AssemblyLine: Record "Assembly Line")
    var
        AssemblyHeader: Record "Assembly Header";
        ErrorText: Label 'Please select assembly lines for Purchase order creation.';
        AssemblyLine1: Record "Assembly Line";
    begin
        if AssemblyLine.FindSet(true) then begin
            repeat
                AssemblyLine.TestField("Document Type", AssemblyLine."Document Type"::Order);
                AssemblyLine.TestField(Type, AssemblyLine.Type::Item);
                AssemblyLine.TestField("BCR Transfer Order No.", '');
                AssemblyLine.TestField("BCR Purch. Order No.", '');
                AssemblyLine.TestField("BCR Component Type");
                if AssemblyLine."Quantity to Consume" <= 0 then
                    Error('Quantity to consume must be positive.');
                if AssemblyLine."BCR Supply Method" = AssemblyLine."BCR Supply Method"::"Existing Stock" then
                    Error('Clear existing stock supply before ordering components.');
                if IsBulkComponentLine(AssemblyLine) then
                    Error('Assembly line %1 for item %2 is a BULK component. A Purchase Order cannot be created for this line.', AssemblyLine."Line No.", AssemblyLine."No.");
                if not IsPurchaseComponentLine(AssemblyLine) then
                    Error('Assembly line %1 for item %2 is not a Purchase component. A Purchase Order cannot be created for this line.', AssemblyLine."Line No.", AssemblyLine."No.");
                if AssemblyLine."BCR Purch. Receipt No." <> '' then
                    Error('Assembly order %1, line %2 already has Purchase Receipt %3 and cannot be assigned to another Purchase Order.', AssemblyLine."Document No.", AssemblyLine."Line No.", AssemblyLine."BCR Purch. Receipt No.");
                if AssemblyLine."BCR Purch. Order No." <> '' then
                    Error('Assembly order %1, line %2 is already linked to Purchase Order %3.', AssemblyLine."Document No.", AssemblyLine."Line No.", AssemblyLine."BCR Purch. Order No.");
                AssemblyHeader.Get(AssemblyLine."Document Type", AssemblyLine."Document No.");
                AssemblyLine1 := AssemblyLine;

                AssemblyLine1."BCR Purch. Order No." := PurchaseHeader."No.";
                AssemblyLine1.Validate("BCR Supply Method", AssemblyLine1."BCR Supply Method"::Purchase);
                AssemblyLine1."BCR Purch. Order Line No." := CreatePurchLine(PurchaseHeader, AssemblyLine, AssemblyHeader);

                AssemblyLine1.Modify();
                UpdateHeaderStageFromAssemblyLine(AssemblyLine1);
            until AssemblyLine.Next() = 0;
        end else
            Error(ErrorText);
    end;
    local procedure CreatePurchLine(var PurchHeader: Record "Purchase Header"; var AssemblyLine: Record "Assembly Line"; AssemblyHeader: Record "Assembly Header"): Integer
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.Init();
        PurchLine.Validate("Document Type", PurchHeader."Document Type");
        PurchLine.Validate("Document No.", PurchHeader."No.");
        PurchLine."Line No." := GetNextPurchLineNo(PurchHeader);
        PurchLine.Insert(true);
        PurchLine.Validate(Type, PurchLine.Type::Item);
        PurchLine.Validate("No.", AssemblyLine."No.");
        PurchLine.Validate("Location Code", AssemblyLine."Location Code");
        PurchLine.Validate("Unit of Measure Code", AssemblyLine."Unit of Measure Code");
        if AssemblyLine."Variant Code" <> '' then
            PurchLine.Validate("Variant Code", AssemblyLine."Variant Code");
        PurchLine.Validate(Quantity, AssemblyLine."Quantity to Consume");
        PurchLine."BCR PR No." := AssemblyHeader."BCR PR Code";
        PurchLine."BCR Q. Needed" := AssemblyLine."Quantity to Consume";
        PurchLine.Validate("BCR Assembly Order No.", AssemblyLine."Document No.");
        PurchLine.Validate("BCR Assembly Line No.", AssemblyLine."Line No.");
        PurchLine.Modify(true);
        exit(PurchLine."Line No.");
    end;
    local procedure GetNextTransferLineNo(TransferHeader: Record "Transfer Header"): integer
    var
        TransLine: Record "Transfer Line";
    begin
        TransLine.SetRange("Document No.", TransferHeader."No.");
        if TransLine.FindLast() then
            exit(TransLine."Line No." + 10000)
        else
            exit(10000);
    end;
    local procedure GetNextPurchLineNo(PurchHeader: Record "Purchase Header"): integer
    var
        PurchLine: Record "Purchase Line";
    begin
        PurchLine.SetRange("Document Type", PurchHeader."Document Type");
        PurchLine.SetRange("Document No.", PurchHeader."No.");
        if PurchLine.FindLast() then
            exit(PurchLine."Line No." + 10000)
        else
            exit(10000);
    end;
    local procedure IsPurchaseComponentLine(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit(UpperCase(AssemblyLine."BCR Component Type") in ['LABOUR', 'ASSAY', 'RELEASE FOR SUPPLY']);
    end;
    local procedure IsBulkComponentLine(AssemblyLine: Record "Assembly Line"): Boolean
    var
        BulkLabel: Label 'BULK', Locked = true;
    begin
        exit(UpperCase(AssemblyLine."BCR Component Type".Trim()) = BulkLabel);
    end;
    local procedure IsBulkLineFullySupplied(AssemblyLine: Record "Assembly Line"): Boolean
    var
        BulkSuppliedQty: Decimal;
    begin
        if not IsBulkComponentLine(AssemblyLine) then
            exit(false);
        if AssemblyLine."BCR Supply Method" <> AssemblyLine."BCR Supply Method"::"Bulk Assembly" then
            exit(false);
        BulkSuppliedQty := GetBulkSuppliedQty(AssemblyLine);
        exit(IsQtyFullyCovered(BulkSuppliedQty, AssemblyLine."Quantity to Consume"));
    end;
    procedure CreateBulkSupplyAllocation(AssemblyLine: Record "Assembly Line"; PostedAssemblyOrderNo: Code[20]; AllocationQty: Decimal)
    var
        BulkSupply: Record "BCR Assembly Bulk Supply";
        PostedAssemblyHeader: Record "Posted Assembly Header";
        AvailableQty: Decimal;
        RemainingRequiredQty: Decimal;
    begin
        AssemblyLine.TestField("Document No.");
        AssemblyLine.TestField("Line No.");
        AssemblyLine.TestField("No.");
        AssemblyLine.TestField("Location Code");
        AssemblyLine.TestField("Unit of Measure Code");
        if not IsBulkComponentLine(AssemblyLine) then
            Error('Assembly line %1 for item %2 is not a bulk component.', AssemblyLine."Line No.", AssemblyLine."No.");
        if AssemblyLine."BCR Supply Method" <> AssemblyLine."BCR Supply Method"::"Bulk Assembly" then
            Error('The Supply Method for assembly line %1 must be Bulk Assembly.', AssemblyLine."Line No.");
        if PostedAssemblyOrderNo = '' then
            Error('Posted Bulk Assembly Order No. must be specified.');
        if AllocationQty <= 0 then
            Error('Allocation Quantity must be greater than zero.');
        if not PostedAssemblyHeader.Get(PostedAssemblyOrderNo) then
            Error('Posted Assembly Order %1 does not exist.', PostedAssemblyOrderNo);
        ValidatePostedBulkOrder(AssemblyLine, PostedAssemblyHeader);
        BulkSupply.Reset();
        BulkSupply.SetRange("Parent Document Type", AssemblyLine."Document Type");
        BulkSupply.SetRange("Parent Assembly Order No.", AssemblyLine."Document No.");
        BulkSupply.SetRange("Parent Assembly Line No.", AssemblyLine."Line No.");
        BulkSupply.SetRange("Posted Assembly Order No.", PostedAssemblyOrderNo);
        if not BulkSupply.IsEmpty() then
            Error('Posted Assembly Order %1 is already assigned to assembly order %2, line %3.', PostedAssemblyOrderNo, AssemblyLine."Document No.", AssemblyLine."Line No.");
        RemainingRequiredQty := AssemblyLine."Quantity to Consume" - GetBulkSuppliedQty(AssemblyLine);
        if RemainingRequiredQty <= 0 then
            Error('The bulk requirement for assembly order %1, line %2 is already fully supplied.', AssemblyLine."Document No.", AssemblyLine."Line No.");
        if AllocationQty > RemainingRequiredQty then
            Error('Only %1 %2 remains required for assembly order %3, line %4. You attempted to allocate %5 %2.', RemainingRequiredQty, AssemblyLine."Unit of Measure Code", AssemblyLine."Document No.", AssemblyLine."Line No.", AllocationQty);
        AvailableQty := GetAvailableBulkQty(PostedAssemblyHeader);
        if AllocationQty > AvailableQty then
            Error('Only %1 %2 remains available from posted assembly order %3. You attempted to allocate %4 %2.', AvailableQty, PostedAssemblyHeader."Unit of Measure Code", PostedAssemblyHeader."No.", AllocationQty);
        BulkSupply.Init();
        BulkSupply."Parent Document Type" := AssemblyLine."Document Type";
        BulkSupply."Parent Assembly Order No." := AssemblyLine."Document No.";
        BulkSupply."Parent Assembly Line No." := AssemblyLine."Line No.";
        BulkSupply."Posted Assembly Order No." := PostedAssemblyHeader."No.";
        BulkSupply."Posted Assembly Item No." := PostedAssemblyHeader."Item No.";
        BulkSupply."Location Code" := PostedAssemblyHeader."Location Code";
        BulkSupply."Unit of Measure Code" := PostedAssemblyHeader."Unit of Measure Code";
        BulkSupply."Posted Quantity" := PostedAssemblyHeader.Quantity;
        BulkSupply.Validate("Allocated Quantity", AllocationQty);
        BulkSupply.Insert(true);
    end;
    procedure AssignBulkSupplyLookup(DocumentType: Enum "Assembly Document Type"; AssemblyOrderNo: Code[20]; AssemblyLineNo: Integer)
    var
        AssemblyLine: Record "Assembly Line";
        PostedAssemblyHeader: Record "Posted Assembly Header";
        RemainingRequiredQty: Decimal;
        AvailableBulkQty: Decimal;
        AllocationQty: Decimal;
    begin
        if not AssemblyLine.Get(DocumentType, AssemblyOrderNo, AssemblyLineNo) then
            Error('Assembly order %1, line %2 no longer exists.', AssemblyOrderNo, AssemblyLineNo);
        AssemblyLine.TestField("No.");
        AssemblyLine.TestField("Location Code");
        AssemblyLine.TestField("Unit of Measure Code");
        if not IsBulkComponentLine(AssemblyLine) then
            Error('Assembly line %1 for item %2 is not a BULK component.', AssemblyLine."Line No.", AssemblyLine."No.");
        PostedAssemblyHeader.Reset();
        PostedAssemblyHeader.SetRange("Item No.", AssemblyLine."No.");
        PostedAssemblyHeader.SetRange("Location Code", AssemblyLine."Location Code");
        PostedAssemblyHeader.SetRange("Unit of Measure Code", AssemblyLine."Unit of Measure Code");
        if Page.RunModal(Page::"Posted Assembly Orders", PostedAssemblyHeader) <> Action::LookupOK then
            exit;
        if not AssemblyLine.Get(DocumentType, AssemblyOrderNo, AssemblyLineNo) then
            Error('Assembly order %1, line %2 no longer exists.', AssemblyOrderNo, AssemblyLineNo);
        RemainingRequiredQty := AssemblyLine."Quantity to Consume" - GetBulkSuppliedQty(AssemblyLine);
        if RemainingRequiredQty <= 0 then
            Error('The bulk requirement for assembly line %1 is already fully supplied.', AssemblyLine."Line No.");
        AvailableBulkQty := GetAvailableBulkQty(PostedAssemblyHeader);
        if AvailableBulkQty <= 0 then
            Error('Posted Assembly Order %1 has no available quantity remaining.', PostedAssemblyHeader."No.");
        AllocationQty := MinDecimal(RemainingRequiredQty, AvailableBulkQty);
        AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Bulk Assembly");
        AssemblyLine.Validate("BCR Bulk Assembly Order No.", PostedAssemblyHeader."No.");
        AssemblyLine.Modify(true);
        CreateBulkSupplyAllocation(AssemblyLine, PostedAssemblyHeader."No.", AllocationQty);
        UpdateBulkLineSummary(AssemblyLine);
        if AssemblyLine.Get(DocumentType, AssemblyOrderNo, AssemblyLineNo) then
            UpdateHeaderStageFromAssemblyLine(AssemblyLine);
    end;
    procedure RemoveBulkSupplyAllocation(ParentDocumentType: Enum "Assembly Document Type"; ParentAssemblyOrderNo: Code[20]; ParentAssemblyLineNo: Integer; PostedAssemblyOrderNo: Code[20])
    var
        BulkSupply: Record "BCR Assembly Bulk Supply";
        AssemblyLine: Record "Assembly Line";
    begin
        if not AssemblyLine.Get(ParentDocumentType, ParentAssemblyOrderNo, ParentAssemblyLineNo) then
            Error('Assembly order %1, line %2 no longer exists.', ParentAssemblyOrderNo, ParentAssemblyLineNo);
        if not BulkSupply.Get(ParentDocumentType, ParentAssemblyOrderNo, ParentAssemblyLineNo, PostedAssemblyOrderNo) then
            Error('Bulk allocation for posted assembly order %1 no longer exists.', PostedAssemblyOrderNo);
        BulkSupply.Delete(true);
        UpdateBulkLineSummary(AssemblyLine);
        AssemblyLine.Get(ParentDocumentType, ParentAssemblyOrderNo, ParentAssemblyLineNo);
        UpdateHeaderStageFromAssemblyLine(AssemblyLine);
    end;
    local procedure ValidatePostedBulkOrder(AssemblyLine: Record "Assembly Line"; PostedAssemblyHeader: Record "Posted Assembly Header")
    begin
        if PostedAssemblyHeader."Item No." <> AssemblyLine."No." then
            Error('Posted Assembly Order %1 produced item %2, but assembly line %3 requires item %4.', PostedAssemblyHeader."No.", PostedAssemblyHeader."Item No.", AssemblyLine."Line No.", AssemblyLine."No.");
        if PostedAssemblyHeader."Location Code" <> AssemblyLine."Location Code" then
            Error('Posted Assembly Order %1 was posted at location %2, but assembly line %3 requires location %4.', PostedAssemblyHeader."No.", PostedAssemblyHeader."Location Code", AssemblyLine."Line No.", AssemblyLine."Location Code");
        if PostedAssemblyHeader."Unit of Measure Code" <> AssemblyLine."Unit of Measure Code" then
            Error('Posted Assembly Order %1 uses unit of measure %2, but assembly line %3 requires %4.', PostedAssemblyHeader."No.", PostedAssemblyHeader."Unit of Measure Code", AssemblyLine."Line No.", AssemblyLine."Unit of Measure Code");
    end;
    procedure GetAvailableBulkQty(PostedAssemblyHeader: Record "Posted Assembly Header"): Decimal
    begin
        exit(PostedAssemblyHeader.Quantity - GetAllocatedQtyForPostedBulkOrder(PostedAssemblyHeader."No."));
    end;
    local procedure GetAllocatedQtyForPostedBulkOrder(PostedAssemblyOrderNo: Code[20]): Decimal
    var
        BulkSupply: Record "BCR Assembly Bulk Supply";
    begin
        BulkSupply.Reset();
        BulkSupply.SetRange("Posted Assembly Order No.", PostedAssemblyOrderNo);
        BulkSupply.CalcSums("Allocated Quantity");
        exit(BulkSupply."Allocated Quantity");
    end;
    procedure UpdateBulkLineSummary(var AssemblyLine: Record "Assembly Line")
    var
        BulkSupply: Record "BCR Assembly Bulk Supply";
        SuppliedQty: Decimal;
        LastPostedAssemblyOrderNo: Code[20];
    begin
        if not AssemblyLine.Get(AssemblyLine."Document Type", AssemblyLine."Document No.", AssemblyLine."Line No.") then
            Error('Assembly order %1, line %2 no longer exists.', AssemblyLine."Document No.", AssemblyLine."Line No.");
        BulkSupply.Reset();
        BulkSupply.SetRange("Parent Document Type", AssemblyLine."Document Type");
        BulkSupply.SetRange("Parent Assembly Order No.", AssemblyLine."Document No.");
        BulkSupply.SetRange("Parent Assembly Line No.", AssemblyLine."Line No.");
        if BulkSupply.FindSet() then
            repeat
                SuppliedQty += BulkSupply."Allocated Quantity";
                LastPostedAssemblyOrderNo := BulkSupply."Posted Assembly Order No.";
            until BulkSupply.Next() = 0;
        if SuppliedQty > AssemblyLine."Quantity to Consume" then
            AssemblyLine."BCR Bulk Supplied Quantity" := AssemblyLine."Quantity to Consume"
        else
            AssemblyLine."BCR Bulk Supplied Quantity" := SuppliedQty;
        AssemblyLine."BCR Bulk Supply Completed" := IsQtyFullyCovered(SuppliedQty, AssemblyLine."Quantity to Consume");
        if LastPostedAssemblyOrderNo <> '' then begin
            AssemblyLine.Validate("BCR Bulk Assembly Order No.", LastPostedAssemblyOrderNo);
            AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Bulk Assembly");
        end else begin
            AssemblyLine.Validate("BCR Bulk Assembly Order No.", '');
            if AssemblyLine."BCR Supply Method" = AssemblyLine."BCR Supply Method"::"Bulk Assembly" then
                Clear(AssemblyLine."BCR Supply Method");
        end;
        AssemblyLine.Modify(true);
    end;
    procedure GetBulkSuppliedQty(AssemblyLine: Record "Assembly Line"): Decimal
    var
        BulkSupply: Record "BCR Assembly Bulk Supply";
    begin
        BulkSupply.Reset();
        BulkSupply.SetRange("Parent Document Type", AssemblyLine."Document Type");
        BulkSupply.SetRange("Parent Assembly Order No.", AssemblyLine."Document No.");
        BulkSupply.SetRange("Parent Assembly Line No.", AssemblyLine."Line No.");
        BulkSupply.CalcSums("Allocated Quantity");
        exit(BulkSupply."Allocated Quantity");
    end;
    procedure ShowManufacturingReadiness(AssemblyHeader: Record "Assembly Header")
    var
        AssemblyLine: Record "Assembly Line";
        TempReadinessBuffer: Record "BCR Mfg Readiness Buffer" temporary;
        ReadinessPage: Page "BCR Manufacturing Readiness";
        ReadyQty: Decimal;
        RequiredQty: Decimal;
        EntryNo: Integer;
        IsReady: Boolean;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        if not AssemblyLine.FindSet() then begin
            Message('No assembly lines were found.');
            exit;
        end;
        repeat
            if IsReadinessDisplayLine(AssemblyLine) then begin
                RequiredQty := AssemblyLine."Quantity to Consume";
                ReadyQty := GetLineReadyQty(AssemblyLine);
                if ReadyQty > RequiredQty then
                    ReadyQty := RequiredQty;
                IsReady := IsQtyFullyCovered(ReadyQty, RequiredQty);
                EntryNo += 1;
                TempReadinessBuffer.Init();
                TempReadinessBuffer."Entry No." := EntryNo;
                TempReadinessBuffer."Line No." := AssemblyLine."Line No.";
                TempReadinessBuffer."Item No." := AssemblyLine."No.";
                TempReadinessBuffer.Description := AssemblyLine.Description;
                TempReadinessBuffer."BCR Supply Method" := Format(AssemblyLine."BCR Supply Method");
                TempReadinessBuffer."BCR Component Type" := AssemblyLine."BCR Component Type";
                TempReadinessBuffer."Location Code" := AssemblyLine."Location Code";
                TempReadinessBuffer."Required Qty." := RequiredQty;
                TempReadinessBuffer."Ready Qty." := ReadyQty;
                TempReadinessBuffer."Fully Ready" := IsReady;
                if IsReady then
                    TempReadinessBuffer.Status := 'READY'
                else
                    TempReadinessBuffer.Status := 'NOT READY';
                TempReadinessBuffer.Insert();
            end;
        until AssemblyLine.Next() = 0;
        ReadinessPage.SetReadinessLines(TempReadinessBuffer);
        ReadinessPage.RunModal();
    end;
    procedure SetSupplyMethodToExistingStock(DocumentType: Enum "Assembly Document Type"; AssemblyOrderNo: Code[20]; AssemblyLineNo: Integer)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if not AssemblyLine.Get(DocumentType, AssemblyOrderNo, AssemblyLineNo) then
            Error('Assembly order %1, line %2 no longer exists.', AssemblyOrderNo, AssemblyLineNo);
        ValidateExistingStockAllowed(AssemblyLine);
        AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Existing Stock");
        AssemblyLine.Modify(true);
        AssemblyLine.Get(DocumentType, AssemblyOrderNo, AssemblyLineNo);
        UpdateHeaderStageFromAssemblyLine(AssemblyLine);
    end;
    local procedure ValidateExistingStockAllowed(AssemblyLine: Record "Assembly Line")
    var
        BulkSupply: Record "BCR Assembly Bulk Supply";
    begin
        AssemblyLine.TestField(Type, AssemblyLine.Type::Item);
        AssemblyLine.TestField("No.");
        BulkSupply.SetRange("Parent Document Type", AssemblyLine."Document Type");
        BulkSupply.SetRange("Parent Assembly Order No.", AssemblyLine."Document No.");
        BulkSupply.SetRange("Parent Assembly Line No.", AssemblyLine."Line No.");
        if not BulkSupply.IsEmpty() then
            Error('Existing Stock cannot be selected because bulk supply allocations already exist for line %1.', AssemblyLine."Line No.");
        if AssemblyLine."BCR Purch. Receipt No." <> '' then
            Error('Existing Stock cannot be selected because purchase receipt %1 already exists.', AssemblyLine."BCR Purch. Receipt No.");
        if AssemblyLine."BCR PTR No." <> '' then
            Error('Existing Stock cannot be selected because transfer receipt %1 already exists.', AssemblyLine."BCR PTR No.");
        if AssemblyLine."BCR PTS No." <> '' then
            Error('Existing Stock cannot be selected because transfer shipment %1 already exists.', AssemblyLine."BCR PTS No.");
    end;
    local procedure IsTransferLineFullyReceived(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit(IsQtyFullyCovered(GetTransferReceivedQty(AssemblyLine), AssemblyLine."Quantity to Consume"));
    end;
    local procedure IsExistingStockAvailable(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit(IsQtyFullyCovered(GetExistingStockReadyQty(AssemblyLine), AssemblyLine."Quantity to Consume"));
    end;
    local procedure IsPurchaseLineFullyReceived(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit(IsQtyFullyCovered(GetPurchaseReceivedQty(AssemblyLine), AssemblyLine."Quantity to Consume"));
    end;
    local procedure IsReadinessDisplayLine(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit((AssemblyLine.Type = AssemblyLine.Type::Item) and (AssemblyLine."No." <> '') and (AssemblyLine."Quantity to Consume" <> 0));
    end;
    local procedure IsQtyFullyCovered(AvailableQty: Decimal; RequiredQty: Decimal): Boolean
    begin
        exit(Round(AvailableQty, 0.00001) >= Round(RequiredQty, 0.00001));
    end;
    local procedure MinDecimal(Value1: Decimal; Value2: Decimal): Decimal
    begin
        if Value1 < Value2 then
            exit(Value1);
        exit(Value2);
    end;
    procedure UpdateAssemblyLineCost(var AssemblyLine: Record "Assembly Line"): Boolean
    var
        NewUnitCost: Decimal;
    begin
        if AssemblyLine."Unit Cost" > 0 then
            exit(false);
        NewUnitCost := AssemblyLine.GetUnitCost();
        if NewUnitCost <= 0 then
            exit(false);
        AssemblyLine.Validate("Unit Cost", NewUnitCost);
        AssemblyLine.Validate(Quantity, AssemblyLine.Quantity);
        AssemblyLine.Modify(true);
        exit(true);
    end;
    procedure CheckComponentCostUpdateAllowed(AsseblyHeader: Record "Assembly Header")
    var
        AssemblyLine: Record "Assembly Line";
        ConsumptionExistsErr: Label 'Component unit costs cannot be updated because consumption has already been posted for assembly line %1.',
        Comment = '%1 = Assembly Line No.';
    begin
        AsseblyHeader.TestStatusOpen();
        AssemblyLine.SetRange("Document Type", AsseblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AsseblyHeader."No.");
        AssemblyLine.SetFilter("Consumed Quantity", '<>%1', 0);
        if AssemblyLine.FindFirst() then
            Error(ConsumptionExistsErr, AssemblyLine."Line No.");
    end;
    procedure CheckAssemblyLineSupplyMethodBeforePosting(AssemblyHeader: Record "Assembly Header")
    var
        AssemblyLine: Record "Assembly Line";
        SupplyMethodChanged: Boolean;
        BulkSuppliedQty: Decimal;
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange(Type, AssemblyLine.Type::Item);
        if AssemblyLine.FindSet(true) then
            repeat
                SupplyMethodChanged := false;
                case AssemblyLine."BCR Supply Method" of
                    AssemblyLine."BCR Supply Method"::Purchase:
                        if (AssemblyLine."BCR Purch. Order No." = '') and (AssemblyLine."BCR Purch. Receipt No." = '') then begin
                            AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Existing Stock");
                            SupplyMethodChanged := true;
                        end;
                    AssemblyLine."BCR Supply Method"::Transfer:
                        if (AssemblyLine."BCR Transfer Order No." = '') and (AssemblyLine."BCR PTS No." = '') and (AssemblyLine."BCR PTR No." = '') then begin
                            AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Existing Stock");
                            SupplyMethodChanged := true;
                        end;
                    AssemblyLine."BCR Supply Method"::"Bulk Assembly":
                        begin
                            BulkSuppliedQty := GetBulkSuppliedQty(AssemblyLine);
                            if Round(BulkSuppliedQty, 0.00001) > Round(AssemblyLine."Quantity to Consume", 0.00001) then
                                Error('Assembly line %1 has %2 %3 allocated from bulk supply, but only %4 %3 is required. Remove or adjust the excess bulk allocation before posting.', AssemblyLine."Line No.", BulkSuppliedQty, AssemblyLine."Unit of Measure Code", AssemblyLine."Quantity to Consume");
                            if (AssemblyLine."BCR Bulk Assembly Order No." = '') then begin
                                AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Existing Stock");
                                SupplyMethodChanged := true;
                            end;
                        end;
                end;
                if SupplyMethodChanged then
                    AssemblyLine.Modify(true);
            until AssemblyLine.Next() = 0;
    end;
    local procedure GetTransferReadyQty(AssemblyLine: Record "Assembly Line"): Decimal
    begin
        exit(GetExistingStockReadyQty(AssemblyLine));
    end;
    procedure UpdateSupplyMethod(AssemblyHeader: Record "Assembly Header")
    var
        AssemblyLine: Record "Assembly Line";
    begin
        AssemblyLine.Reset();
        AssemblyLine.SetRange("Document Type", AssemblyHeader."Document Type");
        AssemblyLine.SetRange("Document No.", AssemblyHeader."No.");
        AssemblyLine.SetRange(Type, AssemblyLine.Type::Item);
        if AssemblyLine.FindSet(true) then
            repeat
                if AssemblyLine."BCR Supply Method" = AssemblyLine."BCR Supply Method"::" " then begin
                    if IsBulkComponentLine(AssemblyLine) then begin
                        AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::"Bulk Assembly");
                        AssemblyLine.Modify(true);
                    end
                    else
                        if IsPurchaseComponentLine(AssemblyLine) then begin
                            AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::Purchase);
                            AssemblyLine.Modify(true);
                        end
                        else
                            if HasTransferSupplyEvidence(AssemblyLine) then begin
                                AssemblyLine.Validate("BCR Supply Method", AssemblyLine."BCR Supply Method"::Transfer);
                                AssemblyLine.Modify(true);
                            end;
                end;
            until AssemblyLine.Next() = 0;
        AssemblyHeader.Get(AssemblyHeader."Document Type", AssemblyHeader."No.");
        UpdateHeaderStage(AssemblyHeader);
    end;
    local procedure HasTransferSupplyEvidence(AssemblyLine: Record "Assembly Line"): Boolean
    begin
        exit((AssemblyLine."BCR Transfer Order No." <> '') or (AssemblyLine."BCR PTS No." <> '') or (AssemblyLine."BCR PTR No." <> ''));
    end;
}
