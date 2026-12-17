pageextension 60706 "BCR Transfer Supply" extends "Transfer Order"
{
    actions
    {
        addlast(Processing)
        {
            action(BCRSelectComponents)
            {
                ApplicationArea = All;
                Caption = 'Select Assembly Components';
                ToolTip = 'Selects assembly lines to supply from this order.';
                trigger OnAction()
                var
                    StageMgt: Codeunit "BCR Assembly Stage Mgt.";
                    Lines: Page "BCR Assembly Line List";
                    Component: Record "Assembly Line";
                begin
                    Rec.TestField("No.");
                    CurrPage.SaveRecord();
                    Component.SetRange("Document Type", Component."Document Type"::Order);
                    Component.SetRange(Type, Component.Type::Item);
                    Component.SetFilter("Quantity to Consume", '>0');
                    Component.SetRange("BCR Transfer Order No.", '');
                    Component.SetRange("BCR Purch. Order No.", '');
                    Lines.SetTableView(Component);
                    Lines.LookupMode(true);
                    if Lines.RunModal() <> Action::LookupOK then
                        exit;
                    Lines.GetSelected(Component);
                    if not Confirm('Create supply lines for %1 selected component(s) on %2?', false, Component.Count(), Rec."No.") then
                        exit;
                    StageMgt.CreateTOfromMultipleAO(Rec, Component);
                    CurrPage.Update(false);
                end;
            }
        }
    }
}
