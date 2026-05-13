// ============================================================
// Create configurator attributes for Pack Bienvenida Corporativa
// Objects: AttributePicklist -> AttributePicklistValue -> 
//          AttributeDefinition -> AttributeCategory ->
//          AttributeCategoryAttribute -> ProductClassificationAttr ->
//          ProductAttributeDefinition
// ============================================================

Id packId = '01tJ6000001yxLrIAI';
Id classifId = '11BJ60000004LVLMA2'; // Servicio Serigrafía (BasedOnId del pack)

// --- Step 1: Create AttributePicklists ---
AttributePicklist plTecnica = new AttributePicklist(
    Name='Técnica de Marcaje', Code='PL-MK-TECNICA', DataType='Text', Status='Active');
AttributePicklist plPosicion = new AttributePicklist(
    Name='Posición del Logo', Code='PL-MK-POSLOGO', DataType='Text', Status='Active');
AttributePicklist plTalla = new AttributePicklist(
    Name='Talla Textil', Code='PL-MK-TALLA', DataType='Text', Status='Active');
AttributePicklist plPerfil = new AttributePicklist(
    Name='Perfil Destinatario', Code='PL-MK-PERFIL', DataType='Text', Status='Active');
AttributePicklist plCaja = new AttributePicklist(
    Name='Tipo de Caja', Code='PL-MK-CAJA', DataType='Text', Status='Active');
AttributePicklist plUrgencia = new AttributePicklist(
    Name='Urgencia de Entrega', Code='PL-MK-URGENCIA', DataType='Text', Status='Active');

insert new List<AttributePicklist>{ plTecnica, plPosicion, plTalla, plPerfil, plCaja, plUrgencia };
System.debug('Created 6 AttributePicklists');

// --- Step 2: Create AttributePicklistValues ---
List<AttributePicklistValue> vals = new List<AttributePicklistValue>();

// Técnica de Marcaje
vals.add(new AttributePicklistValue(PicklistId=plTecnica.Id, Name='Serigrafía', Code='SERIG', Value='Serigrafía', IsDefault=true, Sequence=1, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTecnica.Id, Name='Bordado', Code='BORD', Value='Bordado', IsDefault=false, Sequence=2, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTecnica.Id, Name='Tampografía', Code='TAMPO', Value='Tampografía', IsDefault=false, Sequence=3, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTecnica.Id, Name='Grabado láser', Code='LASER', Value='Grabado láser', IsDefault=false, Sequence=4, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTecnica.Id, Name='Sublimación', Code='SUBLI', Value='Sublimación', IsDefault=false, Sequence=5, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTecnica.Id, Name='Sin personalización', Code='NOPERSO', Value='Sin personalización', IsDefault=false, Sequence=6, Status='Active'));

// Posición del Logo
vals.add(new AttributePicklistValue(PicklistId=plPosicion.Id, Name='Frontal', Code='FRONT', Value='Frontal', IsDefault=true, Sequence=1, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPosicion.Id, Name='Pecho izquierdo', Code='PECHO', Value='Pecho izquierdo', IsDefault=false, Sequence=2, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPosicion.Id, Name='Espalda', Code='ESPALDA', Value='Espalda', IsDefault=false, Sequence=3, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPosicion.Id, Name='Lateral', Code='LATERAL', Value='Lateral', IsDefault=false, Sequence=4, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPosicion.Id, Name='Ambos lados', Code='AMBOS', Value='Ambos lados', IsDefault=false, Sequence=5, Status='Active'));

// Talla Textil
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='XS', Code='XS', Value='XS', IsDefault=false, Sequence=1, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='S', Code='S', Value='S', IsDefault=false, Sequence=2, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='M', Code='M', Value='M', IsDefault=true, Sequence=3, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='L', Code='L', Value='L', IsDefault=false, Sequence=4, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='XL', Code='XL', Value='XL', IsDefault=false, Sequence=5, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='XXL', Code='XXL', Value='XXL', IsDefault=false, Sequence=6, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plTalla.Id, Name='Tallaje mixto', Code='MIXTO', Value='Tallaje mixto', IsDefault=false, Sequence=7, Status='Active'));

