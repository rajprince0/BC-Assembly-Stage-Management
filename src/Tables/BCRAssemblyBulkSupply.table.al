table 60502 "BCR Assembly Bulk Supply"
{
    Caption = 'Assembly Bulk Supply';
    DataClassification = CustomerContent;
    fields
    {
        field(1; "Parent Document Type"; Enum "Assembly Document Type")
        {
            Caption = 'Parent Document Type';
            DataClassification = ToBeClassified;
        }
        field(2; "Parent Assembly Order No."; Code[20])
        {
            Caption = 'Parent Assembly Order No.';
            DataClassification = ToBeClassified;
            TableRelation = "Assembly Header"."No." where("Document Type" = field("Parent Document Type"));
        }
        field(3; "Parent Assembly Line No."; Integer)
        {
            Caption = 'Parent Assembly Line No.';
            DataClassification = ToBeClassified;
        }
        field(4; "Posted Assembly Order No."; Code[20])
        {
            Caption = 'Posted Bulk Assembly Order No.';
            DataClassification = ToBeClassified;
            TableRelation = "Posted Assembly Header"."No.";
        }
        field(5; "Posted Assembly Item No."; Code[20])
        {
            Caption = 'Posted Assembly Item No.';
            DataClassification = ToBeClassified;
            TableRelation = Item;
            Editable = false;
        }
        field(6; "Location Code"; Code[10])
        {
            Caption = 'Location Code';
            TableRelation = Location;
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(7; "Unit of Measure Code"; Code[10])
        {
            Caption = 'Unit of Measure Code';
            TableRelation = "Item Unit of Measure".Code where("Item No." = field("Posted Assembly Item No."));
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(8; "Posted Quantity"; Decimal)
        {
            Caption = 'Posted Quantity';
            DecimalPlaces = 0 : 5;
            DataClassification = ToBeClassified;
            Editable = false;
        }
        field(9; "Allocated Quantity"; Decimal)
        {
            Caption = 'Allocated Quantity';
            DecimalPlaces = 0 : 5;
            trigger OnValidate()
            begin
                if "Allocated Quantity" <= 0 then
                    Error('Allocated Quantity must be greater than zero.');
                if "Allocated Quantity" > "Posted Quantity" then
                    Error('Allocated Quantity %1 cannot exceed posted quantity %2.', "Allocated Quantity", "Posted Quantity");
            end;
        }
    }
    keys
    {
        key(PK; "Parent Document Type", "Parent Assembly Order No.", "Parent Assembly Line No.", "Posted Assembly Order No.")
        {
            Clustered = true;
        }
        key(PostedBulkOrder; "Posted Assembly Order No.")
        {
            SumIndexFields = "Allocated Quantity";
        }
        key(ParentLine; "Parent Document Type", "Parent Assembly Order No.", "Parent Assembly Line No.")
        {
            SumIndexFields = "Allocated Quantity";
        }
    }
}
