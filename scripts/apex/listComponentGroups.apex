// List all ProductRelatedComponent groups for Pack Bienvenida Corporativa

Product2 pack = [SELECT Id, Name FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];
System.debug('=== BUNDLE: ' + pack.Name + ' ===');

List<ProductRelatedComponent> rels = [
    SELECT Id, ChildProductId, ChildProduct.Name, ParentProductId,
           ProductRelationshipTypeId, ProductRelationshipType.Name,
           Name, Sequence
    FROM ProductRelatedComponent
    WHERE ParentProductId = :pack.Id
    ORDER BY Sequence, Name
];

// Check if there are component groups
List<ProductComponentGroup> groups = [
    SELECT Id, Name, Sequence, ProductId
    FROM ProductComponentGroup
    WHERE ProductId = :pack.Id
    ORDER BY Sequence
];

System.debug('=== COMPONENT GROUPS ===');
for (ProductComponentGroup g : groups) {
    System.debug('  Group: ' + g.Name + ' | Seq: ' + g.Sequence
        + ' | Id: ' + g.Id);
}

// Check ProductRelatedComponent details
System.debug('=== RELATED COMPONENTS ===');
for (ProductRelatedComponent r : rels) {
    System.debug('  ' + r.Name + ' -> ' + r.ChildProduct.Name
        + ' | RelType: ' + r.ProductRelationshipType.Name
        + ' | Seq: ' + r.Sequence);
}
