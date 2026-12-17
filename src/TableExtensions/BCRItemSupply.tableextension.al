tableextension 60700 "BCR Item Supply" extends "Item"
{
    fields
    {
        field(60700; "BCR Component Type"; Code[100])
        {
            Caption = 'Component Type';
            TableRelation = "BCR Component Type".Code;
            DataClassification = CustomerContent;
            
        }
    }
}
