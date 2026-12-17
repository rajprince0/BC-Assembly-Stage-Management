pageextension 60565 BCRAssemblyOrdersExt extends "Assembly Orders"
{
    layout
    {
        addbefore("Remaining Quantity")
        {
            field("BCR Assembly Stage"; Rec."BCR Assembly Stage")
            {
                ApplicationArea = All;
                Editable = false;
                StyleExpr = AssemblyStageStyle;
            }
        }
    }
    var
        AssemblyStageStyle: Text;
    trigger OnAfterGetRecord()
    begin
        AssemblyStageStyle := GetAssemblyStageStyle();
    end;
    local procedure GetAssemblyStageStyle(): Text
    begin
        case Rec."BCR Assembly Stage" of
            Rec."BCR Assembly Stage"::"Under Planning":
                exit('Subordinate');
            Rec."BCR Assembly Stage"::"PO Created",
            Rec."BCR Assembly Stage"::"TO Created",
            Rec."BCR Assembly Stage"::"Shipment Created",
            Rec."BCR Assembly Stage"::"Supply In Progress",
            Rec."BCR Assembly Stage"::"Transfer Shipped",
            Rec."BCR Assembly Stage"::"Waiting for Bulk":
                exit('Ambiguous');
            Rec."BCR Assembly Stage"::Picked,
            Rec."BCR Assembly Stage"::"Transfer Received",
            Rec."BCR Assembly Stage"::"PO Received":
                exit('Strong');
            Rec."BCR Assembly Stage"::"Partially Ready":
                exit('StrongAccent');
            Rec."BCR Assembly Stage"::"Partially Picked":
                exit('Attention');
            Rec."BCR Assembly Stage"::"Ready for Manufacturing":
                exit('Favorable');
        end;
    end;
}
