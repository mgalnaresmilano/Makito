Product2 pack = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];

List<ProductRelatedComponent> rels = [
    SELECT Id, ChildProduct.Name, ProductComponentGroupId, ProductComponentGroup.Name,
           ProductComponentGroup.Sequence
    FROM ProductRelatedComponent
    WHERE ParentProductId = :pack.Id
    ORDER BY ProductComponentGroup.Sequence, ChildProduct.Name
];

String currentGroup = '';
for (ProductRelatedComponent r : rels) {
    String grpName = r.ProductComponentGroup != null ? r.ProductComponentGroup.Name : '(sin grupo)';
    if (grpName != currentGroup) {
        currentGroup = grpName;
        Id grpId = r.ProductComponentGroupId;
        Integer grpSeq = r.ProductComponentGroup != null ? r.ProductComponentGroup.Sequence : null;
        System.debug('');
        System.debug('=== ' + grpName + ' (Seq: ' + grpSeq + ' | Id: ' + grpId + ') ===');
    }
    System.debug('    - ' + r.ChildProduct.Name);
}
