tableextension 60546 BCRAssemblyHdrExt extends "Assembly Header"
{
    fields
    {
        field(60706; "BCR PR Code"; Code[20]) { Caption = 'PR Code'; DataClassification = CustomerContent;  }
        field(60500; "BCR Assembly Stage"; Enum "BCR Assembly Stage")
        {
            DataClassification = ToBeClassified;
            Caption = 'Assembly Stage';
        }
        modify("Item No.")
        {
            trigger OnBeforeValidate()
            begin
                CheckComponentRefreshAllowed();
            end;
        }
    }
    local procedure CheckComponentRefreshAllowed()
    begin
        if xRec."Item No." = '' then
            exit;
        if Rec."BCR Assembly Stage" <> Rec."BCR Assembly Stage"::"Under Planning" then
            Error(ItemNoRefreshNotAllowedErr, Rec."No.", Format(Rec."BCR Assembly Stage"));
        if HasComponentSupplyActivity() then
            Error(SupplyActivityExistsErr, Rec."No.");
    end;
    local procedure HasComponentSupplyActivity(): Boolean
    var
        AssemblyLine: Record "Assembly Line";
    begin
        AssemblyLine.SetRange("Document Type", Rec."Document Type");
        AssemblyLine.SetRange("Document No.", Rec."No.");
        if AssemblyLine.FindSet() then
            repeat
                if (AssemblyLine."BCR Transfer Order No." <> '') or
                   (AssemblyLine."BCR Purch. Order No." <> '') or
                   (AssemblyLine."BCR Purch. Receipt No." <> '') or
                   (AssemblyLine."BCR PTS No." <> '') or
                   (AssemblyLine."BCR PTR No." <> '')
                then
                    exit(true);
            until AssemblyLine.Next() = 0;
        exit(false);
    end;
    var
        ItemNoRefreshNotAllowedErr: Label 'The item number cannot be revalidated on assembly order %1 because the assembly stage is %2. Component lines may already contain purchase, transfer, receipt, reservation, or supply information. Use Refresh Components while the order is Under Planning.';
        SupplyActivityExistsErr: Label 'Assembly order %1 cannot be refreshed because supply activity already exists against one or more component lines. Purchase Orders, Transfer Orders, Receipts, Reservations, or Item Tracking may be linked to the assembly lines.';
}
