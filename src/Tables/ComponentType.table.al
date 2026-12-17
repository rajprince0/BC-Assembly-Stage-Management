table 60710 "BCR Component Type"
{
    Caption = 'Assembly Component Type';
    DataClassification = CustomerContent;
    LookupPageId = "BCR Component Types";
    DrillDownPageId = "BCR Component Types";
    fields
    {
        field(1; Code; Code[100]) { Caption = 'Code'; NotBlank = true; }
        field(2; Description; Text[100]) { Caption = 'Description'; }
    }
    keys { key(PK; Code) { Clustered = true; } }

    trigger OnRename()
    begin
        Error('Create a new type instead. Existing orders retain their original classification.');
    end;

    trigger OnDelete()
    var
        Product: Record Item;
        Component: Record "Assembly Line";
    begin
        if Code in ['BULK', 'LABOUR', 'ASSAY', 'RELEASE FOR SUPPLY', 'MATERIAL'] then
            Error('The built-in component types must be retained.');
        Product.SetRange("BCR Component Type", Code);
        Component.SetRange("BCR Component Type", Code);
        if not Product.IsEmpty() or not Component.IsEmpty() then
            Error('Component type %1 is already assigned.', Code);
    end;
}
