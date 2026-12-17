codeunit 60715 "BCR Assembly Checks"
{
    Subtype = Test;

    [Test]
    procedure BulkDefaultsToAssembly()
    var
        Component: Record "Assembly Line" temporary;
    begin
        Component."BCR Component Type" := 'BULK';
        Component.ApplyDefaultSupplyMethodFromComponentType();
        Component.TestField("BCR Supply Method", Component."BCR Supply Method"::"Bulk Assembly");
    end;

    [Test]
    procedure LabourDefaultsToPurchase()
    var
        Component: Record "Assembly Line" temporary;
    begin
        Component."BCR Component Type" := 'LABOUR';
        Component.ApplyDefaultSupplyMethodFromComponentType();
        Component.TestField("BCR Supply Method", Component."BCR Supply Method"::Purchase);
    end;

    [Test]
    procedure ExplicitStockIsPreserved()
    var
        Component: Record "Assembly Line" temporary;
    begin
        Component."BCR Component Type" := 'BULK';
        Component."BCR Supply Method" := Component."BCR Supply Method"::"Existing Stock";
        Component.ApplyDefaultSupplyMethodFromComponentType();
        Component.TestField("BCR Supply Method", Component."BCR Supply Method"::"Existing Stock");
    end;

    [Test]
    procedure RejectExcessAllocation()
    var
        Allocation: Record "BCR Assembly Bulk Supply" temporary;
    begin
        Allocation."Posted Quantity" := 10;
        asserterror Allocation.Validate("Allocated Quantity", 11);
    end;
}
