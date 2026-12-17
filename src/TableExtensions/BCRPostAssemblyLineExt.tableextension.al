tableextension 60545 BCRPostAssemblyLineExt extends "Posted Assembly Line"
{
    fields
    {
        field(60503; "BCR Component Type"; Text[100])
        {
            Caption = 'Component Type';
            ToolTip = 'Specifies the type of the component.';
            Editable = false;
        }
        field(60504; "BCR Start Date"; Date)
        {
            Caption = 'Start Date';
            ToolTip = 'Specifies the start date of the component.';
            Editable = false;
        }
        field(60505; "BCR End Date"; Date)
        {
            Caption = 'End Date';
            ToolTip = 'Specifies the start date of the component.';
            Editable = false;
        }
        field(60506; "BCR Transfer Order No."; Code[20])
        {
            Caption = 'Transfer Order No.';
            ToolTip = 'Specifies the Transfer Order number of the Assembly Order.';
            Editable = false;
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
        }
        field(60514; "BCR Bulk Assembly Order No."; Code[20])
        {
            Caption = 'Bulk Assembly Order No.';
            DataClassification = ToBeClassified;
            ToolTip = 'Specifies the Bulk Assembly Order No. of the Assembly Order.';
            TableRelation = "Posted Assembly Header"."No." where("Item No." = field("No."), "Location Code" = field("Location Code"));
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
}
