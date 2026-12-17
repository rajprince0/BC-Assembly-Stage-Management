pageextension 60713 "BCR Transfer Links" extends "Transfer Order Subform"
{
    layout
    {
        addafter(Quantity)
        {
            field("BCR Assembly Order No."; Rec."BCR Assembly Order No.") { ApplicationArea = All; Editable = false; }
            field("BCR Assembly Line No."; Rec."BCR Assembly Line No.") { ApplicationArea = All; Editable = false; }
            field("BCR PR No."; Rec."BCR PR No.") { ApplicationArea = All; Editable = false; }
            field("BCR Q. Needed"; Rec."BCR Q. Needed") { ApplicationArea = All; Editable = false; }
        }
    }
}
