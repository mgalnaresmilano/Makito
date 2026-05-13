List<Product2> prods = [SELECT Id, Name, ProductCode FROM Product2 WHERE ProductCode IN ('20504','20502')];
for (Product2 p : prods) {
    if (p.ProductCode == '20504') {
        p.DisplayUrl = 'https://images.unsplash.com/photo-1575428652377-a2d80e2277fc?w=400&h=400&fit=crop';
        System.debug('Gorra Holger -> cap image (working URL)');
    }
    if (p.ProductCode == '20502') {
        p.DisplayUrl = 'https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=400&h=400&fit=crop';
        System.debug('Polo Cerler -> polo shirt image (working URL)');
    }
}
update prods;
System.debug('Done - 2 images updated');
