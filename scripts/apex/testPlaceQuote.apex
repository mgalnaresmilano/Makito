// Find IGO Promo account
Account acc = [SELECT Id, Name FROM Account WHERE Name = 'IGO Promo' LIMIT 1];
System.debug('Account: ' + acc.Name + ' (' + acc.Id + ')');

// Step 1: Create Opportunity
Id oppId = NextBestActionController.createOpportunityForNBA(acc.Id, 'tech_premium');
System.debug('Opportunity created: ' + oppId);

// Step 2: Place Quote (through Revenue Cloud pipeline)
Id quoteId = NextBestActionController.placeQuoteForNBA(oppId, acc.Id, 'tech_premium');
System.debug('Quote created via PlaceQuote API: ' + quoteId);

// Verify
Quote q = [SELECT Id, Name, Status FROM Quote WHERE Id = :quoteId];
System.debug('Quote: ' + q.Name + ' | Status: ' + q.Status);

List<QuoteLineItem> qlis = [SELECT Id, Product2.Name, UnitPrice, Quantity FROM QuoteLineItem WHERE QuoteId = :quoteId];
System.debug('QLIs: ' + qlis.size());
for (QuoteLineItem qli : qlis) {
    System.debug('  - ' + qli.Product2.Name + ': ' + qli.Quantity + ' x ' + qli.UnitPrice + '€');
}
