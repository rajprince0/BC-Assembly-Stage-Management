pageextension 60700 "BCR Item Supply" extends "Item Card"
{
    layout
    {
        addlast(content)
        {
            field("BCR Component Type"; Rec."BCR Component Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Component Type used by the sample.';
            }
        }
    }
}
