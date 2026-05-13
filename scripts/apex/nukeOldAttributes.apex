// ============================================================
// Remove ALL traces of old demo attributes:
// HDD_Storage, NIC_Type, Processor_Frequency
// Full cascade: PADs -> PCAs -> ACA junctions -> Categories ->
//               AttrDefs -> PicklistValues -> Picklists
// ============================================================

List<String> badDevNames = new List<String>{'HDD_Storage', 'NIC_Type', 'Processor_Frequency'};

// Step 1: Find the bad AttributeDefinitions
List<AttributeDefinition> badDefs = [
    SELECT Id, Name, DeveloperName, PicklistId
    FROM AttributeDefinition
    WHERE DeveloperName IN :badDevNames
];
System.debug('Found ' + badDefs.size() + ' bad AttributeDefinitions:');
Set<Id> badDefIds = new Set<Id>();
Set<Id> badPicklistIds = new Set<Id>();
for (AttributeDefinition ad : badDefs) {
    System.debug('  ' + ad.DeveloperName + ' (Picklist: ' + ad.PicklistId + ')');
    badDefIds.add(ad.Id);
    if (ad.PicklistId != null) badPicklistIds.add(ad.PicklistId);
}

// Step 2: Delete ALL ProductAttributeDefinitions referencing them (any product, anywhere)
List<ProductAttributeDefinition> allBadPads = [
    SELECT Id, Name, Product2.Name FROM ProductAttributeDefinition
    WHERE AttributeDefinitionId IN :badDefIds
];
if (!allBadPads.isEmpty()) {
    for (ProductAttributeDefinition p : allBadPads) System.debug('  Deleting PAD: ' + p.Product2.Name + ' -> ' + p.Name);
    delete allBadPads;
    System.debug('Deleted ' + allBadPads.size() + ' PADs');
}

// Step 3: Delete ALL ProductClassificationAttrs referencing them
List<ProductClassificationAttr> allBadPCAs = [
    SELECT Id, Name, ProductClassification.Name FROM ProductClassificationAttr
    WHERE AttributeDefinitionId IN :badDefIds
];
if (!allBadPCAs.isEmpty()) {
    for (ProductClassificationAttr p : allBadPCAs) System.debug('  Deleting PCA: ' + p.ProductClassification.Name + ' -> ' + p.Name);
    delete allBadPCAs;
    System.debug('Deleted ' + allBadPCAs.size() + ' PCAs');
}

// Step 4: Delete AttributeCategoryAttribute junctions
List<AttributeCategoryAttribute> badACAs = [
    SELECT Id, AttributeCategory.Name FROM AttributeCategoryAttribute
    WHERE AttributeDefinitionId IN :badDefIds
];
Set<Id> orphanCatIds = new Set<Id>();
if (!badACAs.isEmpty()) {
    for (AttributeCategoryAttribute a : badACAs) orphanCatIds.add(a.AttributeCategoryId);
    delete badACAs;
    System.debug('Deleted ' + badACAs.size() + ' AttributeCategoryAttribute junctions');
}

// Step 5: Delete orphan categories (Hard Drive, Network Adapter, Processor)
if (!orphanCatIds.isEmpty()) {
    // Only delete if no other junctions reference them
    for (Id catId : orphanCatIds) {
        List<AttributeCategoryAttribute> remaining = [
            SELECT Id FROM AttributeCategoryAttribute WHERE AttributeCategoryId = :catId LIMIT 1
        ];
        if (remaining.isEmpty()) {
            try {
                delete [SELECT Id FROM AttributeCategory WHERE Id = :catId];
                System.debug('Deleted orphan category: ' + catId);
            } catch(DmlException e) {
                System.debug('Could not delete category ' + catId + ': ' + e.getMessage());
            }
        }
    }
}

// Step 6: Delete the AttributeDefinitions themselves
if (!badDefs.isEmpty()) {
    delete badDefs;
    System.debug('Deleted ' + badDefs.size() + ' AttributeDefinitions');
}

// Step 7: Delete PicklistValues and Picklists
if (!badPicklistIds.isEmpty()) {
    List<AttributePicklistValue> badVals = [
        SELECT Id FROM AttributePicklistValue WHERE PicklistId IN :badPicklistIds
    ];
    if (!badVals.isEmpty()) {
        delete badVals;
        System.debug('Deleted ' + badVals.size() + ' AttributePicklistValues');
    }
    List<AttributePicklist> badPLs = [
        SELECT Id, Name FROM AttributePicklist WHERE Id IN :badPicklistIds
    ];
    if (!badPLs.isEmpty()) {
        delete badPLs;
        System.debug('Deleted ' + badPLs.size() + ' AttributePicklists');
    }
}

// Step 8: Final verification - should find NOTHING
List<AttributeDefinition> check = [
    SELECT Id, DeveloperName FROM AttributeDefinition WHERE DeveloperName IN :badDevNames
];
System.debug('=== VERIFICATION: remaining bad defs = ' + check.size() + ' (should be 0) ===');
System.debug('=== DONE: All old demo attributes completely removed ===');
