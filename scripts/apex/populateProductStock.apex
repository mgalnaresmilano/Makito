Map<String, Integer> stockByProduct = new Map<String, Integer>{
    'Cargador Inalámbrico Vardar' => 8200,
    'Auriculares Bluetooth Kasyus' => 3400,
    'Cordón Portamóvil Fery' => 12500,
    'Lanyard Coller' => 9800,
    'Polo Cerler' => 4600,
    'Camiseta Tecnic Markus' => 7300,
    'Gorra Holger' => 1200,
    'Sudadera Capucha Marvin' => 850,
    'Botella Isotérmica Xharly' => 5100,
    'Vaso Isotérmico Transil' => 6800,
    'Mochila Sammie' => 2900,
    'Bolígrafo Negin' => 14200
};

List<Product2> prods = [SELECT Id, Name, Existencias__c FROM Product2 WHERE Name IN :stockByProduct.keySet()];
for (Product2 p : prods) {
    p.Existencias__c = stockByProduct.get(p.Name);
}
update prods;

System.debug('=== Stock actualizado en ' + prods.size() + ' productos ===');
for (Product2 p : prods) {
    System.debug(p.Name + ' → ' + p.Existencias__c + ' uds.');
}
