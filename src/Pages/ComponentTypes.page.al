page 60710 "BCR Component Types"
{
    PageType = List;
    SourceTable = "BCR Component Type";
    ApplicationArea = All;
    UsageCategory = Administration;
    Caption = 'Assembly Component Types';
    layout
    {
        area(Content)
        {
            repeater(Types)
            {
                field(Code; Rec.Code) { ApplicationArea = All; }
                field(Description; Rec.Description) { ApplicationArea = All; }
            }
        }
    }
}
