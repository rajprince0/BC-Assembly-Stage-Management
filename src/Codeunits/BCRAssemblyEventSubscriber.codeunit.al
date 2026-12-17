codeunit 60503 "BCR Assembly Event Subscriber"
{
    Permissions = tabledata "Posted Assembly Header" = RIM,
                tabledata "Posted Assembly Line" = RIM;
    trigger OnRun()
    begin

    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Assembly-Post", 'OnBeforePost', '', false, false)]
    local procedure AssemblyPostOnBeforePost(var AssemblyHeader: Record "Assembly Header")
    begin
        StageMgt.CheckAssemblyLineSupplyMethodBeforePosting(AssemblyHeader);

        StageMgt.UpdateHeaderStage(AssemblyHeader);

        AssemblyHeader.Get(AssemblyHeader."Document Type", AssemblyHeader."No.");

        if AssemblyHeader."BCR Assembly Stage" <> AssemblyHeader."BCR Assembly Stage"::"Ready for Manufacturing" then
            Error('Assembly order %1 cannot be posted because the Assembly Stage is %2. The order must be Ready for Manufacturing before posting.', AssemblyHeader."No.", AssemblyHeader."BCR Assembly Stage");
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Assembly Line Management", 'OnBeforeUpdateAssemblyLines', '', false, false)]
    local procedure OnBeforeUpdateAssemblyLines(var AsmHeader: Record "Assembly Header"; OldAsmHeader: Record "Assembly Header"; FieldNum: Integer; ReplaceLinesFromBOM: Boolean; CurrFieldNo: Integer; CurrentFieldNum: Integer; var IsHandled: Boolean; HideValidationDialog: Boolean)
    begin
        
        if not (ReplaceLinesFromBOM and (FieldNum = 0)) then
            exit;

        if AsmHeader."BCR Assembly Stage" <> AsmHeader."BCR Assembly Stage"::"Under Planning" then
            Error('Refresh Lines is only allowed while the Assembly Stage is Under Planning. Current stage is %1.', AsmHeader."BCR Assembly Stage");

        CheckNoSupplyReferences(AsmHeader);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Assembly Header", 'OnAfterInsertEvent', '', false, false)]
    local procedure AssemblyHeader_OnAfterInsert(var Rec: Record "Assembly Header"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        StageMgt.UpdateHeaderStage(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Assembly Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure AssemblyLine_OnAfterInsert(var Rec: Record "Assembly Line"; RunTrigger: Boolean)
    var
        AssemblyHeader: Record "Assembly Header";
        Item: Record Item;
        IsModified: Boolean;
    begin
        if Rec.IsTemporary then
            exit;

        if Rec.Type <> Rec.Type::Item then
            exit;

        if AssemblyHeader.Get(Rec."Document Type", Rec."Document No.") then begin
            if Rec."BCR Start Date" <> AssemblyHeader."Starting Date" then begin
                Rec.Validate("BCR Start Date", AssemblyHeader."Starting Date");
                IsModified := true;
            end;

            if Rec."BCR End Date" <> AssemblyHeader."Ending Date" then begin
                Rec.Validate("BCR End Date", AssemblyHeader."Ending Date");
                IsModified := true;
            end;
        end;

        if Item.Get(Rec."No.") then
            if Rec."BCR Component Type" <> Item."BCR Component Type" then begin
                Rec.Validate("BCR Component Type", Item."BCR Component Type");
                IsModified := true;
            end;

        if Rec.ApplyDefaultSupplyMethodFromComponentType() then
            IsModified := true;

        if IsModified then
            Rec.Modify(true);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Assembly Line", 'OnAfterModifyEvent', '', false, false)]
    local procedure AssemblyLine_OnAfterModify(var Rec: Record "Assembly Line"; var xRec: Record "Assembly Line"; RunTrigger: Boolean)
    begin
        if Rec.IsTemporary then
            exit;

        if (Rec."BCR Supply Method" <> xRec."BCR Supply Method") or
            (Rec."BCR Transfer Order No." <> xRec."BCR Transfer Order No.") or
            (Rec."BCR Transfer Order Line No." <> xRec."BCR Transfer Order Line No.") or
            (Rec."BCR PTS No." <> xRec."BCR PTS No.") or
            (Rec."BCR PTR No." <> xRec."BCR PTR No.") or
            (Rec."BCR Purch. Order No." <> xRec."BCR Purch. Order No.") or
            (Rec."BCR Purch. Order Line No." <> xRec."BCR Purch. Order Line No.") or
            (Rec."BCR Purch. Receipt No." <> xRec."BCR Purch. Receipt No.") or
            (Rec."BCR Bulk Assembly Order No." <> xRec."BCR Bulk Assembly Order No.") or
            (Rec."BCR Bulk Supplied Quantity" <> xRec."BCR Bulk Supplied Quantity") or
            (Rec."BCR Bulk Supply Completed" <> xRec."BCR Bulk Supply Completed") or
            (Rec."Quantity to Consume" <> xRec."Quantity to Consume") or
            (Rec."Location Code" <> xRec."Location Code")
        then
            StageMgt.UpdateHeaderStageFromAssemblyLine(Rec);
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Header", 'OnAfterDeleteEvent', '', false, false)]
    local procedure TransferHeader_OnAfterDelete(var Rec: Record "Transfer Header"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        AssemblyLine.Reset();
        AssemblyLine.SetRange("BCR Transfer Order No.", Rec."No.");
        if AssemblyLine.FindSet(true) then
            repeat
                
                if (AssemblyLine."BCR PTS No." = '') and (AssemblyLine."BCR PTR No." = '') then begin
                    AssemblyLine."BCR Transfer Order No." := '';
                    AssemblyLine."BCR Transfer Order Line No." := 0;
                    AssemblyLine.Modify(false);
                    StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
                end;
            until AssemblyLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Line", 'OnAfterDeleteEvent', '', false, false)]
    local procedure TransferLine_OnAfterDelete(var Rec: Record "Transfer Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        if Rec."BCR Assembly Order No." = '' then
            exit;

        if Rec."BCR Assembly Line No." = 0 then
            exit;

        if AssemblyLine.Get(AssemblyLine."Document Type"::Order, Rec."BCR Assembly Order No.", Rec."BCR Assembly Line No.") then begin
            
            if (AssemblyLine."BCR PTS No." = '') and (AssemblyLine."BCR PTR No." = '') then begin
                AssemblyLine."BCR Transfer Order No." := '';
                AssemblyLine."BCR Transfer Order Line No." := 0;
                AssemblyLine.Modify(false);
                StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
            end;
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Shipment Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure TransferShipmentLine_OnAfterInsert(var Rec: Record "Transfer Shipment Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        if Rec."BCR Assembly Order No." = '' then
            exit;

        if Rec."BCR Assembly Line No." = 0 then
            exit;

        if AssemblyLine.Get(AssemblyLine."Document Type"::Order, Rec."BCR Assembly Order No.", Rec."BCR Assembly Line No.") then begin
            AssemblyLine."BCR PTS No." := Rec."Document No.";
            AssemblyLine.Modify(false);

            StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Receipt Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure TransferReceiptLine_OnAfterInsert(var Rec: Record "Transfer Receipt Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        if Rec."BCR Assembly Order No." = '' then
            exit;

        if Rec."BCR Assembly Line No." = 0 then
            exit;

        if AssemblyLine.Get(AssemblyLine."Document Type"::Order, Rec."BCR Assembly Order No.", Rec."BCR Assembly Line No.") then begin
            AssemblyLine."BCR PTR No." := Rec."Document No.";
            AssemblyLine.Modify(false);

            StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Shipment Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure WhseShipmentLine_OnAfterInsert(var Rec: Record "Warehouse Shipment Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        AssemblyLine.Reset();
        AssemblyLine.SetRange("BCR Transfer Order No.", Rec."Source No.");
        if AssemblyLine.FindSet() then
            repeat
                StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
            until AssemblyLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Warehouse Shipment Line", 'OnAfterDeleteEvent', '', false, false)]
    local procedure WhseShipmentLine_OnAfterDelete(var Rec: Record "Warehouse Shipment Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        AssemblyLine.Reset();
        AssemblyLine.SetRange("BCR Transfer Order No.", Rec."Source No.");
        if AssemblyLine.FindSet() then
            repeat
                StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
            until AssemblyLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Registered Whse. Activity Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure RegPickLine_OnAfterInsert(var Rec: Record "Registered Whse. Activity Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        AssemblyLine.Reset();
        AssemblyLine.SetRange("BCR Transfer Order No.", Rec."Source No.");
        if AssemblyLine.FindSet() then
            repeat
                StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
            until AssemblyLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purch. Rcpt. Line", 'OnAfterInsertEvent', '', false, false)]
    local procedure PurchRcptLine_OnAfterInsert(var Rec: Record "Purch. Rcpt. Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        if Rec."BCR Assembly Order No." = '' then
            exit;

        if Rec."BCR Assembly Line No." = 0 then
            exit;

        if AssemblyLine.Get(AssemblyLine."Document Type"::Order, Rec."BCR Assembly Order No.", Rec."BCR Assembly Line No.") then begin
            AssemblyLine."BCR Purch. Receipt No." := Rec."Document No.";

            if AssemblyLine."BCR Purch. Order No." = '' then
                AssemblyLine."BCR Purch. Order No." := Rec."Order No.";

            if AssemblyLine."BCR Purch. Order Line No." = 0 then
                AssemblyLine."BCR Purch. Order Line No." := Rec."Order Line No.";
            AssemblyLine.Modify(false);
            StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Header", 'OnAfterDeleteEvent', '', false, false)]
    local procedure PurchaseHeader_OnAfterDelete(var Rec: Record "Purchase Header"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        if Rec."Document Type" <> Rec."Document Type"::Order then
            exit;

        AssemblyLine.Reset();
        AssemblyLine.SetRange("BCR Purch. Order No.", Rec."No.");

        if AssemblyLine.FindSet(true) then
            repeat
                
                if AssemblyLine."BCR Purch. Receipt No." = '' then begin
                    AssemblyLine."BCR Purch. Order No." := '';
                    AssemblyLine."BCR Purch. Order Line No." := 0;
                    AssemblyLine.Modify(false);
                    StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
                end;
            until AssemblyLine.Next() = 0;
    end;

    [EventSubscriber(ObjectType::Table, Database::"Purchase Line", 'OnAfterDeleteEvent', '', false, false)]
    local procedure PurchaseLine_OnAfterDelete(var Rec: Record "Purchase Line"; RunTrigger: Boolean)
    var
        AssemblyLine: Record "Assembly Line";
    begin
        if Rec.IsTemporary then
            exit;

        if Rec."Document Type" <> Rec."Document Type"::Order then
            exit;

        if Rec."BCR Assembly Order No." = '' then
            exit;

        if Rec."BCR Assembly Line No." = 0 then
            exit;

        if AssemblyLine.Get(AssemblyLine."Document Type"::Order, Rec."BCR Assembly Order No.", Rec."BCR Assembly Line No.") then begin
            if AssemblyLine."BCR Purch. Receipt No." = '' then begin
                AssemblyLine."BCR Purch. Order No." := '';
                AssemblyLine."BCR Purch. Order Line No." := 0;
                AssemblyLine.Modify(false);
                StageMgt.UpdateHeaderStageFromAssemblyLine(AssemblyLine);
            end;
        end;
    end;

    local procedure CheckNoSupplyReferences(AsmHeader: Record "Assembly Header")
    var
        AsmLine: Record "Assembly Line";
    begin
        AsmLine.SetRange("Document Type", AsmHeader."Document Type");
        AsmLine.SetRange("Document No.", AsmHeader."No.");

        if AsmLine.FindSet() then
            repeat
                if (AsmLine."BCR Transfer Order No." <> '') or (AsmLine."BCR Purch. Order No." <> '') or (AsmLine."BCR PTS No." <> '') or (AsmLine."BCR PTR No." <> '') or (AsmLine."BCR Purch. Receipt No." <> '') then
                    Error('Refresh Lines is not allowed because line %1 already contains supply or transfer document references.', AsmLine."Line No.");
            until AsmLine.Next() = 0;
    end;

    var
        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
}
