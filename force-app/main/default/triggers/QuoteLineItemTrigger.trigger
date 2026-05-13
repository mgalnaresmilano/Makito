trigger QuoteLineItemTrigger on QuoteLineItem (before insert) {
    Set<Id> productIds = new Set<Id>();
    for (QuoteLineItem qli : Trigger.new) {
        if (qli.Product2Id != null) {
            productIds.add(qli.Product2Id);
        }
    }
    if (productIds.isEmpty()) return;

    Map<Id, Product2> prodMap = new Map<Id, Product2>(
        [SELECT Id, Existencias__c FROM Product2 WHERE Id IN :productIds]
    );

    for (QuoteLineItem qli : Trigger.new) {
        Product2 prod = prodMap.get(qli.Product2Id);
        if (prod != null && prod.Existencias__c != null) {
            qli.Existencias__c = prod.Existencias__c;
        }
    }
}
