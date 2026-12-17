enum 60502 "BCR Assembly Stage"
{
    Extensible = true;

    value(0; "Under Planning") { Caption = 'Under Planning'; }
    value(1; "TO Created") { Caption = 'Transfer Order Created'; }
    value(2; "PO Created") { Caption = 'Purchase Order Created'; }
    value(3; "Supply In Progress") { Caption = 'Supply in Progress'; }
    value(4; "Shipment Created") { Caption = 'Warehouse Shipment Created'; }
    value(5; Picked) { Caption = 'Materials Picked'; }
    value(6; "Partially Picked") { Caption = 'Materials Partially Picked'; }
    value(7; "Transfer Shipped") { Caption = 'Transfer Shipment Posted'; }
    value(8; "Transfer Received") { Caption = 'Transfer Receipt Posted'; }
    value(9; "PO Received") { Caption = 'Purchase Receipt Posted'; }
    value(10; "Waiting for Bulk") { Caption = 'Waiting for Bulk Material'; }
    value(11; "Partially Ready") { Caption = 'Partially Ready for Manufacturing'; }
    value(12; "Ready for Manufacturing") { Caption = 'Ready for Manufacturing'; }
}
