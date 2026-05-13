// Part 1: Update all ProductRelatedComponent to IsDefaultComponent=true, Quantity=150
Id packId = '01tJ6000001yxLrIAI';

List<ProductRelatedComponent> components = [
    SELECT Id, ChildProduct.Name, IsDefaultComponent, Quantity
    FROM ProductRelatedComponent
    WHERE ParentProductId = :packId
];

System.debug('Found ' + components.size() + ' components to update');

for (ProductRelatedComponent prc : components) {
    prc.IsDefaultComponent = true;
    prc.Quantity = 150;
}

update components;

for (ProductRelatedComponent prc : components) {
    System.debug('  OK: ' + prc.ChildProduct.Name + ' -> default=true, qty=150');
}

System.debug('PART 1 DONE: ' + components.size() + ' components updated');
