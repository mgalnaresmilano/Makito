// ============================================================
// Setup configurator attributes for ALL child products of
// Pack Bienvenida Corporativa
// ============================================================

// ---- STEP 0: Get all child products ----
Product2 pack = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1];
List<ProductRelatedComponent> rels = [
    SELECT ChildProductId, ChildProduct.Name, ChildProduct.BasedOnId
    FROM ProductRelatedComponent WHERE ParentProductId = :pack.Id
];
Map<String, Product2> childMap = new Map<String, Product2>();
Set<Id> childIds = new Set<Id>();
for (ProductRelatedComponent r : rels) {
    childMap.put(r.ChildProduct.Name, new Product2(Id = r.ChildProductId, Name = r.ChildProduct.Name, BasedOnId = r.ChildProduct.BasedOnId));
    childIds.add(r.ChildProductId);
}
System.debug('Found ' + childMap.size() + ' child products');

// ---- STEP 1: Clean up ALL wrong PADs (except Sudadera's Talla Textil) ----
List<ProductAttributeDefinition> badPads = [
    SELECT Id, Name, Product2.Name FROM ProductAttributeDefinition
    WHERE Product2Id IN :childIds
      AND AttributeDefinition.DeveloperName != 'Talla_Textil_MK'
];
if (!badPads.isEmpty()) {
    for (ProductAttributeDefinition bp : badPads) System.debug('Deleting PAD: ' + bp.Product2.Name + ' -> ' + bp.Name);
    delete badPads;
}

// ---- STEP 2: Skip PCA/category cleanup (referenced by other products outside bundle) ----
System.debug('Cleanup done - bad PADs removed from bundle children');

// ---- STEP 3: Assign classification to products with null BasedOnId ----
Id classifBotella = Id.valueOf('11BJ60000004LVNMA2');
List<Product2> toUpdate = new List<Product2>();
for (String name : new List<String>{'Bolsa Oryan', 'Bolsa Saco Widar', 'Mochila Donic'}) {
    Product2 p = childMap.get(name);
    if (p != null && p.BasedOnId == null) {
        toUpdate.add(new Product2(Id = p.Id, BasedOnId = classifBotella));
        p.BasedOnId = classifBotella;
    }
}
if (!toUpdate.isEmpty()) {
    update toUpdate;
    System.debug('Assigned classification to ' + toUpdate.size() + ' products');
}

// ---- STEP 4: Create new AttributePicklists ----
AttributePicklist plColor = new AttributePicklist(
    Name='Color Producto', Code='PL-MK-COLOR', DataType='Text', Status='Active');
AttributePicklist plTamano = new AttributePicklist(
    Name='Tamaño', Code='PL-MK-TAMANO', DataType='Text', Status='Active');
AttributePicklist plCapacidad = new AttributePicklist(
    Name='Capacidad', Code='PL-MK-CAPACIDAD', DataType='Text', Status='Active');
AttributePicklist plLente = new AttributePicklist(
    Name='Tipo de Lente', Code='PL-MK-TIPOLENTE', DataType='Text', Status='Active');
AttributePicklist plTinta = new AttributePicklist(
    Name='Tipo de Tinta', Code='PL-MK-TINTA', DataType='Text', Status='Active');

insert new List<AttributePicklist>{ plColor, plTamano, plCapacidad, plLente, plTinta };

// ---- STEP 5: Create AttributePicklistValues ----
List<AttributePicklistValue> vals = new List<AttributePicklistValue>();

Integer seq;
// Color Producto
seq = 0;
for (String v : new List<String>{'Blanco','Negro','Azul marino','Rojo','Gris','Verde'}) {
    seq++;
    vals.add(new AttributePicklistValue(PicklistId=plColor.Id, Name=v, Code='C'+seq,
        Value=v, IsDefault=(seq==1), Sequence=seq, Status='Active'));
}
// Tamaño
seq = 0;
for (String v : new List<String>{'Pequeño','Mediano','Grande'}) {
    seq++;
    vals.add(new AttributePicklistValue(PicklistId=plTamano.Id, Name=v, Code='T'+seq,
        Value=v, IsDefault=(seq==2), Sequence=seq, Status='Active'));
}
// Capacidad
seq = 0;
for (String v : new List<String>{'15L','20L','25L','30L'}) {
    seq++;
    vals.add(new AttributePicklistValue(PicklistId=plCapacidad.Id, Name=v, Code='CAP'+seq,
        Value=v, IsDefault=(seq==2), Sequence=seq, Status='Active'));
}
// Tipo de Lente
seq = 0;
for (String v : new List<String>{'Espejada','Polarizada','Degradada','Ahumada'}) {
    seq++;
    vals.add(new AttributePicklistValue(PicklistId=plLente.Id, Name=v, Code='L'+seq,
        Value=v, IsDefault=(seq==2), Sequence=seq, Status='Active'));
}
// Tipo de Tinta
seq = 0;
for (String v : new List<String>{'Azul','Negro','Rojo'}) {
    seq++;
    vals.add(new AttributePicklistValue(PicklistId=plTinta.Id, Name=v, Code='TI'+seq,
        Value=v, IsDefault=(seq==1), Sequence=seq, Status='Active'));
}
insert vals;
System.debug('Created ' + vals.size() + ' picklist values');