// Perfil Destinatario
vals.add(new AttributePicklistValue(PicklistId=plPerfil.Id, Name='Nuevo empleado', Code='NUEV', Value='Nuevo empleado', IsDefault=true, Sequence=1, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPerfil.Id, Name='Cliente VIP', Code='VIP', Value='Cliente VIP', IsDefault=false, Sequence=2, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPerfil.Id, Name='Asistente evento', Code='EVENTO', Value='Asistente evento', IsDefault=false, Sequence=3, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plPerfil.Id, Name='Partner / Distribuidor', Code='PARTNER', Value='Partner / Distribuidor', IsDefault=false, Sequence=4, Status='Active'));

// Tipo de Caja
vals.add(new AttributePicklistValue(PicklistId=plCaja.Id, Name='Sin caja especial', Code='NOCAJA', Value='Sin caja especial', IsDefault=true, Sequence=1, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plCaja.Id, Name='Caja kraft reciclada', Code='KRAFT', Value='Caja kraft reciclada', IsDefault=false, Sequence=2, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plCaja.Id, Name='Caja premium con lazo', Code='PREMIUM', Value='Caja premium con lazo', IsDefault=false, Sequence=3, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plCaja.Id, Name='Caja VIP foam troquelado', Code='VIPFOAM', Value='Caja VIP foam troquelado', IsDefault=false, Sequence=4, Status='Active'));

// Urgencia de Entrega
vals.add(new AttributePicklistValue(PicklistId=plUrgencia.Id, Name='Estándar (15 días)', Code='STD', Value='Estándar (15 días)', IsDefault=true, Sequence=1, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plUrgencia.Id, Name='Express (7 días)', Code='EXP', Value='Express (7 días)', IsDefault=false, Sequence=2, Status='Active'));
vals.add(new AttributePicklistValue(PicklistId=plUrgencia.Id, Name='Urgente (3 días)', Code='URG', Value='Urgente (3 días)', IsDefault=false, Sequence=3, Status='Active'));

insert vals;
System.debug('Created ' + vals.size() + ' AttributePicklistValues');

// --- Step 3: Create AttributeDefinitions ---
AttributeDefinition adTecnica = new AttributeDefinition(
    Name='Técnica de Marcaje', DeveloperName='Tecnica_Marcaje_MK', Code='ATTR-MK-TECNICA',
    DataType='Picklist', Label='Técnica de Marcaje', PicklistId=plTecnica.Id, IsActive=true, IsRequired=false);
AttributeDefinition adColor = new AttributeDefinition(
    Name='Color Corporativo', DeveloperName='Color_Corporativo_MK', Code='ATTR-MK-COLOR',
    DataType='Text', Label='Color Corporativo', IsActive=true, IsRequired=false,
    DefaultHelpText='Indicar código Pantone o hex (#RRGGBB)');
AttributeDefinition adPosicion = new AttributeDefinition(
    Name='Posición del Logo', DeveloperName='Posicion_Logo_MK', Code='ATTR-MK-POSLOGO',
    DataType='Picklist', Label='Posición del Logo', PicklistId=plPosicion.Id, IsActive=true, IsRequired=false);
AttributeDefinition adColores = new AttributeDefinition(
    Name='Nº Colores Marcaje', DeveloperName='Num_Colores_Marcaje_MK', Code='ATTR-MK-NUMCOLORES',
    DataType='Number', Label='Nº Colores Marcaje', IsActive=true, IsRequired=false, DefaultValue='1');
AttributeDefinition adTalla = new AttributeDefinition(
    Name='Talla Textil', DeveloperName='Talla_Textil_MK', Code='ATTR-MK-TALLA',
    DataType='Picklist', Label='Talla Textil', PicklistId=plTalla.Id, IsActive=true, IsRequired=false);
AttributeDefinition adPerfil = new AttributeDefinition(
    Name='Perfil Destinatario', DeveloperName='Perfil_Destinatario_MK', Code='ATTR-MK-PERFIL',
    DataType='Picklist', Label='Perfil Destinatario', PicklistId=plPerfil.Id, IsActive=true, IsRequired=false);
