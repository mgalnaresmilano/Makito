// Diagnose all attribute-related records for Sudadera Capucha Marvin

Product2 sudadera = [
    SELECT Id, Name, ProductClass, BasedOnId
    FROM Product2
    WHERE Name LIKE '%Sudadera%Capucha%Marvin%'
    LIMIT 1
];
System.debug('=== PRODUCT ===');
System.debug('Name: ' + sudadera.Name);
System.debug('ProductClass: ' + sudadera.ProductClass);
System.debug('BasedOnId (Classification): ' + sudadera.BasedOnId);

// ProductClassification details
if (sudadera.BasedOnId != null) {
    ProductClassification pc = [
        SELECT Id, Name FROM ProductClassification
        WHERE Id = :sudadera.BasedOnId LIMIT 1
    ];
    System.debug('=== PRODUCT CLASSIFICATION ===');
    System.debug('Name: ' + pc.Name);
}

// All ProductClassificationAttr on this classification
System.debug('=== ProductClassificationAttr (on classification) ===');
List<ProductClassificationAttr> pcas = [
    SELECT Id, Name, AttributeDefinitionId, AttributeDefinition.Name,
           AttributeDefinition.DeveloperName, AttributeCategoryId,
           AttributeCategory.Name, Status, Sequence, DisplayType
    FROM ProductClassificationAttr
    WHERE ProductClassificationId = :sudadera.BasedOnId
    ORDER BY Sequence
];
for (ProductClassificationAttr pca : pcas) {
    System.debug('  PCA: ' + pca.Name
        + ' | AttrDef: ' + pca.AttributeDefinition.Name
        + ' (' + pca.AttributeDefinition.DeveloperName + ')'
        + ' | Category: ' + pca.AttributeCategory.Name
        + ' | Status: ' + pca.Status
        + ' | Display: ' + pca.DisplayType
        + ' | Seq: ' + pca.Sequence
        + ' | Id: ' + pca.Id);
}

// All ProductAttributeDefinition on this product
System.debug('=== ProductAttributeDefinition (on product) ===');
List<ProductAttributeDefinition> pads = [
    SELECT Id, Name, AttributeDefinitionId, AttributeDefinition.Name,
           AttributeDefinition.DeveloperName, AttributeCategoryId,
           AttributeCategory.Name, Status, Sequence, DisplayType,
           ProductClassificationAttributeId, Product2Id
    FROM ProductAttributeDefinition
    WHERE Product2Id = :sudadera.Id
    ORDER BY Sequence
];
for (ProductAttributeDefinition pad : pads) {
    System.debug('  PAD: ' + pad.Name
        + ' | AttrDef: ' + pad.AttributeDefinition.Name
        + ' (' + pad.AttributeDefinition.DeveloperName + ')'
        + ' | Category: ' + (pad.AttributeCategory != null ? pad.AttributeCategory.Name : 'null')
        + ' | Status: ' + pad.Status
        + ' | Display: ' + pad.DisplayType
        + ' | Seq: ' + pad.Sequence
        + ' | PCA Id: ' + pad.ProductClassificationAttributeId
        + ' | Id: ' + pad.Id);
}

// Check what the parent bundle looks like (Pack Bienvenida)
System.debug('=== BUNDLE CONTEXT ===');
List<ProductRelationshipType> prts = [
    SELECT Id, Name FROM ProductRelationshipType LIMIT 5
];
for (ProductRelationshipType prt : prts) {
    System.debug('  RelType: ' + prt.Name + ' (' + prt.Id + ')');
}

// Check if Sudadera is a component via ProductRelatedComponent
List<ProductRelatedComponent> prcs = [
    SELECT Id, ChildProductId, ChildProduct.Name, ParentProductId, ParentProduct.Name
    FROM ProductRelatedComponent
    WHERE ChildProductId = :sudadera.Id
    LIMIT 5
];
for (ProductRelatedComponent prc : prcs) {
    System.debug('  Parent: ' + prc.ParentProduct.Name + ' | Child: ' + prc.ChildProduct.Name);
}

System.debug('=== DIAGNOSIS COMPLETE ===');
