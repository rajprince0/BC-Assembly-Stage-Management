pageextension 60564 BCRAssemblyOrderExt extends "Assembly Order"
{
    layout
    {
        addbefore(Status)
        {
            field("BCR PR Code"; Rec."BCR PR Code") { ApplicationArea = All; }
            field("BCR Assembly Stage"; Rec."BCR Assembly Stage")
            {
                ApplicationArea = All;
                Editable = false;
                StyleExpr = AssemblyStageStyle;
            }
        }
    }
    actions
    {
        addafter(Category_Report)
        {
            group(Category_Stage)
            {
                Caption = 'Stage Process', Comment = 'Generated from the PromotedActionCategories property.';
                actionref(UpdateComponentTypes_Promoted; UpdateComponentTypes)
                {
                }
                actionref(UpdateComponentUnitCost_Promoted; UpdateComponentUnitCost)
                {
                }
                actionref(CheckManufacturingReadiness_Promoted; CheckManufacturingReadiness)
                {
                }
                actionref(UpdateAssemblyStage_Promoted; UpdateAssemblyStage)
                {
                }
                actionref(updateSupplyMethod_Promoted; updateSupplyMethod)
                {
                }
            }
        }
        addafter("F&unctions")
        {
            group(Stageprocess)
            {
                Caption = 'Stage Process';
                Image = "Action";
                action(UpdateComponentTypes)
                {
                    Caption = 'Update Component Types';
                    ApplicationArea = All;
                    Image = RefreshLines;
                    trigger OnAction()
                    var
                        AssemblyLine: Record "Assembly Line";
                        Item: Record Item;
                        UpdatedCount: Integer;
                    begin
                        CurrPage.SaveRecord();
                        AssemblyLine.Reset();
                        AssemblyLine.SetRange("Document Type", Rec."Document Type");
                        AssemblyLine.SetRange("Document No.", Rec."No.");
                        AssemblyLine.SetRange(Type, AssemblyLine.Type::Item);
                        AssemblyLine.SetRange("BCR Component Type", '');
                        if AssemblyLine.FindSet(true) then
                            repeat
                                if Item.Get(AssemblyLine."No.") then
                                    if Format(Item."BCR Component Type").Trim() <> '' then begin
                                        AssemblyLine."BCR Component Type" := Item."BCR Component Type";
                                        case UpperCase(Format(Item."BCR Component Type").Trim()) of
                                            'LABOUR', 'ASSAY', 'RELEASE FOR SUPPLY':
                                                AssemblyLine."BCR Supply Method" := AssemblyLine."BCR Supply Method"::Purchase;
                                            'BULK':
                                                AssemblyLine."BCR Supply Method" := AssemblyLine."BCR Supply Method"::"Bulk Assembly";
                                        end;
                                        AssemblyLine.Modify(true);
                                        UpdatedCount += 1;
                                    end;
                            until AssemblyLine.Next() = 0;
                        CurrPage.Update(false);
                        Message('%1 assembly line(s) were updated.', UpdatedCount);
                    end;
                }
                action(UpdateComponentUnitCost)
                {
                    ApplicationArea = Assembly;
                    Caption = 'Update Component Unit Cost';
                    Image = UpdateUnitCost;
                    ToolTip = 'Updates the unit cost and cost amount of the existing assembly component lines without refreshing or replacing the assembly BOM lines.';
                    trigger OnAction()
                    begin
                        UpdateComponentUnitCosts();
                    end;
                }
                action(UpdateSupplyMethod)
                {
                    Caption = 'Update Supply Method';
                    ApplicationArea = All;
                    Image = Refresh;
                    ToolTip = 'Updates the supply method of existing assembly component lines based on their component type and existing supply documents.';
                    trigger OnAction()
                    var
                        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    begin
                        CurrPage.SaveRecord();
                        StageMgt.UpdateSupplyMethod(Rec);
                        Rec.Get(Rec."Document Type", Rec."No.");
                        CurrPage.Update(false);
                    end;
                }
                action(CheckManufacturingReadiness)
                {
                    Caption = 'Check Manufacturing Readiness';
                    ApplicationArea = All;
                    Image = ViewDetails;
                    trigger OnAction()
                    var
                        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    begin
                        CurrPage.SaveRecord();
                        StageMgt.ShowManufacturingReadiness(Rec);
                    end;
                }
                action(UpdateAssemblyStage)
                {
                    Caption = 'Update Assembly Stage';
                    ApplicationArea = All;
                    Image = Refresh;
                    trigger OnAction()
                    var
                        AssemblyHeader: Record "Assembly Header";
                        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    begin
                        CurrPage.SaveRecord();
                        AssemblyHeader.Get(Rec."Document Type", Rec."No.");
                        StageMgt.UpdateHeaderStage(AssemblyHeader);
                        Rec.Get(Rec."Document Type", Rec."No.");
                        CurrPage.Update(false);
                        Message('Assembly stage updated as %1.', Rec."BCR Assembly Stage");
                    end;
                }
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
    local procedure UpdateComponentUnitCosts()
    var
        AssemblyLine: Record "Assembly Line";
        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
        UpdatedLineCount: Integer;
        UpdateComponentCostsQst: Label 'Do you want to update the unit cost of all existing component lines?';
        ComponentCostsUpdatedMsg: Label 'Unit cost was updated on %1 assembly line(s).', Comment = '%1 = Number of updated assembly lines';
    begin
        StageMgt.CheckComponentCostUpdateAllowed(Rec);
        if not Confirm(UpdateComponentCostsQst, false) then
            exit;
        AssemblyLine.SetRange("Document Type", Rec."Document Type");
        AssemblyLine.SetRange("Document No.", Rec."No.");
        AssemblyLine.SetFilter(Type, '%1|%2', AssemblyLine.Type::Item, AssemblyLine.Type::Resource);
        if AssemblyLine.FindSet(true) then
            repeat
                if StageMgt.UpdateAssemblyLineCost(AssemblyLine) then
                    UpdatedLineCount += 1;
            until AssemblyLine.Next() = 0;
        Rec.UpdateUnitCost();
        CurrPage.Update(false);
        Message(ComponentCostsUpdatedMsg, UpdatedLineCount);
    end;
}