AttributeDefinition adCaja = new AttributeDefinition(
    Name='Tipo de Caja', DeveloperName='Tipo_Caja_MK', Code='ATTR-MK-CAJA',
    DataType='Picklist', Label='Tipo de Caja', PicklistId=plCaja.Id, IsActive=true, IsRequired=false);
AttributeDefinition adTarjeta = new AttributeDefinition(
    Name='Incluir Tarjeta', DeveloperName='Incluir_Tarjeta_MK', Code='ATTR-MK-TARJETA',
    DataType='Checkbox', Label='Incluir Tarjeta Bienvenida', IsActive=true, IsRequired=false);
AttributeDefinition adMensaje = new AttributeDefinition(
    Name='Mensaje en Tarjeta', DeveloperName='Mensaje_Tarjeta_MK', Code='ATTR-MK-MENSAJE',
    DataType='Text', Label='Mensaje en Tarjeta', IsActive=true, IsRequired=false);
AttributeDefinition adUrgencia = new AttributeDefinition(
    Name='Urgencia de Entrega', DeveloperName='Urgencia_Entrega_MK', Code='ATTR-MK-URGENCIA',
    DataType='Picklist', Label='Urgencia de Entrega', PicklistId=plUrgencia.Id, IsActive=true, IsRequired=false);
AttributeDefinition adEntInd = new AttributeDefinition(
    Name='Entrega Individual', DeveloperName='Entrega_Individual_MK', Code='ATTR-MK-ENTIND',
    DataType='Checkbox', Label='Entrega Individual por Destinatario', IsActive=true, IsRequired=false);

List<AttributeDefinition> defs = new List<AttributeDefinition>{
    adTecnica, adColor, adPosicion, adColores, adTalla, adPerfil,
    adCaja, adTarjeta, adMensaje, adUrgencia, adEntInd
};
insert defs;
System.debug('Created ' + defs.size() + ' AttributeDefinitions');

// --- Step 4: Create AttributeCategories ---
AttributeCategory catBranding = new AttributeCategory(
    Name='Personalización y Branding', Code='AC-MK-BRANDING');
AttributeCategory catTallas = new AttributeCategory(
    Name='Tallas y Destinatarios', Code='AC-MK-TALLAS');
AttributeCategory catEmbalaje = new AttributeCategory(
    Name='Embalaje y Presentación', Code='AC-MK-EMBALAJE');
AttributeCategory catEntrega = new AttributeCategory(
    Name='Entrega', Code='AC-MK-ENTREGA');

insert new List<AttributeCategory>{ catBranding, catTallas, catEmbalaje, catEntrega };
System.debug('Created 4 AttributeCategories');

// --- Step 5: Create AttributeCategoryAttribute (junction) ---
List<AttributeCategoryAttribute> acas = new List<AttributeCategoryAttribute>();
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catBranding.Id, AttributeDefinitionId=adTecnica.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catBranding.Id, AttributeDefinitionId=adColor.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catBranding.Id, AttributeDefinitionId=adPosicion.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catBranding.Id, AttributeDefinitionId=adColores.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catTallas.Id, AttributeDefinitionId=adTalla.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catTallas.Id, AttributeDefinitionId=adPerfil.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catEmbalaje.Id, AttributeDefinitionId=adCaja.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catEmbalaje.Id, AttributeDefinitionId=adTarjeta.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catEmbalaje.Id, AttributeDefinitionId=adMensaje.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catEntrega.Id, AttributeDefinitionId=adUrgencia.Id));
acas.add(new AttributeCategoryAttribute(AttributeCategoryId=catEntrega.Id, AttributeDefinitionId=adEntInd.Id));

insert acas;
System.debug('Created ' + acas.size() + ' AttributeCategoryAttribute junctions');

// --- Step 6: Create ProductClassificationAttr on Pack Promocional ---
List<ProductClassificationAttr> pcAttrs = new List<ProductClassificationAttr>();

