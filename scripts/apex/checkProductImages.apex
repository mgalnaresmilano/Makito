Product2 pack = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];

List<ProductRelatedComponent> rels = [
    SELECT ChildProductId, ChildProduct.Name, ChildProduct.ProductCode,
           ChildProduct.DisplayUrl, ChildProduct.Description,
           ProductComponentGroup.Name
    FROM ProductRelatedComponent
    WHERE ParentProductId = :pack.Id
    ORDER BY ProductComponentGroup.Sequence, ChildProduct.Name
];

for (ProductRelatedComponent r : rels) {
    System.debug(r.ProductComponentGroup.Name + ' | ' + r.ChildProduct.Name
        + ' (Code: ' + r.ChildProduct.ProductCode + ')'
        + ' | URL: ' + r.ChildProduct.DisplayUrl);
}
