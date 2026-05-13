// Volume discount tiers for Pack Bienvenida Corporativa child products
// Uses PriceAdjustmentSchedule (Volume) + PriceAdjustmentTier
//
// Logic: each pack = 150 units per child product
//   1 pack  (≤150 units) = no discount
//   2 packs (151-300)     = 1.5%
//   3 packs (301-450)     = 2%
//   4+ packs (451+)       = 2.5%
//
// IMPORTANT: After inserting/modifying tiers, run pricing sync:
//   GET /services/data/v66.0/connect/core-pricing/sync/syncData

PriceAdjustmentSchedule volumePAS = [
    SELECT Id, IsActive FROM PriceAdjustmentSchedule WHERE ScheduleType = 'Volume' LIMIT 1
];

// Deactivate to allow tier modifications
volumePAS.IsActive = false;
update volumePAS;

Id packId = '01tJ6000001yxLrIAI';
List<ProductRelatedComponent> children = [
    SELECT ChildProductId, ChildProduct.Name
    FROM ProductRelatedComponent
    WHERE ParentProductId = :packId
    ORDER BY ChildProduct.Name
];

Datetime effFrom = DateTime.newInstance(2024, 1, 1);
Id psmOneTime = '0jPJ6000000Tuo9MAC';

List<PriceAdjustmentTier> tiers = new List<PriceAdjustmentTier>();
for (ProductRelatedComponent prc : children) {
    tiers.add(new PriceAdjustmentTier(
        PriceAdjustmentScheduleId = volumePAS.Id,
        Product2Id = prc.ChildProductId,
        ProductSellingModelId = psmOneTime,
        TierType = 'AdjustmentPercentage',
        TierValue = 1.5,
        LowerBound = 151,
        UpperBound = 300,
        EffectiveFrom = effFrom
    ));
    tiers.add(new PriceAdjustmentTier(
        PriceAdjustmentScheduleId = volumePAS.Id,
        Product2Id = prc.ChildProductId,
        ProductSellingModelId = psmOneTime,
        TierType = 'AdjustmentPercentage',
        TierValue = 2,
        LowerBound = 301,
        UpperBound = 450,
        EffectiveFrom = effFrom
    ));
    tiers.add(new PriceAdjustmentTier(
        PriceAdjustmentScheduleId = volumePAS.Id,
        Product2Id = prc.ChildProductId,
        ProductSellingModelId = psmOneTime,
        TierType = 'AdjustmentPercentage',
        TierValue = 2.5,
        LowerBound = 451,
        UpperBound = 999999,
        EffectiveFrom = effFrom
    ));
}
insert tiers;

volumePAS.IsActive = true;
update volumePAS;

System.debug('Created ' + tiers.size() + ' tiers for ' + children.size() + ' products');