// ---- STEP 6: Create AttributeDefinitions ----
AttributeDefinition adColor = new AttributeDefinition(
    Name='Color Producto', DeveloperName='Color_Producto_MK', Code='ATTR-MK-COLOR2',
    DataType='Picklist', Label='Color', PicklistId=plColor.Id, IsActive=true, IsRequired=false);
AttributeDefinition adTamano = new AttributeDefinition(
    Name='Tamaño', DeveloperName='Tamano_MK', Code='ATTR-MK-TAMANO',
    DataType='Picklist', Label='Tamaño', PicklistId=plTamano.Id, IsActive=true, IsRequired=false);
AttributeDefinition adCapacidad = new AttributeDefinition(
    Name='Capacidad', DeveloperName='Capacidad_MK', Code='ATTR-MK-CAPACIDAD',
    DataType='Picklist', Label='Capacidad', PicklistId=plCapacidad.Id, IsActive=true, IsRequired=false);
AttributeDefinition adLente = new AttributeDefinition(
    Name='Tipo de Lente', DeveloperName='Tipo_Lente_MK', Code='ATTR-MK-TIPOLENTE',
    DataType='Picklist', Label='Tipo de Lente', PicklistId=plLente.Id, IsActive=true, IsRequired=false);
AttributeDefinition adTinta = new AttributeDefinition(
    Name='Tipo de Tinta', DeveloperName='Tipo_Tinta_MK', Code='ATTR-MK-TINTA',
    DataType='Picklist', Label='Tipo de Tinta', PicklistId=plTinta.Id, IsActive=true, IsRequired=false);

insert new List<AttributeDefinition>{ adColor, adTamano, adCapacidad, adLente, adTinta };
System.debug('Created 5 AttributeDefinitions');

// ---- STEP 7: Create AttributeCategory + junctions ----
AttributeCategory catAspecto = new AttributeCategory(
    Name='Aspecto y Acabados', Code='AC-MK-ASPECTO');
insert catAspecto;

List<AttributeCategoryAttribute> acas = new List<AttributeCategoryAttribute>();
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catAspecto.Id, AttributeDefinitionId=adColor.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catAspecto.Id, AttributeDefinitionId=adTamano.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catAspecto.Id, AttributeDefinitionId=adCapacidad.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catAspecto.Id, AttributeDefinitionId=adLente.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catAspecto.Id, AttributeDefinitionId=adTinta.Id));
insert acas;

// Get existing Talla definition and Tallas category
AttributeDefinition adTalla = [SELECT Id FROM AttributeDefinition WHERE DeveloperName = 'Talla_Textil_MK' LIMIT 1];
AttributeCategory catTallas = [SELECT Id FROM AttributeCategory WHERE Code = 'AC-MK-TALLAS' LIMIT 1];

// ---- STEP 8: Create PCAs per classification ----
Id classifEscritura = Id.valueOf('11BJ60000004LVGMA2');  // Textil
Id classifAudio = Id.valueOf('11BJ60000004LVIMA2');      // Gafas
// classifBotella already defined above                  // Bags/Pens/Backpacks

List<ProductClassificationAttr> pcas = new List<ProductClassificationAttr>();

// "Artículo Escritura" (Textil): already has Talla_Textil PCA, add Color
pcas.add(new ProductClassificationAttr(Name='Color Producto', ProductClassificationId=classifEscritura,
    AttributeDefinitionId=adColor.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=2, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));

