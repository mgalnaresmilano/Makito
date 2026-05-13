@IsTest
private class DealDeskAnalyzerTest {

    private static void applyLineDiscount(Id quoteId, Decimal pct) {
        List<QuoteLineItem> qlis = [SELECT Id FROM QuoteLineItem WHERE QuoteId = :quoteId];
        for (QuoteLineItem qli : qlis) {
            qli.Discount = pct;
        }
        update qlis;
    }

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Test Deal Desk Account');
        insert acc;

        Opportunity opp = new Opportunity(
            Name = 'Test Deal Desk Opp',
            AccountId = acc.Id,
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30)
        );
        insert opp;

        Id stdPbId = Test.getStandardPricebookId();

        // Makito-style promo merchandise catalog covering several sub-categories
        // and a Welcome Pack bundle (matches the IGO Promo demo quote).
        List<Product2> products = new List<Product2>{
            new Product2(Name = 'Pack Bienvenida Corporativa', IsActive = true, ProductCode = 'PACK-001'),
            new Product2(Name = 'Polo Cerler', IsActive = true, ProductCode = 'POLO-001'),
            new Product2(Name = 'Sudadera Capucha Morvin', IsActive = true, ProductCode = 'SUD-001'),
            new Product2(Name = 'Mochila Doric', IsActive = true, ProductCode = 'MOCH-001'),
            new Product2(Name = 'Bolsa Heleta', IsActive = true, ProductCode = 'BOLS-001'),
            new Product2(Name = 'Boligrafo Senar', IsActive = true, ProductCode = 'BOL-001')
        };
        insert products;

        List<PricebookEntry> pbes = new List<PricebookEntry>();
        Decimal[] prices = new Decimal[]{ 10.00, 3.49, 4.99, 3.99, 0.89, 0.49 };
        for (Integer i = 0; i < products.size(); i++) {
            pbes.add(new PricebookEntry(
                Pricebook2Id = stdPbId,
                Product2Id = products[i].Id,
                UnitPrice = prices[i],
                IsActive = true
            ));
        }
        insert pbes;

        Quote q = new Quote(
            Name = 'Presupuesto Welcome Pack x250',
            OpportunityId = opp.Id,
            Pricebook2Id = stdPbId,
            Status = 'Draft'
        );
        insert q;

        List<QuoteLineItem> qlis = new List<QuoteLineItem>();
        Decimal[] quantities = new Decimal[]{ 2, 300, 300, 300, 300, 300 };
        for (Integer i = 0; i < products.size(); i++) {
            qlis.add(new QuoteLineItem(
                QuoteId = q.Id,
                PricebookEntryId = pbes[i].Id,
                Quantity = quantities[i],
                UnitPrice = pbes[i].UnitPrice,
                Discount = 0
            ));
        }
        insert qlis;
    }

    @IsTest
    static void testAnalyzeQuoteWithHeaderDiscount() {
        Quote q = [SELECT Id FROM Quote
                   WHERE Name = 'Presupuesto Welcome Pack x250' LIMIT 1];
        // Quote.Discount is read-only in RLM; simulate the header discount
        // by setting QuoteLineItem.Discount on every line.
        applyLineDiscount(q.Id, 1.5);

        DealDeskAnalyzer.ActionRequest req = new DealDeskAnalyzer.ActionRequest();
        req.quoteId = q.Id;

        Test.startTest();
        List<DealDeskAnalyzer.ActionResult> results = DealDeskAnalyzer.analyzeQuote(
            new List<DealDeskAnalyzer.ActionRequest>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, results.size(), 'Should return exactly one result');
        String analysis = results[0].analysisResult;
        System.assert(analysis.contains('Summary of Revenue Metrics'), 'Should contain summary header');
        System.assert(analysis.contains('One Time Revenue (Makito promo merchandising)'),
            'Should contain Makito-flavored OneTime section');
        System.assert(analysis.contains('Sub-category breakdown'),
            'Should include sub-category breakdown');
        System.assert(analysis.contains('Commission Impact'), 'Should contain commission section');
        System.assert(analysis.contains('Deal Desk Recommendations'),
            'Should mention the related list');
        System.assert(analysis.contains('Would you like me to apply'), 'Should ask to apply');

        List<DealDesk_Recommendation__c> recs = [
            SELECT Id, Category__c, Sub_Category__c, Strategy__c, Reason__c,
                   Current_Discount__c, Recommended_Discount__c,
                   Net_Increase__c, Applied__c, Product_Name__c
            FROM DealDesk_Recommendation__c
            WHERE Quote__c = :q.Id
        ];
        System.assert(!recs.isEmpty(), 'Should have created recommendations');
        System.assert(recs.size() <= 8, 'Should never exceed MAX_RECOMMENDATIONS = 8');

        Set<String> strategies = new Set<String>();
        for (DealDesk_Recommendation__c rec : recs) {
            System.assertEquals(false, rec.Applied__c, 'Recommendations should not be applied yet');
            System.assertEquals('OneTime', rec.Category__c, 'Makito catalog is OneTime');
            System.assert(String.isNotBlank(rec.Strategy__c),
                'Every recommendation must carry a Strategy');
            System.assert(String.isNotBlank(rec.Reason__c),
                'Every recommendation must carry a Reason explaining the recommendation');
            System.assert(String.isNotBlank(rec.Sub_Category__c),
                'Every recommendation must have a Sub Category');
            strategies.add(rec.Strategy__c);
        }
        System.assert(strategies.size() >= 2,
            'Multi-strategy engine should produce at least 2 different strategies');

        Quote updatedQuote = [
            SELECT One_Time_Charge_Comments__c, Commission_Comments__c
            FROM Quote WHERE Id = :q.Id
        ];
        System.assert(String.isNotBlank(updatedQuote.One_Time_Charge_Comments__c),
            'One Time comments should be populated');
        System.assert(updatedQuote.One_Time_Charge_Comments__c.contains('Sub-category mix'),
            'One Time comments should include the sub-category breakdown');
        System.assert(String.isNotBlank(updatedQuote.Commission_Comments__c),
            'Commission comments should be populated');
    }

    @IsTest
    static void testAnalyzeQuoteAlwaysHasRecommendations() {
        // Even without any header discount the analyzer must create
        // recommendations: Hero Pricing, Bundle Optimization and
        // Margin Protection rules trigger on product attributes alone.
        Quote q = [SELECT Id FROM Quote
                   WHERE Name = 'Presupuesto Welcome Pack x250' LIMIT 1];

        DealDeskAnalyzer.ActionRequest req = new DealDeskAnalyzer.ActionRequest();
        req.quoteId = q.Id;

        Test.startTest();
        DealDeskAnalyzer.analyzeQuote(new List<DealDeskAnalyzer.ActionRequest>{ req });
        Test.stopTest();

        Integer recCount = [SELECT COUNT()
                            FROM DealDesk_Recommendation__c
                            WHERE Quote__c = :q.Id];
        System.assert(recCount > 0,
            'The analyzer must create demo recommendations even with zero discount '
            + '(Hero Pricing on Sudadera, Bundle Optimization, etc.)');
    }

    @IsTest
    static void testAnalyzeQuoteNoId() {
        Test.startTest();
        List<DealDeskAnalyzer.ActionResult> results = DealDeskAnalyzer.analyzeQuote(
            new List<DealDeskAnalyzer.ActionRequest>()
        );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assert(results[0].analysisResult.contains('Error'),
            'Should return error for empty input');
    }

    @IsTest
    static void testApplyRecommendations() {
        Quote q = [SELECT Id FROM Quote
                   WHERE Name = 'Presupuesto Welcome Pack x250' LIMIT 1];
        applyLineDiscount(q.Id, 1.5);

        DealDeskAnalyzer.ActionRequest analyzeReq = new DealDeskAnalyzer.ActionRequest();
        analyzeReq.quoteId = q.Id;
        DealDeskAnalyzer.analyzeQuote(new List<DealDeskAnalyzer.ActionRequest>{ analyzeReq });

        List<DealDesk_Recommendation__c> recsBefore = [
            SELECT Id, Applied__c FROM DealDesk_Recommendation__c WHERE Quote__c = :q.Id
        ];
        System.assert(!recsBefore.isEmpty(), 'Recommendations should exist before apply');

        DealDeskApplyRecommendations.ActionRequest applyReq = new DealDeskApplyRecommendations.ActionRequest();
        applyReq.quoteId = q.Id;

        Test.startTest();
        List<DealDeskApplyRecommendations.ActionResult> results = DealDeskApplyRecommendations.applyRecommendations(
            new List<DealDeskApplyRecommendations.ActionRequest>{ applyReq }
        );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assert(results[0].confirmationMessage.contains('successfully applied'),
            'Should confirm successful apply');
        System.assert(results[0].confirmationMessage.contains('Applied recommended discounts to'),
            'Should report number of lines applied');

        List<DealDesk_Recommendation__c> recsAfter = [
            SELECT Id, Applied__c FROM DealDesk_Recommendation__c
            WHERE Quote__c = :q.Id AND Applied__c = true
        ];
        System.assertEquals(recsBefore.size(), recsAfter.size(),
            'All recommendations should be marked as applied');
    }

    @IsTest
    static void testApplyRecommendationsNoId() {
        Test.startTest();
        List<DealDeskApplyRecommendations.ActionResult> results = DealDeskApplyRecommendations.applyRecommendations(
            new List<DealDeskApplyRecommendations.ActionRequest>()
        );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assert(results[0].confirmationMessage.contains('Error'),
            'Should return error for empty input');
    }

    @IsTest
    static void testApplyRecommendationsNoPending() {
        Quote q = [SELECT Id FROM Quote
                   WHERE Name = 'Presupuesto Welcome Pack x250' LIMIT 1];

        DealDeskApplyRecommendations.ActionRequest req = new DealDeskApplyRecommendations.ActionRequest();
        req.quoteId = q.Id;

        Test.startTest();
        List<DealDeskApplyRecommendations.ActionResult> results = DealDeskApplyRecommendations.applyRecommendations(
            new List<DealDeskApplyRecommendations.ActionRequest>{ req }
        );
        Test.stopTest();

        System.assertEquals(1, results.size());
        System.assert(results[0].confirmationMessage.contains('No pending recommendations'),
            'Should indicate no pending recs');
    }

    @IsTest
    static void testReanalyzeClearsOldRecommendations() {
        Quote q = [SELECT Id FROM Quote
                   WHERE Name = 'Presupuesto Welcome Pack x250' LIMIT 1];
        applyLineDiscount(q.Id, 1.5);

        DealDeskAnalyzer.ActionRequest req = new DealDeskAnalyzer.ActionRequest();
        req.quoteId = q.Id;

        DealDeskAnalyzer.analyzeQuote(new List<DealDeskAnalyzer.ActionRequest>{ req });
        Integer firstRunCount = [SELECT COUNT()
                                 FROM DealDesk_Recommendation__c WHERE Quote__c = :q.Id];

        Test.startTest();
        DealDeskAnalyzer.analyzeQuote(new List<DealDeskAnalyzer.ActionRequest>{ req });
        Test.stopTest();

        Integer secondRunCount = [SELECT COUNT()
                                  FROM DealDesk_Recommendation__c WHERE Quote__c = :q.Id];
        System.assertEquals(firstRunCount, secondRunCount,
            'Re-analysis should replace old recommendations, not duplicate');
    }
}
