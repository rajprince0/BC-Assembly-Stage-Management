page 60510 "BCR Assembly Order Lines"
{
    ApplicationArea = All;
    Caption = 'Assembly Order Lines';
    PageType = List;
    SourceTable = "Assembly Line";
    UsageCategory = Lists;
    DeleteAllowed = false;
    InsertAllowed = false;
    editable = false;
    SourceTableView = sorting("Document Type", "Document No.", "Line No.") where("Document Type" = const(Order), "BCR Component Type" = filter('<>BULK&<>LABOUR'));
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Document Type"; Rec."Document Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of the document.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of the document.';
                }
                field("Assembly Order Item No."; Rec."BCR Main Item No.")
                {
                    ApplicationArea = All;
                    Caption = 'Assembly Order Item No.';
                    ToolTip = 'Specifies the value of the Assembly Order Item No. field.', Comment = '%';
                }
                field("BCR Assembly Order Description"; Rec."BCR Assembly Order Description")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Assembly Order Description field.', Comment = '%';
                }
                field("BCR Assembly Order Quantity"; Rec."BCR Assembly Order Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Shows the quantity of the assembly order.';
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the location from which you want to post consumption of the assembly component.';
                }
                field("BCR Component Type"; Rec."BCR Component Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the Component Type field.', Comment = '%';
                }
                field("Starting Date"; Rec."BCR Start Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the starting date of the assembly component.';
                }
                field("No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the number of the involved entry or record, according to the specified number series.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the description of the assembly component.';
                }
                field("BCR Stock on Hand"; Rec."BCR Stock on Hand")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies for the SKU, the same as the field does on the item card.';
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how each unit of the item or resource is measured, such as in pieces or hours. By default, the value in the Base Unit of Measure field on the item or resource card is inserted.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how many units of the assembly component are expected to be consumed.';
                }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(UpdateComponentTypeBulk)
            {
                ApplicationArea = All;
                Caption = 'Update Component Type Bulk';
                Image = UpdateDescription;
                trigger OnAction()
                var
                    AssemblyLineRec: Record "Assembly Line";
                    AssemblyHeaderRec: Record "Assembly Header";
                    ItemRec: Record Item;
                    UpdatedCount: Integer;
                begin
                    CurrPage.SetSelectionFilter(AssemblyLineRec);
                    if AssemblyLineRec.FindSet(true) then begin
                        repeat
                            if ItemRec.Get(AssemblyLineRec."No.") then begin
                                AssemblyLineRec.Validate("BCR Component Type", ItemRec."BCR Component Type");
                            end;
                            if AssemblyHeaderRec.Get(AssemblyLineRec."Document Type", AssemblyLineRec."Document No.") then begin
                                AssemblyLineRec.Validate("BCR Start Date", AssemblyHeaderRec."Starting Date");
                            end;
                            AssemblyLineRec.Modify(true);
                            UpdatedCount += 1;
                        until AssemblyLineRec.Next() = 0;
                        Message('%1 assembly line(s) updated successfully.', UpdatedCount);
                    end else
                        Message('No assembly lines selected.');
                end;
            }
        }
    }
    trigger OnOpenPage()
    begin
    end;
    trigger OnAfterGetCurrRecord()
    begin
    end;
}
