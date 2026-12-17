codeunit 60710 "BCR Seed Component Types"
{
    Subtype = Install;
    trigger OnInstallAppPerCompany()
    begin
        Seed('BULK', 'Allocate posted assembly output');
        Seed('LABOUR', 'Purchase labour');
        Seed('ASSAY', 'Purchase testing services');
        Seed('RELEASE FOR SUPPLY', 'Purchase release services');
        Seed('MATERIAL', 'Transfer or use existing stock');
    end;

    local procedure Seed(TypeCode: Code[100]; TypeDescription: Text[100])
    var
        Kind: Record "BCR Component Type";
    begin
        if Kind.Get(TypeCode) then
            exit;
        Kind.Code := TypeCode;
        Kind.Description := TypeDescription;
        Kind.Insert(true);
    end;
}
