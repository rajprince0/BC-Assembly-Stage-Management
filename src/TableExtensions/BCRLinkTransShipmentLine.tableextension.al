tableextension 60702 "BCR Link Trans Shipment Line" extends "Transfer Shipment Line"
{
    fields
    {
        field(60706; "BCR PR No."; Code[20]) { Caption = 'PR No.'; DataClassification = CustomerContent; Editable = false; }
        field(60707; "BCR Q. Needed"; Decimal) { Caption = 'Q. Needed'; DataClassification = CustomerContent; Editable = false; DecimalPlaces = 0 : 5; }
        field(60701; "BCR Assembly Order No."; Code[20])
        {
            Caption = 'Assembly Order No.';
            DataClassification = CustomerContent;
            
        }
        field(60702; "BCR Assembly Line No."; Integer)
        {
            Caption = 'Assembly Line No.';
            DataClassification = CustomerContent;
            
        }
    }
}
