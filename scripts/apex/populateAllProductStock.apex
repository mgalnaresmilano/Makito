Map<String, Integer> stockByProduct = new Map<String, Integer>{
    // === NBA Tech Premium (valores exactos del componente) ===
    'Cargador Inalámbrico Vardar' => 8200,
    'Auriculares Bluetooth Kasyus' => 3400,
    'Cordón Portamóvil Fery' => 12500,
    'Lanyard Coller' => 9800,

    // === NBA Textil Corp ===
    'Polo Cerler' => 4600,
    'Camiseta Tecnic Markus' => 7300,
    'Gorra Holger' => 1200,
    'Sudadera Capucha Marvin' => 850,

    // === NBA Eco Q2 ===
    'Botella Isotérmica Xharly' => 5100,
    'Vaso Isotérmico Transil' => 6800,
    'Mochila Sammie' => 2900,
    'Bolígrafo Negin' => 14200,

    // === Escritura ===
    'Bolígrafo Napiro' => 18500,
    'Bolígrafo NFC Pindar' => 6200,
    'Bolígrafo Senar' => 16800,
    'Roller Osmond' => 4300,
    'Set Lápices Siskin' => 7600,
    'Sacapuntas Eléctrico Deskot' => 3100,

    // === Llaveros y accesorios pequeños ===
    'Llavero Abridor Nikon' => 22000,
    'Llavero Pelko' => 19500,
    'Pulsera Festibax' => 15400,
    'Abrebotellas Magnético Varen' => 11200,
    'Imán Nevera Opner' => 13600,

    // === Lanyards y cordones ===
    'Lanyard Perux' => 11000,
    'Cordón Portamóvil Toler' => 10300,

    // === Tecnología ===
    'Power Bank Fatuox' => 3800,
    'Hub USB Norby' => 5400,
    'Ratón Inalámbrico Quelet' => 4200,
    'Altavoz Bluetooth Groxen' => 2600,
    'USB 16GB Eco Treves' => 8900,
    'USB 16GB Fixing' => 9500,
    'USB 32GB Survet' => 6100,
    'USB 64GB Premium Iarvel' => 3200,
    'Webcam Cover Zork' => 25000,
    'Tracker Marog' => 1800,
    'Soporte Móvil Marvin' => 7400,
    'Soporte Portátil Froly' => 4800,
    'Limpiapantallas Dusek' => 17200,
    'Alfombrilla Ratón Yokar' => 6500,

    // === Textil ===
    'Chaleco Softshell Belina' => 1500,
    'Chaqueta Cortavientos Norset' => 1100,
    'Chubasquero Plegable Daxter' => 2200,
    'Gorro Punto Daven' => 3600,
    'Bufanda Polar Sarek' => 4100,
    'Guantes Táctiles Vanter' => 5200,
    'Visera Deportiva Tekla' => 3900,
    'Toalla Microfibra Naim' => 6700,
    'Delantal Viera' => 2800,

    // === Bolsas y mochilas ===
    'Bolsa Brotax' => 5600,
    'Bolsa Heleta' => 4900,
    'Bolsa Oryan' => 5300,
    'Bolsa Panuk' => 6100,
    'Bolsa Saco Widar' => 7200,
    'Bolsa Todar' => 4700,
    'Mochila Donic' => 2100,
    'Mochila Lanwich' => 1900,
    'Mochila Norzal' => 2400,
    'Mochila Zagros' => 1600,

    // === Oficina y papelería ===
    'Bloc Notas A4 Hemingway' => 8400,
    'Bloc Notas A5 Notepa' => 9800,
    'Libreta Espiral Kinery' => 7100,
    'Carpeta Portadocumentos Nazar' => 3500,
    'Portafolios Conference Damier' => 1400,
    'Maletín Portadocumentos Torba' => 950,
    'Organizador Cables Prader' => 5800,
    'Funda Portátil Wistan' => 3300,
    'Funda Tablet Coxet' => 4100,

    // === Botellas y vasos ===
    'Botella Beyls' => 7500,
    'Botella Elosok' => 4200,
    'Botella Plegable Vlond' => 5900,
    'Taza Cerámica Danes' => 8200,
    'Taza Esmaltada Kampa' => 6400,
    'Set Taza + Cuchara Koler' => 3700,
    'Jarra Cristal Borex' => 2100,
    'Posavasos Set x4 Cortex' => 4500,

    // === Gafas ===
    'Gafas Sol Bunner' => 5100,
    'Gafas Sol Saimon' => 3800,

    // === Viaje ===
    'Almohada Cervical Nanger' => 3200,
    'Antifaz Viaje Vanter' => 6900,
    'Candado TSA Vorer' => 4400,
    'Etiqueta Maleta Klimt' => 8600,
    'Neceser Hirdmer' => 2700,
    'Paraguas Plegable Zaler' => 5300,
    'Paraguas Automático Berto' => 3600,

    // === Outdoor y deporte ===
    'Esterilla Yoga Tukson' => 1800,
    'Manta Picnic Zoran' => 2300,
    'Set Barbacoa Estrol' => 1500,
    'Sombrilla Playa Taner' => 2000,
    'Silla Nevera Sagan' => 900,
    'Abanico Madera Trent' => 7800,

    // === Packaging (alto volumen) ===
    'Caja Regalo Kraft Pequeña' => 15000,
    'Caja Regalo Premium Mediana' => 8500,
    'Caja Regalo VIP Grande' => 3200,
    'Multiherramienta Olexa' => 2600
};

List<Product2> prods = [SELECT Id, Name, Existencias__c FROM Product2 WHERE IsActive = true];
Integer updated = 0;

for (Product2 p : prods) {
    if (stockByProduct.containsKey(p.Name)) {
        p.Existencias__c = stockByProduct.get(p.Name);
        updated++;
    }
}

update prods;

System.debug('=== Stock actualizado en ' + updated + ' productos físicos ===');
for (Product2 p : prods) {
    if (p.Existencias__c != null) {
        System.debug(p.Name + ' → ' + p.Existencias__c.intValue() + ' uds.');
    }
}
