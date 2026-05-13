// Verify all child product attributes after setup
Product2 pack = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];
List<ProductRelatedComponent> rels = [
    SELECT ChildProductId, ChildProduct.Name
    FROM ProductRelatedComponent WHERE ParentProductId = :pack.Id ORDER BY ChildProduct.Name
];
Set<Id> childIds = new Set<Id>();
for (ProductRelatedComponent r : rels) childIds.add(r.ChildProductId);

List<ProductAttributeDefinition> allPads = [
    SELECT Product2.Name, Name, AttributeDefinition.DeveloperName,
           AttributeCategory.Name, Status, DisplayType, Sequence
    FROM ProductAttributeDefinition
    WHERE Product2Id IN :childIds
    ORDER BY Product2.Name, Sequence
];

String currentProduct = '';
for (ProductAttributeDefinition pad : allPads) {
    if (pad.Product2.Name != currentProduct) {
        currentProduct = pad.Product2.Name;
        System.debug('');
        System.debug('>> ' + currentProduct);
    }
    System.debug('   ' + pad.Sequence + '. ' + pad.Name
        + ' (' + pad.AttributeDefinition.DeveloperName + ')'
        + ' | Tab: ' + pad.AttributeCategory.Name
        + ' | Display: ' + pad.DisplayType
        + ' | Status: ' + pad.Status);
}
System.debug('');
System.debug('Total PADs: ' + allPads.size());
