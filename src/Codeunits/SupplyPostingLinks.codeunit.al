codeunit 60711 "BCR Supply Posting Links"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Purch.-Post", 'OnBeforePurchRcptLineInsert', '', false, false)]
    local procedure CopyPurchase(var PurchRcptLine: Record "Purch. Rcpt. Line"; var PurchLine: Record "Purchase Line")
    begin
        if PurchLine."BCR Assembly Order No." = '' then
            exit;
        PurchRcptLine."BCR Assembly Order No." := PurchLine."BCR Assembly Order No.";
        PurchRcptLine."BCR Assembly Line No." := PurchLine."BCR Assembly Line No.";
        PurchRcptLine."BCR PR No." := PurchLine."BCR PR No.";
        PurchRcptLine."BCR Q. Needed" := PurchLine."BCR Q. Needed";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Shipment Line", 'OnAfterCopyFromTransferLine', '', false, false)]
    local procedure CopyShipment(var TransferShipmentLine: Record "Transfer Shipment Line"; TransferLine: Record "Transfer Line")
    var
        Original: Record "Transfer Line";
    begin
        if (TransferLine."BCR Assembly Order No." = '') and (TransferLine."Derived From Line No." <> 0) then
            if Original.Get(TransferLine."Document No.", TransferLine."Derived From Line No.") then
                TransferLine := Original;
        if TransferLine."BCR Assembly Order No." = '' then
            exit;
        TransferShipmentLine."BCR Assembly Order No." := TransferLine."BCR Assembly Order No.";
        TransferShipmentLine."BCR Assembly Line No." := TransferLine."BCR Assembly Line No.";
        TransferShipmentLine."BCR PR No." := TransferLine."BCR PR No.";
        TransferShipmentLine."BCR Q. Needed" := TransferLine."BCR Q. Needed";
    end;

    [EventSubscriber(ObjectType::Table, Database::"Transfer Receipt Line", 'OnAfterCopyFromTransferLine', '', false, false)]
    local procedure CopyReceipt(var TransferReceiptLine: Record "Transfer Receipt Line"; TransferLine: Record "Transfer Line")
    var
        Original: Record "Transfer Line";
    begin
        if (TransferLine."BCR Assembly Order No." = '') and (TransferLine."Derived From Line No." <> 0) then
            if Original.Get(TransferLine."Document No.", TransferLine."Derived From Line No.") then
                TransferLine := Original;
        if TransferLine."BCR Assembly Order No." = '' then
            exit;
        TransferReceiptLine."BCR Assembly Order No." := TransferLine."BCR Assembly Order No.";
        TransferReceiptLine."BCR Assembly Line No." := TransferLine."BCR Assembly Line No.";
        TransferReceiptLine."BCR PR No." := TransferLine."BCR PR No.";
        TransferReceiptLine."BCR Q. Needed" := TransferLine."BCR Q. Needed";
    end;
}
