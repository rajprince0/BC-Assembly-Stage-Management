table 60551 "BCR Mfg Readiness Buffer"
{
    DataClassification = CustomerContent;
    TableType = Temporary;
    fields
    {
        field(1; "Entry No."; Integer)
        {
            DataClassification = SystemMetadata;
        }
        field(2; "Line No."; Integer)
        {
            DataClassification = CustomerContent;
        }
        field(3; "Item No."; Code[20])
        {
            DataClassification = CustomerContent;
        }
        field(4; Description; Text[100])
        {
            DataClassification = CustomerContent;
        }
        field(5; "BCR Supply Method"; Text[30])
        {
            DataClassification = CustomerContent;
        }
        field(6; "Location Code"; Code[10])
        {
            DataClassification = CustomerContent;
        }
        field(7; "Required Qty."; Decimal)
        {
            DataClassification = CustomerContent;
        }
        field(8; "Ready Qty."; Decimal)
        {
            DataClassification = CustomerContent;
        }
        field(9; "Fully Ready"; Boolean)
        {
            DataClassification = CustomerContent;
        }
        field(10; Status; Text[30])
        {
            DataClassification = CustomerContent;
        }
        field(11; "BCR Component Type"; Text[100])
        {
            DataClassification = CustomerContent;
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
