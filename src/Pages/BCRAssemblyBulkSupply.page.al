page 60512 "BCR Assembly Bulk Supply"
{
    PageType = List;
    SourceTable = "BCR Assembly Bulk Supply";
    Caption = 'Assembly Bulk Supply';
    InsertAllowed = false;
    ModifyAllowed = false;
    DeleteAllowed = false;
    layout
    {
        area(Content)
        {
            repeater(General)
            {
                field("Posted Assembly Order No."; Rec."Posted Assembly Order No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Posted Assembly Order No.on the assembly bulk supply.';
                }
                field("Posted Assembly Item No."; Rec."Posted Assembly Item No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Posted Assembly Item No.on the assembly bulk supply.';
                }
                field("Location Code"; Rec."Location Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Location Code on the assembly bulk supply.';
                }
                field("Unit of Measure Code"; Rec."Unit of Measure Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the UOM on the assembly bulk supply.';
                }
                field("Posted Quantity"; Rec."Posted Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Posted Quantity on the assembly bulk supply.';
                }
                field("Allocated Quantity"; Rec."Allocated Quantity")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the Allocated Quantity on the assembly bulk supply.';
                }
            }
        }
    }
    actions
    {
        area(navigation)
        {
            group("Process")
            {
                action(RemoveAllocation)
                {
                    Caption = 'Remove Allocation';
                    ApplicationArea = All;
                    Image = Delete;
                    Promoted = true;
                    PromotedCategory = Process;
                    trigger OnAction()
                    var
                        AssemblyLine: Record "Assembly Line";
                        StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    begin
                        if not Confirm('Remove the allocation from posted assembly order %1?', false, Rec."Posted Assembly Order No.") then
                            exit;
                        StageMgt.RemoveBulkSupplyAllocation(Rec."Parent Document Type", Rec."Parent Assembly Order No.", Rec."Parent Assembly Line No.", Rec."Posted Assembly Order No.");
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }
}
