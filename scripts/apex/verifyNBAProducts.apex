Id stdPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;

List<String> allProducts = new List<String>{
    'Cargador Inalámbrico Vardar', 'Auriculares Bluetooth Kasyus',
    'Cordón Portamóvil Fery', 'Lanyard Coller',
    'Polo Cerler', 'Camiseta Tecnic Markus',
    'Gorra Holger', 'Sudadera Capucha Marvin',
    'Botella Isotérmica Xharly', 'Vaso Isotérmico Transil',
    'Mochila Sammie', 'Bolígrafo Negin'
};

System.debug('=== Verifying NBA Products ===');
for (String pName : allProducts) {
    List<Product2> prods = [SELECT Id, Name, IsActive FROM Product2 WHERE Name = :pName LIMIT 1];
    if (prods.isEmpty()) {
        System.debug('MISSING: ' + pName);
        continue;
    }
    Product2 p = prods[0];
    List<PricebookEntry> pbes = [
        SELECT Id, UnitPrice, ProductSellingModel.SellingModelType
        FROM PricebookEntry
        WHERE Pricebook2Id = :stdPB AND Product2Id = :p.Id AND IsActive = true
        LIMIT 1
    ];
    if (pbes.isEmpty()) {
        System.debug('NO PBE: ' + pName + ' (Product exists but no pricebook entry)');
    } else {
        PricebookEntry pbe = pbes[0];
        String model = pbe.ProductSellingModel?.SellingModelType;
        System.debug('OK: ' + pName + ' | ' + pbe.UnitPrice + '€ | Model: ' + model);
    }
}
