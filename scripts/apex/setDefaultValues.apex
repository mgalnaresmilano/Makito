// ============================================================
// Set default values on ALL ProductAttributeDefinitions
// for child products of Pack Bienvenida Corporativa
// ============================================================

Product2 pack = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];
Set<Id> childIds = new Set<Id>();
for (ProductRelatedComponent r : [
    SELECT ChildProductId FROM ProductRelatedComponent WHERE ParentProductId = :pack.Id
]) {
    childIds.add(r.ChildProductId);
}

List<ProductAttributeDefinition> pads = [
    SELECT Id, Name, Product2.Name, AttributeDefinition.DeveloperName, DefaultValue
    FROM ProductAttributeDefinition
    WHERE Product2Id IN :childIds
    ORDER BY Product2.Name, Sequence
];

Map<String, String> defaults = new Map<String, String>{
    'Talla_Textil_MK'    => 'M',
    'Color_Producto_MK'  => 'Negro',
    'Tamano_MK'          => 'Mediano',
    'Capacidad_MK'       => '20L',
    'Tipo_Lente_MK'      => 'Polarizada',
    'Tipo_Tinta_MK'      => 'Azul'
};

List<ProductAttributeDefinition> toUpdate = new List<ProductAttributeDefinition>();
for (ProductAttributeDefinition pad : pads) {
    String devName = pad.AttributeDefinition.DeveloperName;
    if (defaults.containsKey(devName)) {
        pad.DefaultValue = defaults.get(devName);
        toUpdate.add(pad);
        System.debug(pad.Product2.Name + ' -> ' + pad.Name + ' = ' + pad.DefaultValue);
    }
}

update toUpdate;
System.debug('=== Updated ' + toUpdate.size() + ' PADs with default values ===');
