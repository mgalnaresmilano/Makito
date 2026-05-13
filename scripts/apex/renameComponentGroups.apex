// Rename component groups that don't match their child products

ProductComponentGroup grpTextil = [
    SELECT Id, Name FROM ProductComponentGroup
    WHERE Id = '0y7J6000000L64OIAS' LIMIT 1
];
System.debug('Before: ' + grpTextil.Name);
grpTextil.Name = 'Selección Textil';
update grpTextil;
System.debug('After: ' + grpTextil.Name);

ProductComponentGroup grpBolsas = [
    SELECT Id, Name FROM ProductComponentGroup
    WHERE Id = '0y7J6000000L64RIAS' LIMIT 1
];
System.debug('Before: ' + grpBolsas.Name);
grpBolsas.Name = 'Selección Bolsas y Mochilas';
update grpBolsas;
System.debug('After: ' + grpBolsas.Name);

System.debug('=== DONE ===');
