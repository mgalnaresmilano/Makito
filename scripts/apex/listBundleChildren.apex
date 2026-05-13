// List all child products of Pack Bienvenida Corporativa

Product2 pack = [
    SELECT Id, Name FROM Product2
    WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1
];
System.debug('=== BUNDLE: ' + pack.Name + ' ===');

List<ProductRelatedComponent> children = [
    SELECT Id, ChildProductId, ChildProduct.Name, ChildProduct.ProductCode,
           ChildProduct.BasedOnId, ChildProduct.ProductClass,
           ChildProduct.Description
    FROM ProductRelatedComponent
    WHERE ParentProductId = :pack.Id
    ORDER BY ChildProduct.Name
];

System.debug('Found ' + children.size() + ' child products:');
for (ProductRelatedComponent prc : children) {
    System.debug('  - ' + prc.ChildProduct.Name
        + ' | Code: ' + prc.ChildProduct.ProductCode
        + ' | Class: ' + prc.ChildProduct.ProductClass
        + ' | BasedOnId: ' + prc.ChildProduct.BasedOnId
        + ' | Desc: ' + prc.ChildProduct.Description);
}

// Also check existing PADs for each child
Set<Id> childIds = new Set<Id>();
for (ProductRelatedComponent prc : children) {
    childIds.add(prc.ChildProductId);
}

List<ProductAttributeDefinition> existingPads = [
    SELECT Id, Name, Product2Id, Product2.Name,
           AttributeDefinition.Name, AttributeDefinition.DeveloperName,
           AttributeCategory.Name, Status, DisplayType, Sequence
    FROM ProductAttributeDefinition
    WHERE Product2Id IN :childIds
    ORDER BY Product2.Name, Sequence
];

System.debug('=== EXISTING PADs ===');
for (ProductAttributeDefinition pad : existingPads) {
    System.debug('  ' + pad.Product2.Name + ' -> ' + pad.Name
        + ' (' + pad.AttributeDefinition.DeveloperName + ')'
        + ' | Cat: ' + pad.AttributeCategory.Name
        + ' | Status: ' + pad.Status);
}

// Check existing PCAs per classification
Set<Id> classifIds = new Set<Id>();
for (ProductRelatedComponent prc : children) {
    if (prc.ChildProduct.BasedOnId != null) classifIds.add(prc.ChildProduct.BasedOnId);
}

List<ProductClassificationAttr> existingPCAs = [
    SELECT Id, Name, ProductClassificationId, ProductClassification.Name,
           AttributeDefinition.Name, AttributeDefinition.DeveloperName,
           AttributeCategory.Name, Status
    FROM ProductClassificationAttr
    WHERE ProductClassificationId IN :classifIds
    ORDER BY ProductClassification.Name
];

System.debug('=== EXISTING PCAs per Classification ===');
for (ProductClassificationAttr pca : existingPCAs) {
    System.debug('  Classif: ' + pca.ProductClassification.Name
        + ' -> ' + pca.Name + ' (' + pca.AttributeDefinition.DeveloperName + ')'
        + ' | Cat: ' + pca.AttributeCategory.Name
        + ' | Status: ' + pca.Status);
}

// List all existing AttributeDefinitions (custom MK ones)
List<AttributeDefinition> allDefs = [
    SELECT Id, Name, DeveloperName, DataType, Label, PicklistId
    FROM AttributeDefinition
    WHERE DeveloperName LIKE '%_MK'
    ORDER BY Name
];
System.debug('=== EXISTING AttributeDefinitions (_MK) ===');
for (AttributeDefinition ad : allDefs) {
    System.debug('  ' + ad.Name + ' (' + ad.DeveloperName + ') | Type: ' + ad.DataType);
}

System.debug('=== DONE ===');
