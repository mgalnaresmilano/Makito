Id stdPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;

List<PricebookEntry> pbes = [
    SELECT Product2.Name, Product2.ProductCode, Product2.Description,
           Product2.ProductClass, UnitPrice, ProductSellingModel.SellingModelType
    FROM PricebookEntry
    WHERE Pricebook2Id = :stdPB AND IsActive = true
      AND Product2.IsActive = true
      AND (ProductSellingModelId = null OR ProductSellingModel.SellingModelType = 'OneTime')
    ORDER BY Product2.Name
];

System.debug('=== Products with OneTime pricing (' + pbes.size() + ') ===');
for (PricebookEntry pbe : pbes) {
    System.debug(pbe.Product2.Name + ' (' + pbe.Product2.ProductCode + ')'
        + ' | ' + pbe.UnitPrice + '€'
        + ' | Class: ' + pbe.Product2.ProductClass);
}
