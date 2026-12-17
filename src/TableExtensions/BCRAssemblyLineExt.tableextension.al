tableextension 60541 BCRAssemblyLineExt extends "Assembly Line"
{
    fields
    {
        field(60703; "BCR Main Item No."; Code[20])
        {
            FieldClass = FlowField;
            CalcFormula = lookup("Assembly Header"."Item No." where("Document Type" = field("Document Type"), "No." = field("Document No.")));
            Editable = false;
        }
        field(60500; "BCR Assembly Order Description"; Text[100])
        {
            Caption = 'Assembly Order Description';
            CalcFormula = lookup("Assembly Header"."Description" where("No." = field("Document No."), "Document Type" = const(Order)));
            ToolTip = 'Specifies the description of the assembly order.';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60501; "BCR Assembly Order Quantity"; Decimal)
        {
            Caption = 'Assembly Order Quantity';
            CalcFormula = lookup("Assembly Header"."Quantity" where("No." = field("Document No."), "Document Type" = const(Order)));
            ToolTip = 'Specifies the quantity of the assembly order.';
            Editable = false;
            FieldClass = FlowField;
        }
        field(60502; "BCR Stock on Hand"; Decimal)
        {
            AutoFormatType = 0;
            FieldClass = FlowField;
            CalcFormula = sum("Item Ledger Entry".Quantity where("Item No." = field("No."), "Location Code" = field("Location Code")));
            Caption = 'Stock on Hand';
            ToolTip = 'Specifies for the SKU, the same as the field does on the item card.';
            DecimalPlaces = 0 : 5;
            Editable = false;
        }
        field(60503; "BCR Component Type"; Text[100])
        {
            Caption = 'Component Type';
            ToolTip = 'Specifies the type of the component.';
            Editable = false;
            trigger OnValidate()
            begin
                ApplyDefaultSupplyMethodFromComponentType();
            end;
        }
        field(60504; "BCR Start Date"; Date)
        {
            Caption = 'Start Date';
            ToolTip = 'Specifies the Start date of the Assembly Order.';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60505; "BCR End Date"; Date)
        {
            Caption = 'End Date';
            ToolTip = 'Specifies the End date of the Assembly Order.';
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(60506; "BCR Transfer Order No."; Code[20])
        {
            Caption = 'Transfer Order No.';
            ToolTip = 'Specifies the Transfer Order number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
            TableRelation = "Transfer Header";
        }
        field(60507; "BCR Transfer Order Line No."; Integer)
        {
            Caption = 'Transfer Order Line No.';
            ToolTip = 'Specifies the Transfer Order line number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(60508; "BCR Purch. Order No."; Code[20])
        {
            Caption = 'Purchase Order No.';
            ToolTip = 'Specifies the Purchase Order number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
            TableRelation = "Purchase Header" where("Document Type" = const(Order));
        }
        field(60509; "BCR Purch. Order Line No."; Integer)
        {
            Caption = 'Purchase Order No.';
            ToolTip = 'Specifies the Purchase Order number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
        }
        field(60510; "BCR PTS No."; Code[20])
        {
            Caption = 'Transfer Shipment No.';
            ToolTip = 'Specifies the Transfer Shipment number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
            TableRelation = "Transfer Shipment Header";
        }
        field(60511; "BCR PTR No."; Code[20])
        {
            Caption = 'Transfer Receipt No.';
            ToolTip = 'Specifies the Transfer Receipt number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
            TableRelation = "Transfer Receipt Header";
        }
        field(60512; "BCR Purch. Receipt No."; Code[20])
        {
            Caption = 'Purchase Receipt No.';
            ToolTip = 'Specifies the Purchase Receipt number of the Assembly Order.';
            Editable = false;
            DataClassification = ToBeClassified;
            TableRelation = "Purch. Rcpt. Header";
        }
        field(60513; "BCR Supply Method"; enum "BCR Component Supply Method")
        {
            Caption = 'Supply Method';
            ToolTip = 'Specifies the Supply Method of the Assembly Order.';
            DataClassification = ToBeClassified;
            Editable = false;
            trigger OnValidate()
            begin
                EnsureComponentTypeFromItem();
                ValidateSupplyMethod();
            end;
        }
        field(60514; "BCR Bulk Assembly Order No."; Code[20])
        {
            Caption = 'Bulk Assembly Order No.';
            DataClassification = ToBeClassified;
            ToolTip = 'Specifies the Latest Posted Bulk Assembly Order No. of the Assembly Order.';
            TableRelation = "Posted Assembly Header"."No." where("Item No." = field("No."), "Location Code" = field("Location Code"));
            trigger OnValidate()
            begin
                if "BCR Bulk Assembly Order No." <> '' then
                    TestField("BCR Component Type", 'BULK');
            end;
        }
        field(60515; "BCR Bulk Supplied Quantity"; Decimal)
        {
            Caption = 'Bulk Supplied Quantity';
            DecimalPlaces = 0 : 5;
            DataClassification = ToBeClassified;
            ToolTip = 'Specifies the Bulk Supplied Quantity of the Assembly Order.';
            Editable = false;
        }
        field(60516; "BCR Bulk Supply Completed"; Boolean)
        {
            Caption = 'Bulk Supply Completed';
            Editable = false;
            DataClassification = ToBeClassified;
            ToolTip = 'Specifies the Bulk Supplied Completed of the Assembly Order.';
        }
    }
    keys
    {
        key(BCRItemDueDate; Type, "No.", "Due Date", "Document Type", "Document No.", "Line No.")
        {
        }
    }
    fieldgroups
    {
    }
    local procedure ValidateSupplyMethod()
    begin
        case "BCR Supply Method" of
            "BCR Supply Method"::Transfer:
                begin
                    if IsBulkComponent() then
                        Error('A BULK component cannot use the Transfer supply method.');
                    if IsPurchaseComponent() then
                        Error('A Purchase component cannot use the Transfer supply method.');
                    if "BCR Purch. Order No." <> '' then
                        Error('Purchase Order %1 is already linked to this line.', "BCR Purch. Order No.");
                end;
            "BCR Supply Method"::Purchase:
                begin
                    if IsBulkComponent() then
                        Error('A BULK component cannot use the Purchase supply method.');
                    if "BCR Transfer Order No." <> '' then
                        Error('Transfer Order %1 is already linked to this line.', "BCR Transfer Order No.");
                end;
            "BCR Supply Method"::"Existing Stock":
                begin
                    if "BCR Transfer Order No." <> '' then
                        Error('Clear Transfer Order %1 before selecting Existing Stock.', "BCR Transfer Order No.");
                    if "BCR Purch. Order No." <> '' then
                        Error('Clear Purchase Order %1 before selecting Existing Stock.', "BCR Purch. Order No.");
                    if "BCR Bulk Assembly Order No." <> '' then
                        Error('Clear Bulk Assembly Order %1 before selecting Existing Stock.', "BCR Bulk Assembly Order No.");
                end;
            "BCR Supply Method"::"Bulk Assembly":
                if not IsBulkComponent() then
                    Error('Bulk Assembly supply method can only be used for BULK component lines.');
        end;
    end;
    local procedure EnsureComponentTypeFromItem()
    var
        Item: Record Item;
    begin
        if Type <> Type::Item then
            exit;
        if "No." = '' then
            exit;
        if "BCR Component Type" <> '' then
            exit;
        if not Item.Get("No.") then
            exit;
        if Item."BCR Component Type" = '' then
            exit;
        "BCR Component Type" := Item."BCR Component Type";
    end;
    procedure ApplyDefaultSupplyMethodFromComponentType(): Boolean
    begin
        if "BCR Supply Method" <> "BCR Supply Method"::" " then
            exit(false);
        if IsPurchaseComponent() then begin
            "BCR Supply Method" := "BCR Supply Method"::Purchase;
            exit(true);
        end;
        if IsBulkComponent() then begin
            "BCR Supply Method" := "BCR Supply Method"::"Bulk Assembly";
            exit(true);
        end;
        exit(false);
    end;
    local procedure IsBulkComponent(): Boolean
    begin
        exit(UpperCase(Format("BCR Component Type").Trim()) = 'BULK');
    end;
    local procedure IsPurchaseComponent(): Boolean
    begin
        exit(UpperCase("BCR Component Type") in ['LABOUR', 'ASSAY', 'RELEASE FOR SUPPLY']);
    end;
    var
        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
}
