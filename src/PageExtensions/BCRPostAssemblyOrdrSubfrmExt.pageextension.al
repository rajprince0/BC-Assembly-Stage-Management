pageextension 60567 BCRPostAssemblyOrdrSubfrmExt extends "Posted Assembly Order Subform"
{
    layout
    {
        addafter(Description)
        {
            field("BCR Component Type"; Rec."BCR Component Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Component Type field.';
            }
            field("BCR Supply Method"; Rec."BCR Supply Method")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Supply Method field.';
            }
        }
        addafter("ShortcutDimCode[8]")
        {
            field("BCR Bulk Assembly Order No."; Rec."BCR Bulk Assembly Order No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Transfer Order No. field.';
                Editable = (Rec."BCR Component Type" = 'BULK');
            }
            field("BCR Transfer Order No."; Rec."BCR Transfer Order No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Transfer Order No. field.';
                Visible = false;
            }
            field("BCR PTS No."; Rec."BCR PTS No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Posted Transfer Shipment No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    TransferShipHeader: Record "Transfer Shipment Header";
                begin
                    if Rec."BCR PTS No." = '' then
                        exit;
                    TransferShipHeader.Get(Rec."BCR PTS No.");
                    Page.Run(Page::"Posted Transfer Shipment", TransferShipHeader);
                end;
            }
            field("BCR PTR No."; Rec."BCR PTR No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Posted Transfer Receipt No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    TransferRcptHeader: Record "Transfer Receipt Header";
                begin
                    if Rec."BCR PTR No." = '' then
                        exit;
                    TransferRcptHeader.Get(Rec."BCR PTR No.");
                    Page.Run(Page::"Posted Transfer Receipt", TransferRcptHeader);
                end;
            }
            field("BCR Purch. Order No."; Rec."BCR Purch. Order No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Purchase Order No. field.';
                Visible = false;
            }
            field("BCR Purch. Receipt No."; Rec."BCR Purch. Receipt No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the value of the Posted Purchase Receipt No. field.';
                DrillDown = true;
                trigger OnDrillDown()
                var
                    PurchRcptHeader: Record "Purch. Rcpt. Header";
                begin
                    if Rec."BCR Purch. Receipt No." = '' then
                        exit;
                    PurchRcptHeader.Get(Rec."BCR Purch. Receipt No.");
                    Page.Run(Page::"Posted Purchase Receipt", PurchRcptHeader);
                end;
            }
        }
    }
}
