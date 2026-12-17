page 60516 "BCR Manufacturing Readiness"
{
    PageType = List;
    SourceTable = "BCR Mfg Readiness Buffer";
    SourceTableTemporary = true;
    Caption = 'Manufacturing Readiness';
    ApplicationArea = All;
    Editable = false;
    InsertAllowed = false;
    DeleteAllowed = false;
    ModifyAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(Lines)
            {
                field("Line No."; Rec."Line No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the line number of the component on the assembly order.';
                    StyleExpr = 'Subordinate';
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the component item required for the assembly order.';
                    StyleExpr = 'Subordinate';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the component item.';
                    StyleExpr = 'Subordinate';
                }
                field("BCR Supply Method"; Rec."BCR Supply Method")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how the component is supplied for the assembly order, such as Transfer, Purchase, Existing Stock, or Bulk Assembly.';
                    StyleExpr = 'Subordinate';
                }
                field("BCR Component Type"; Rec."BCR Component Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Component Type of the component item.';
                    StyleExpr = 'Subordinate';
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the location where the component must be available for manufacturing.';
                    StyleExpr = 'Subordinate';
                }
                field("Required Qty."; Rec."Required Qty.")
                {
                    ApplicationArea = All;
                    DecimalPlaces = 0 : 5;
                    ToolTip = 'Specifies the quantity of the component required to complete the assembly order.';
                    StyleExpr = 'Strong';
                }
                field("Ready Qty."; Rec."Ready Qty.")
                {
                    ApplicationArea = All;
                    DecimalPlaces = 0 : 5;
                    StyleExpr = ReadyQtyStyle;
                    ToolTip = 'Specifies the quantity currently considered ready for manufacturing based on the component supply method and availability.';
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                    StyleExpr = StatusStyle;
                    ToolTip = 'Specifies whether sufficient quantity of the component is available to meet the assembly requirement.';
                }
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        if Rec."Fully Ready" then begin
            StatusStyle := 'Favorable';
            ReadyQtyStyle := 'Favorable';
        end else begin
            StatusStyle := 'Unfavorable';
            ReadyQtyStyle := 'Unfavorable';
        end;
    end;
    var
        StatusStyle: Text;
        ReadyQtyStyle: Text;
    procedure SetReadinessLines(var TempReadinessBuffer: Record "BCR Mfg Readiness Buffer" temporary)
    begin
        Rec.Reset();
        Rec.DeleteAll();
        TempReadinessBuffer.Reset();
        if TempReadinessBuffer.FindSet() then
            repeat
                Rec := TempReadinessBuffer;
                Rec.Insert();
            until TempReadinessBuffer.Next() = 0;
    end;
}
