// Step 0: Get CustomField IDs via Tooling API (BEFORE any DML)
HttpRequest req = new HttpRequest();
req.setEndpoint(URL.getOrgDomainUrl().toExternalForm() + 
    '/services/data/v66.0/tooling/query/?q=' + 
    EncodingUtil.urlEncode('SELECT Id, DeveloperName FROM CustomField WHERE TableEnumOrId = \'ProductAttribute\'', 'UTF-8'));
req.setMethod('GET');
req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
HttpResponse res = new Http().send(req);
Map<String, Object> body = (Map<String, Object>)JSON.deserializeUntyped(res.getBody());
List<Object> records = (List<Object>)body.get('records');

Map<String, String> fieldIds = new Map<String, String>();
for (Object r : records) {
    Map<String, Object> rec = (Map<String, Object>)r;
    fieldIds.put((String)rec.get('DeveloperName'), (String)rec.get('Id'));
}
System.debug('Found field IDs: ' + fieldIds);

// Step 1: Clean up old data
List<ProductAttributeSetItem> oldItems = [SELECT Id FROM ProductAttributeSetItem];
if (!oldItems.isEmpty()) delete oldItems;

List<ProductAttributeSetProduct> oldLinks = [SELECT Id FROM ProductAttributeSetProduct];
if (!oldLinks.isEmpty()) delete oldLinks;

List<ProductAttributeSet> oldSets = [SELECT Id FROM ProductAttributeSet];
if (!oldSets.isEmpty()) {
    delete oldSets;
    System.debug('Cleaned up old attribute sets');
}

// Step 2: Create 4 ProductAttributeSet groups
ProductAttributeSet pasPersonalizacion = new ProductAttributeSet(
    DeveloperName = 'Personalizacion_Branding',
    MasterLabel = 'Personalización y Branding',
    Description = 'Opciones de marcaje, color corporativo y posición del logo'
);
ProductAttributeSet pasTallas = new ProductAttributeSet(
    DeveloperName = 'Tallas_Destinatarios',
    MasterLabel = 'Tallas y Destinatarios',
    Description = 'Tallaje textil y perfil del destinatario del pack'
);
ProductAttributeSet pasEmbalaje = new ProductAttributeSet(
    DeveloperName = 'Embalaje_Presentacion',
    MasterLabel = 'Embalaje y Presentación',
    Description = 'Tipo de caja, tarjeta de bienvenida y mensaje personalizado'
);
ProductAttributeSet pasEntrega = new ProductAttributeSet(
    DeveloperName = 'Entrega',
    MasterLabel = 'Entrega',
    Description = 'Urgencia y tipo de entrega (bulk o individual)'
);

insert new List<ProductAttributeSet>{ pasPersonalizacion, pasTallas, pasEmbalaje, pasEntrega };
System.debug('Created 4 ProductAttributeSets');

// Step 3: Create ProductAttributeSetItems
List<ProductAttributeSetItem> items = new List<ProductAttributeSetItem>();

items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasPersonalizacion.Id, Field=fieldIds.get('TecnicaMarcaje'), Sequence=1, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasPersonalizacion.Id, Field=fieldIds.get('ColorCorporativo'), Sequence=2, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasPersonalizacion.Id, Field=fieldIds.get('PosicionLogo'), Sequence=3, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasPersonalizacion.Id, Field=fieldIds.get('NumColoresMarcaje'), Sequence=4, IsGroupedBy=false));

items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasTallas.Id, Field=fieldIds.get('TallaTextil'), Sequence=1, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasTallas.Id, Field=fieldIds.get('PerfilDestinatario'), Sequence=2, IsGroupedBy=false));

items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasEmbalaje.Id, Field=fieldIds.get('TipoCaja'), Sequence=1, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasEmbalaje.Id, Field=fieldIds.get('IncluyeTarjeta'), Sequence=2, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasEmbalaje.Id, Field=fieldIds.get('MensajeTarjeta'), Sequence=3, IsGroupedBy=false));

items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasEntrega.Id, Field=fieldIds.get('Urgencia'), Sequence=1, IsGroupedBy=false));
items.add(new ProductAttributeSetItem(ProductAttributeSetId=pasEntrega.Id, Field=fieldIds.get('EntregaIndividual'), Sequence=2, IsGroupedBy=false));

insert items;
System.debug('Created ' + items.size() + ' ProductAttributeSetItems');

// Step 4: Link sets to Pack Bienvenida Corporativa
Id packId = [SELECT Id FROM Product2 WHERE ProductCode = 'PACK-BIENVENIDA' LIMIT 1].Id;

insert new List<ProductAttributeSetProduct>{
    new ProductAttributeSetProduct(ProductAttributeSetId=pasPersonalizacion.Id, ProductId=packId),
    new ProductAttributeSetProduct(ProductAttributeSetId=pasTallas.Id, ProductId=packId),
    new ProductAttributeSetProduct(ProductAttributeSetId=pasEmbalaje.Id, ProductId=packId),
    new ProductAttributeSetProduct(ProductAttributeSetId=pasEntrega.Id, ProductId=packId)
};
System.debug('DONE - 4 attribute sets linked to Pack Bienvenida Corporativa');
