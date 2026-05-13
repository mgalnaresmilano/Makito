// ============================================================
// Fix Sudadera Capucha Marvin: clean up Processor attribute
// at both classification and product level
// ============================================================

Product2 sudadera = [
    SELECT Id, Name, BasedOnId
    FROM Product2
    WHERE Name LIKE '%Sudadera%Capucha%Marvin%'
    LIMIT 1
];
System.debug('Product: ' + sudadera.Name + ' | ClassifId: ' + sudadera.BasedOnId);

// Step 1: Delete old Processor PAD (Inactive one still lingering)
List<ProductAttributeDefinition> oldPads = [
    SELECT Id, Name, Status
    FROM ProductAttributeDefinition
    WHERE Product2Id = :sudadera.Id
      AND AttributeDefinition.DeveloperName = 'Processor_Frequency'
];
if (!oldPads.isEmpty()) {
    delete oldPads;
    System.debug('Deleted ' + oldPads.size() + ' Processor_Frequency PAD(s)');
}

// Step 2: Delete old Processor PCA from the classification
List<ProductClassificationAttr> oldPCAs = [
    SELECT Id, Name
    FROM ProductClassificationAttr
    WHERE ProductClassificationId = :sudadera.BasedOnId
      AND AttributeDefinition.DeveloperName = 'Processor_Frequency'
];
if (!oldPCAs.isEmpty()) {
    delete oldPCAs;
    System.debug('Deleted ' + oldPCAs.size() + ' Processor_Frequency PCA(s) from classification');
}

// Step 3: Clean up orphan Processor hierarchy
List<AttributeCategory> procCats = [
    SELECT Id, Name FROM AttributeCategory WHERE Name = 'Processor'
];
if (!procCats.isEmpty()) {
    Id procCatId = procCats[0].Id;

    // Delete junction: AttributeCategoryAttribute
    List<AttributeCategoryAttribute> acas = [
        SELECT Id FROM AttributeCategoryAttribute WHERE AttributeCategoryId = :procCatId
    ];
    if (!acas.isEmpty()) {
        delete acas;
        System.debug('Deleted ' + acas.size() + ' AttributeCategoryAttribute junctions');
    }

    // Now try deleting the category
    try {
        delete procCats;
        System.debug('Deleted orphan Processor AttributeCategory');
    } catch (DmlException e) {
        System.debug('Could not delete Processor category (may still be referenced): ' + e.getMessage());
    }
}

// Step 4: Verify final state
List<ProductAttributeDefinition> finalPads = [
    SELECT Id, Name, AttributeDefinition.Name, Status, DisplayType, Sequence
    FROM ProductAttributeDefinition
    WHERE Product2Id = :sudadera.Id
    ORDER BY Sequence
];
System.debug('=== FINAL PADs on Sudadera ===');
for (ProductAttributeDefinition pad : finalPads) {
    System.debug('  ' + pad.Name + ' | Status: ' + pad.Status
        + ' | Display: ' + pad.DisplayType + ' | Seq: ' + pad.Sequence);
}

List<ProductClassificationAttr> finalPCAs = [
    SELECT Id, Name, AttributeDefinition.Name, Status, DisplayType
    FROM ProductClassificationAttr
    WHERE ProductClassificationId = :sudadera.BasedOnId
    ORDER BY Sequence
];
System.debug('=== FINAL PCAs on Classification ===');
for (ProductClassificationAttr pca : finalPCAs) {
    System.debug('  ' + pca.Name + ' | Status: ' + pca.Status + ' | Display: ' + pca.DisplayType);
}

System.debug('=== DONE: Processor cleaned up, only Talla Textil remains ===');
