@IsTest
private class CeoQuoteDashboardControllerTest {

    @TestSetup
    static void setup() {
        Account acc = new Account(Name = 'Makito Test Corp');
        insert acc;

        Pricebook2 stdPb = new Pricebook2(
            Id = Test.getStandardPricebookId(),
            IsActive = true
        );
        update stdPb;

        Product2 prod = new Product2(
            Name = 'Camiseta Makito Premium',
            Family = 'Textil',
            IsActive = true
        );
        insert prod;

        PricebookEntry pbe = new PricebookEntry(
            Pricebook2Id = Test.getStandardPricebookId(),
            Product2Id = prod.Id,
            UnitPrice = 12.50,
            IsActive = true
        );
        insert pbe;

        List<Opportunity> opps = new List<Opportunity>();
        opps.add(new Opportunity(
            Name = 'Opp Won',
            AccountId = acc.Id,
            StageName = 'Closed Won',
            CloseDate = Date.today().addDays(-10),
            Amount = 5000,
            Pricebook2Id = Test.getStandardPricebookId()
        ));
        opps.add(new Opportunity(
            Name = 'Opp Open',
            AccountId = acc.Id,
            StageName = 'Proposal/Price Quote',
            CloseDate = Date.today().addDays(30),
            Amount = 3000,
            Pricebook2Id = Test.getStandardPricebookId()
        ));
        opps.add(new Opportunity(
            Name = 'Opp Lost',
            AccountId = acc.Id,
            StageName = 'Closed Lost',
            CloseDate = Date.today().addDays(-5),
            Amount = 2000,
            Pricebook2Id = Test.getStandardPricebookId()
        ));
        insert opps;

        List<Quote> quotes = new List<Quote>();
        quotes.add(new Quote(
            Name = 'Presupuesto Accepted',
            OpportunityId = opps[0].Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Accepted',
            ExpirationDate = Date.today().addDays(30)
        ));
        quotes.add(new Quote(
            Name = 'Presupuesto Draft',
            OpportunityId = opps[1].Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Draft',
            ExpirationDate = Date.today().addDays(30)
        ));
        quotes.add(new Quote(
            Name = 'Presupuesto Rejected',
            OpportunityId = opps[2].Id,
            Pricebook2Id = Test.getStandardPricebookId(),
            Status = 'Rejected',
            ExpirationDate = Date.today().addDays(-5)
        ));
        insert quotes;

        List<QuoteLineItem> qlis = new List<QuoteLineItem>();
        for (Quote q : quotes) {
            qlis.add(new QuoteLineItem(
                QuoteId = q.Id,
                PricebookEntryId = pbe.Id,
                Quantity = 100,
                UnitPrice = 12.50,
                Product2Id = prod.Id,
                Discount = 10
            ));
        }
        insert qlis;
    }

    @IsTest
    static void testGetDashboardData_ThisMonth() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('THIS_MONTH');
        Test.stopTest();

        System.assertNotEquals(null, payload, 'Payload should not be null');
        System.assertNotEquals(null, payload.summary, 'Summary should not be null');
        System.assertNotEquals(null, payload.statusDistribution, 'Status distribution should not be null');
        System.assertNotEquals(null, payload.monthlyTrend, 'Monthly trend should not be null');
        System.assertEquals(12, payload.monthlyTrend.size(), 'Should have 12 months of trend data');
        System.assertNotEquals(null, payload.topProducts, 'Top products should not be null');
        System.assertNotEquals(null, payload.discountAnalysis, 'Discount analysis should not be null');
        System.assertEquals(5, payload.discountAnalysis.size(), 'Should have 5 discount buckets');
        System.assertNotEquals(null, payload.quoteAging, 'Quote aging should not be null');
        System.assertEquals(4, payload.quoteAging.size(), 'Should have 4 aging buckets');
    }

    @IsTest
    static void testGetDashboardData_ThisQuarter() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('THIS_QUARTER');
        Test.stopTest();

        System.assertNotEquals(null, payload);
        System.assert(payload.summary.totalQuotes >= 3, 'Should have at least 3 quotes this quarter');
    }

    @IsTest
    static void testGetDashboardData_ThisYear() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('THIS_YEAR');
        Test.stopTest();

        System.assertNotEquals(null, payload);
        System.assert(payload.summary.totalQuotes >= 3, 'Should have at least 3 quotes this year');
    }

    @IsTest
    static void testGetDashboardData_All() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('ALL');
        Test.stopTest();

        System.assertNotEquals(null, payload);
        System.assert(payload.summary.totalQuotes >= 3, 'Should have at least 3 quotes total');
        System.assert(payload.summary.acceptedQuotes >= 1, 'Should have at least 1 accepted');
        System.assert(payload.summary.rejectedQuotes >= 1, 'Should have at least 1 rejected');
    }

    @IsTest
    static void testSummaryCalculations() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('ALL');
        Test.stopTest();

        CeoQuoteDashboardController.SummaryMetrics s = payload.summary;
        System.assert(s.totalPipeline > 0, 'Pipeline should be > 0');
        System.assert(s.winRate >= 0, 'Win rate should be >= 0');
        System.assert(s.avgDealSize > 0, 'Avg deal size should be > 0');
        System.assert(s.avgDiscount >= 0, 'Avg discount should be >= 0');
    }

    @IsTest
    static void testTopProductsAndReps() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('ALL');
        Test.stopTest();

        System.assert(payload.topProducts.size() > 0, 'Should have top products');
        CeoQuoteDashboardController.ProductMetric topProd = payload.topProducts[0];
        System.assertEquals('Camiseta Makito Premium', topProd.productName);
        System.assert(topProd.totalRevenue > 0, 'Top product revenue should be > 0');

        System.assertNotEquals(null, payload.repLeaderboard, 'Rep leaderboard should not be null');
    }

    @IsTest
    static void testRecentQuotes() {
        Test.startTest();
        CeoQuoteDashboardController.DashboardPayload payload =
            CeoQuoteDashboardController.getDashboardData('ALL');
        Test.stopTest();

        System.assert(payload.recentQuotes.size() > 0, 'Should have recent quotes');
        CeoQuoteDashboardController.RecentQuoteRow row = payload.recentQuotes[0];
        System.assertNotEquals(null, row.quoteNumber, 'Quote number should not be null');
        System.assertNotEquals(null, row.status, 'Status should not be null');
    }
}
