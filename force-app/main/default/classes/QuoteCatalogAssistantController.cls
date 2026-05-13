public with sharing class QuoteCatalogAssistantController {

    @AuraEnabled
    public static void addProductToQuote(Id quoteId, String productName, Integer quantity) {
        Quote q = [SELECT Id, Pricebook2Id FROM Quote WHERE Id = :quoteId LIMIT 1];
        Id pbId = q.Pricebook2Id;
        if (pbId == null) {
            pbId = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;
        }

        Product2 prod = [
            SELECT Id, Name
            FROM Product2
            WHERE Name = :productName AND IsActive = true
            LIMIT 1
        ];

        PricebookEntry pbe = [
            SELECT Id, UnitPrice
            FROM PricebookEntry
            WHERE Pricebook2Id = :pbId AND Product2Id = :prod.Id AND IsActive = true
            ORDER BY CreatedDate
            LIMIT 1
        ];

        QuoteLineItem qli = new QuoteLineItem(
            QuoteId          = quoteId,
            Product2Id       = prod.Id,
            PricebookEntryId = pbe.Id,
            Quantity         = quantity,
            UnitPrice        = pbe.UnitPrice
        );
        insert qli;
    }
}