pcAttrs.add(new ProductClassificationAttr(
    Name='Técnica Marcaje', ProductClassificationId=classifId, AttributeDefinitionId=adTecnica.Id,
    AttributeCategoryId=catBranding.Id, Status='Active', Sequence=1, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Color Corporativo', ProductClassificationId=classifId, AttributeDefinitionId=adColor.Id,
    AttributeCategoryId=catBranding.Id, Status='Active', Sequence=2, DisplayType='Text',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false,
    HelpText='Ej: Pantone 186 C o #C8102E'));
pcAttrs.add(new ProductClassificationAttr(
    Name='Posición Logo', ProductClassificationId=classifId, AttributeDefinitionId=adPosicion.Id,
    AttributeCategoryId=catBranding.Id, Status='Active', Sequence=3, DisplayType='RadioButton',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Nº Colores', ProductClassificationId=classifId, AttributeDefinitionId=adColores.Id,
    AttributeCategoryId=catBranding.Id, Status='Active', Sequence=4, DisplayType='Number',
    IsHidden=false, IsPriceImpacting=true, IsReadOnly=false, IsRequired=false,
    MinimumValue='1', MaximumValue='6'));
pcAttrs.add(new ProductClassificationAttr(
    Name='Talla Textil', ProductClassificationId=classifId, AttributeDefinitionId=adTalla.Id,
    AttributeCategoryId=catTallas.Id, Status='Active', Sequence=5, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Perfil Destinatario', ProductClassificationId=classifId, AttributeDefinitionId=adPerfil.Id,
    AttributeCategoryId=catTallas.Id, Status='Active', Sequence=6, DisplayType='ComboBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Tipo de Caja', ProductClassificationId=classifId, AttributeDefinitionId=adCaja.Id,
    AttributeCategoryId=catEmbalaje.Id, Status='Active', Sequence=7, DisplayType='RadioButton',
    IsHidden=false, IsPriceImpacting=true, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Incluir Tarjeta', ProductClassificationId=classifId, AttributeDefinitionId=adTarjeta.Id,
    AttributeCategoryId=catEmbalaje.Id, Status='Active', Sequence=8, DisplayType='CheckBox',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Mensaje Tarjeta', ProductClassificationId=classifId, AttributeDefinitionId=adMensaje.Id,
    AttributeCategoryId=catEmbalaje.Id, Status='Active', Sequence=9, DisplayType='Text',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Urgencia Entrega', ProductClassificationId=classifId, AttributeDefinitionId=adUrgencia.Id,
    AttributeCategoryId=catEntrega.Id, Status='Active', Sequence=10, DisplayType='RadioButton',
    IsHidden=false, IsPriceImpacting=true, IsReadOnly=false, IsRequired=false));
pcAttrs.add(new ProductClassificationAttr(
    Name='Entrega Individual', ProductClassificationId=classifId, AttributeDefinitionId=adEntInd.Id,
    AttributeCategoryId=catEntrega.Id, Status='Active', Sequence=11, DisplayType='Toggle',
    IsHidden=false, IsPriceImpacting=false, IsReadOnly=false, IsRequired=false));

insert pcAttrs;
System.debug('Created ' + pcAttrs.size() + ' ProductClassificationAttr records');

// --- Step 7: Create ProductAttributeDefinition for Pack Bienvenida ---
List<ProductAttributeDefinition> pads = new List<ProductAttributeDefinition>();

for (ProductClassificationAttr pca : pcAttrs) {
    pads.add(new ProductAttributeDefinition(
        Name = pca.Name,
        Product2Id = packId,
        AttributeDefinitionId = pca.AttributeDefinitionId,
        ProductClassificationAttributeId = pca.Id,
        AttributeCategoryId = pca.AttributeCategoryId,
        Status = 'Active',
        Sequence = pca.Sequence,
        DisplayType = pca.DisplayType,
        IsHidden = false,
        IsPriceImpacting = pca.IsPriceImpacting,
        IsReadOnly = false,
        IsRequired = false
    ));
}

insert pads;
System.debug('Created ' + pads.size() + ' ProductAttributeDefinition records');
System.debug('=== DONE: All configurator attributes created for Pack Bienvenida Corporativa ===');
