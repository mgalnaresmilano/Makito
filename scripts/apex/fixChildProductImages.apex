// Fix DisplayUrl images for all child products of Pack Bienvenida Corporativa
// Using high-quality Unsplash images that match each product type

Product2 pack = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];
Set<Id> childIds = new Set<Id>();
for (ProductRelatedComponent r : [
    SELECT ChildProductId FROM ProductRelatedComponent WHERE ParentProductId = :pack.Id
]) {
    childIds.add(r.ChildProductId);
}

List<Product2> children = [
    SELECT Id, Name, ProductCode, DisplayUrl FROM Product2 WHERE Id IN :childIds
];

Map<String, String> imageMap = new Map<String, String>{
    // TEXTIL
    '20503' => 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=400&h=400&fit=crop',   // Sudadera Capucha Marvin → hoodie negro
    '20501' => 'https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=400&h=400&fit=crop', // Camiseta Tecnic Markus → camiseta blanca
    '20502' => 'https://images.unsplash.com/photo-1625910513413-5fc421e0e627?w=400&h=400&fit=crop', // Polo Cerler → polo shirt
    '20504' => 'https://images.unsplash.com/photo-1588850561407-ed78c334e67a?w=400&h=400&fit=crop', // Gorra Holger → gorra/cap

    // BOLSAS
    '21985' => 'https://images.unsplash.com/photo-1544816155-12df9643f363?w=400&h=400&fit=crop',    // Bolsa Oryan → tote bag algodón
    '22126' => 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&h=400&fit=crop',    // Bolsa Saco Widar → drawstring bag
    '22026' => 'https://images.unsplash.com/photo-1591561954557-26941169b49e?w=400&h=400&fit=crop', // Bolsa Heleta → shopping bag
    '21944' => 'https://images.unsplash.com/photo-1597633425046-08f5110420b5?w=400&h=400&fit=crop', // Bolsa Todar → bolsa grande

    // MOCHILAS
    '22081' => 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=400&h=400&fit=crop',    // Mochila Donic → mochila negra
    '22080' => 'https://images.unsplash.com/photo-1581605405669-fcdf81165b4e?w=400&h=400&fit=crop', // Mochila Lanwich → mochila

    // GAFAS DE SOL
    '20468' => 'https://images.unsplash.com/photo-1572635196237-14b3f281503f?w=400&h=400&fit=crop', // Gafas Sol Bunner → gafas de sol
    '20467' => 'https://images.unsplash.com/photo-1511499767150-a48a237f0083?w=400&h=400&fit=crop', // Gafas Sol Saimon → gafas de sol estilo

    // BOLÍGRAFO
    '22205' => 'https://images.unsplash.com/photo-1585336261022-680e295ce3fe?w=400&h=400&fit=crop'  // Bolígrafo Senar → bolígrafo
};

Integer updated = 0;
for (Product2 p : children) {
    if (imageMap.containsKey(p.ProductCode)) {
        String newUrl = imageMap.get(p.ProductCode);
        if (newUrl != p.DisplayUrl) {
            p.DisplayUrl = newUrl;
            updated++;
            System.debug('Updated: ' + p.Name + ' -> ' + newUrl);
        }
    }
}

if (updated > 0) {
    update children;
}

System.debug('=== Updated ' + updated + ' product images ===');
