permissionset 60900 "BCR ASM 60900"
{
    Assignable = true;
    Permissions = table "BCR Component Type" = X,
                  tabledata "BCR Component Type" = R,
                  page "BCR Component Types" = X,
                  codeunit "BCR Supply Posting Links" = X,
                  codeunit "BCR Assembly Event Subscriber" = X,
                  codeunit "BCR Assembly Stage Mgt." = X,
                  page "BCR Assembly Bulk Supply" = X,
                  page "BCR Assembly Line List" = X,
                  page "BCR Assembly Order Lines" = X,
                  page "BCR Manufacturing Readiness" = X,
                  table "BCR Assembly Bulk Supply" = X,
                  table "BCR Mfg Readiness Buffer" = X,
                  tabledata "BCR Assembly Bulk Supply" = RIMD,
                  tabledata "BCR Mfg Readiness Buffer" = RIMD;
}
