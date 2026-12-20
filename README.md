# Assembly Stage Management

![Business Central](https://img.shields.io/badge/Dynamics_365-Business_Central-0078D4)
![AL](https://img.shields.io/badge/Language-AL-00897B)
![Version](https://img.shields.io/badge/BC-26.0+-blue)
![Runtime](https://img.shields.io/badge/Runtime-15.0-green)

Track which components are still missing from an assembly order and follow the purchase, transfer or bulk assembly documents supplying them.

## Build and installation

[Application manifest](app.json) · [AL source](src) · [Report an issue](https://github.com/rajprince0/BC-Assembly-Stage-Management/issues)

1. Open the folder containing `app.json` in VS Code with the AL Language extension. The manifest targets Business Central 26.0 and AL runtime 15.0.
2. Configure your local sandbox connection, run **AL: Download Symbols** and build with **Ctrl+Shift+B**. Keep tenant details, credentials and generated packages out of Git.
3. Check for conflicting object and field IDs before publishing to an isolated sandbox. Assign the required permissions and use sample data.

## Business scenario

An order needs ten units of packaging and a batch of bulk material. Four packaging units have arrived. The planner needs to see the six outstanding units and the bulk allocation before releasing work to the floor.

## Set up the workflow

1. In a new test company, check **Assembly Component Types** for BULK, LABOUR, ASSAY, RELEASE FOR SUPPLY and MATERIAL. Give setup staff the **BCR Type Setup** permission set and assign the assembly permissions to planners.
2. Assign component types on the **Item Card** before creating an assembly order. Custom types follow the material path.
3. Create the assembly order. The optional **PR Code** is an internal reference only. It does not create a purchase requisition.
4. Use **Select Assembly Components** on a purchase or transfer order. Match the destination, variant and unit of measure. **Q. Needed** captures the quantity to consume when the supply line is created.

## Follow material readiness

| Supply method | Example check |
| --- | --- |
| Purchase | Link a LABOUR component and follow partial purchase receipts. |
| Transfer | Link MATERIAL and distinguish a posted shipment from a posted receipt. |
| Existing stock | Check availability and warehouse picks at the assembly location. |
| Bulk assembly | Allocate output from posted assemblies and check the remaining requirement. |

The stage field shows progress from **Under Planning** through intermediate supply stages to **Ready for Manufacturing**. Readiness is a workflow indicator. It does not reserve inventory.

## Sandbox checks

- Receive 4 of 10 units, inspect readiness, then receive the remaining 6. Check the posted document links.
- Allocate 6 and 4 units from two bulk orders. Try allocating an extra unit, then remove one allocation and check readiness again.
- Try posting before and after completing all requirements. Verify the posted assembly lines.
- Run **BCR Assembly Checks** in an AL test runner for defaults and the allocation limit. Test partial posting and simultaneous edits separately.

## Author and resources

**Rajesh Gan** · Microsoft Certified Trainer (MCT)  
[Business Central with Raj](https://businesscentralwithraj.com/) · [More AL projects](https://github.com/rajprince0?tab=repositories) · [Business Central documentation](https://learn.microsoft.com/dynamics365/business-central/)

This educational sample requires validation against your Business Central version, installed extensions and business rules. The checks above are suggested tests, not a record of completed testing.
