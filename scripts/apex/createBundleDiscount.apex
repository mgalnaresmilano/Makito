// Create 5% bundle discount for all Pack Bienvenida Corporativa child products
// Uses BundleBasedAdjustment linked to the Standard Bundle Based Adjustment schedule

Id packId = '01tJ6000001yxLrIAI';
Id scheduleId = '84XJ60000004onRMAQ';
Id psmOneTime = '0jPJ6000000Tuo9MAC';

List<ProductRelatedComponent> children = [
    SELECT ChildProductId, ChildProduct.Name
    FROM ProductRelatedComponent
    WHERE ParentProductId = :packId
    ORDER BY ChildProduct.Name
];

List<BundleBasedAdjustment> bbas = new List<BundleBasedAdjustment>();
for (ProductRelatedComponent prc : children) {
    bbas.add(new BundleBasedAdjustment(
        ParentProductId = packId,
        ProductId = prc.ChildProductId,
        RootBundleId = packId,
        PriceAdjustmentScheduleId = scheduleId,
        AdjustmentType = 'Percentage',
        AdjustmentValue = 5,
        CurrencyIsoCode = 'EUR',
        EffectiveFrom = DateTime.newInstance(2024, 1, 1),
        ProductSellingModelId = psmOneTime
    ));
}

insert bbas;
System.debug('Created ' + bbas.size() + ' BundleBasedAdjustment records (5% discount):');
for (Integer i = 0; i < children.size(); i++) {
    System.debug('  -> ' + children[i].ChildProduct.Name + ' | BBA Id: ' + bbas[i].Id);
}
System.debug('DONE');