// "Artículo Audio" (Gafas): Color + Tipo Lente
pcas.add(new ProductClassificationAttr(Name='Color', ProductClassificationId=classifAudio,
    AttributeDefinitionId=adColor.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=1, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcas.add(new ProductClassificationAttr(Name='Tipo de Lente', ProductClassificationId=classifAudio,
    AttributeDefinitionId=adLente.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=2, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));

// "Botella" (Bags/Backpacks/Pen): Color + Tamaño + Capacidad + Tipo Tinta
pcas.add(new ProductClassificationAttr(Name='Color', ProductClassificationId=classifBotella,
    AttributeDefinitionId=adColor.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=1, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcas.add(new ProductClassificationAttr(Name='Tamaño', ProductClassificationId=classifBotella,
    AttributeDefinitionId=adTamano.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=2, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcas.add(new ProductClassificationAttr(Name='Capacidad', ProductClassificationId=classifBotella,
    AttributeDefinitionId=adCapacidad.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=3, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcas.add(new ProductClassificationAttr(Name='Tipo de Tinta', ProductClassificationId=classifBotella,
    AttributeDefinitionId=adTinta.Id, AttributeCategoryId=catAspecto.Id,
    Status='Active', Sequence=4, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));

insert pcas;
System.debug('Created ' + pcas.size() + ' ProductClassificationAttrs');

// Build PCA lookup: classificationId + devName -> PCA Id
Map<String, Id> pcaMap = new Map<String, Id>();
for (ProductClassificationAttr pca : pcas) {
    pcaMap.put(pca.ProductClassificationId + ':' + pca.AttributeDefinitionId, pca.Id);
}
// Also get existing Talla PCA on Escritura
ProductClassificationAttr tallaPCA = [SELECT Id FROM ProductClassificationAttr
    WHERE ProductClassificationId = :classifEscritura AND AttributeDefinitionId = :adTalla.Id LIMIT 1];
pcaMap.put(classifEscritura + ':' + adTalla.Id, tallaPCA.Id);

// ---- STEP 9: Create PADs for each product ----
List<ProductAttributeDefinition> pads = new List<ProductAttributeDefinition>();

// Helper: creates a PAD
// Textil group: Talla + Color
for (String name : new List<String>{'Camiseta Tecnic Markus', 'Polo Cerler', 'Gorra Holger'}) {
    Product2 p = childMap.get(name);
    pads.add(new ProductAttributeDefinition(Name='Talla Textil', Product2Id=p.Id,
        AttributeDefinitionId=adTalla.Id, ProductClassificationAttributeId=pcaMap.get(p.BasedOnId+':'+adTalla.Id),
        AttributeCategoryId=catTallas.Id, Status='Active', Sequence=1, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
    pads.add(new ProductAttributeDefinition(Name='Color', Product2Id=p.Id,
        AttributeDefinitionId=adColor.Id, ProductClassificationAttributeId=pcaMap.get(p.BasedOnId+':'+adColor.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=2, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
}

// Sudadera: already has Talla, just add Color
Product2 sudadera = childMap.get('Sudadera Capucha Marvin');
pads.add(new ProductAttributeDefinition(Name='Color', Product2Id=sudadera.Id,
    AttributeDefinitionId=adColor.Id, ProductClassificationAttributeId=pcaMap.get(sudadera.BasedOnId+':'+adColor.Id),
    AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=2, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));

// Bolsas: Color + Tamaño
for (String name : new List<String>{'Bolsa Heleta', 'Bolsa Oryan', 'Bolsa Saco Widar', 'Bolsa Todar'}) {
    Product2 p = childMap.get(name);
    Id cId = p.BasedOnId != null ? p.BasedOnId : classifBotella;
    pads.add(new ProductAttributeDefinition(Name='Color', Product2Id=p.Id,
        AttributeDefinitionId=adColor.Id, ProductClassificationAttributeId=pcaMap.get(classifBotella+':'+adColor.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=1, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
    pads.add(new ProductAttributeDefinition(Name='Tamaño', Product2Id=p.Id,
        AttributeDefinitionId=adTamano.Id, ProductClassificationAttributeId=pcaMap.get(classifBotella+':'+adTamano.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=2, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
}

// Mochilas: Color + Capacidad
for (String name : new List<String>{'Mochila Donic', 'Mochila Lanwich'}) {
    Product2 p = childMap.get(name);
    pads.add(new ProductAttributeDefinition(Name='Color', Product2Id=p.Id,
        AttributeDefinitionId=adColor.Id, ProductClassificationAttributeId=pcaMap.get(classifBotella+':'+adColor.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=1, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
    pads.add(new ProductAttributeDefinition(Name='Capacidad', Product2Id=p.Id,
        AttributeDefinitionId=adCapacidad.Id, ProductClassificationAttributeId=pcaMap.get(classifBotella+':'+adCapacidad.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=2, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
}

// Gafas: Color + Tipo Lente
for (String name : new List<String>{'Gafas Sol Bunner', 'Gafas Sol Saimon'}) {
    Product2 p = childMap.get(name);
    pads.add(new ProductAttributeDefinition(Name='Color', Product2Id=p.Id,
        AttributeDefinitionId=adColor.Id, ProductClassificationAttributeId=pcaMap.get(classifAudio+':'+adColor.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=1, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
    pads.add(new ProductAttributeDefinition(Name='Tipo de Lente', Product2Id=p.Id,
        AttributeDefinitionId=adLente.Id, ProductClassificationAttributeId=pcaMap.get(classifAudio+':'+adLente.Id),
        AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=2, DisplayType='ComboBox',
        IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
}

// Bolígrafo: Color + Tipo Tinta
Product2 boli = childMap.get('Bolígrafo Senar');
pads.add(new ProductAttributeDefinition(Name='Color', Product2Id=boli.Id,
    AttributeDefinitionId=adColor.Id, ProductClassificationAttributeId=pcaMap.get(classifBotella+':'+adColor.Id),
    AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=1, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pads.add(new ProductAttributeDefinition(Name='Tipo de Tinta', Product2Id=boli.Id,
    AttributeDefinitionId=adTinta.Id, ProductClassificationAttributeId=pcaMap.get(classifBotella+':'+adTinta.Id),
    AttributeCategoryId=catAspecto.Id, Status='Active', Sequence=2, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));

insert pads;
System.debug('Created ' + pads.size() + ' ProductAttributeDefinitions');
System.debug('=== ALL DONE: ' + childMap.size() + ' products configured with meaningful attributes ===');
