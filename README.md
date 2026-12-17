# BCR Assembly Stage Management

Version 2 source for sandbox review. These projects have new app identities. Use a fresh sandbox. Do not upgrade a production installation or install the combined project alongside the individual ones. The two standalone reports each include the same setup objects. Use the combined project for both reports together.

## Build and verification

Open the folder containing app.json in VS Code. The baseline assumes BC 26 and AL runtime 15. Match the target sandbox, download symbols, compile and run the included AL test codeunits in a sandbox test runner. Review existing object IDs and licensing before distribution. Static checks covered object IDs, custom names, block balance and report field mappings. Compilation, AL tests and posting scenarios are pending.
    
## Assembly setup and acceptance checks

1. In a new test company install the app and check Assembly Component Types for BULK, LABOUR, ASSAY, RELEASE FOR SUPPLY and MATERIAL. Grant the assembly permission set and give setup staff BCR Type Setup. New custom codes follow the general material path. Supply rules for the four special codes are fixed.
2. Assign component types on the Item Card before creating an assembly order. Enter PR Code on the order. This is an optional internal reference. It does not create a purchase requisition. Q. Needed snapshots Quantity to Consume when a supply line is created.
3. Open a purchase order for LABOUR or a transfer order for MATERIAL. Use Select Assembly Components. Cancel once and confirm that no lines were created. Select two positive quantities and confirm. Check order links, PR, variant and unit. A transfer to the wrong location must fail. Try another order and verify that no previous selection carries over.
4. Receive 4 of 10 units and inspect the readiness page. The line should remain incomplete. Receive the other 6 and check posted links and stage. Repeat with transfer shipment and receipt. Test existing stock, warehouse picks and deleting an unposted supply order.
5. Allocate 6 and 4 units from two posted bulk orders. Reject excess quantities, remove one allocation and verify that readiness falls. Attempt posting while incomplete, then complete all lines and try again. Check the posted assembly lines.
6. Use matching units on supply and assembly documents. Test split receipts, variants, simultaneous edits and partial assembly posting separately. Readiness is a workflow indicator, not an inventory reservation.

The original enums and stage code were adapted. Component master data, selection, PR, quantity snapshot and propagation handlers are independent implementations. AL test codeunit 60715 covers defaults and an allocation limit.

## Included objects

| Type | ID | Name |
|---|---|---|
| codeunit | 60715 | BCR Assembly Checks |
| codeunit | 60503 | BCR Assembly Event Subscriber |
| codeunit | 60521 | BCR Assembly Stage Mgt. |
| codeunit | 60710 | BCR Seed Component Types |
| codeunit | 60711 | BCR Supply Posting Links |
| enum | 60502 | BCR Assembly Stage |
| enum | 60503 | BCR Component Supply Method |
| pageextension | 60564 | BCRAssemblyOrderExt |
| pageextension | 60563 | BCRAssemblyOrderSubformExt |
| pageextension | 60565 | BCRAssemblyOrdersExt |
| pageextension | 60700 | BCR Item Supply |
| pageextension | 60567 | BCRPostAssemblyOrdrSubfrmExt |
| pageextension | 60705 | BCR Purchase Supply |
| pageextension | 60706 | BCR Transfer Supply |
| pageextension | 60712 | BCR Purchase Links |
| pageextension | 60713 | BCR Transfer Links |
| page | 60512 | BCR Assembly Bulk Supply |
| page | 60511 | BCR Assembly Line List |
| page | 60510 | BCR Assembly Order Lines |
| page | 60516 | BCR Manufacturing Readiness |
| page | 60710 | BCR Component Types |
| permissionset | 60711 | BCR Type Setup |
| permissionset | 60900 | BCR ASM 60900 |
| tableextension | 60546 | BCRAssemblyHdrExt |
| tableextension | 60541 | BCRAssemblyLineExt |
| tableextension | 60700 | BCR Item Supply |
| tableextension | 60705 | BCR Link Purch. Rcpt. Line |
| tableextension | 60704 | BCR Link Purchase Line |
| tableextension | 60701 | BCR Link Trans Line |
| tableextension | 60703 | BCR Link Trans Receipt Line |
| tableextension | 60702 | BCR Link Trans Shipment Line |
| tableextension | 60545 | BCRPostAssemblyLineExt |
| table | 60502 | BCR Assembly Bulk Supply |
| table | 60551 | BCR Mfg Readiness Buffer |
| table | 60710 | BCR Component Type |
