public with sharing class AccountDashboardController {

    @AuraEnabled(cacheable=true)
    public static DashboardData getDashboardData(Id accountId) {
        DashboardData data = new DashboardData();

        data.account = [
            SELECT Id, Name, Industry, Phone, Website, BillingCity,
                   BillingCountry, AnnualRevenue, NumberOfEmployees, Rating,
                   Description, Type
            FROM Account
            WHERE Id = :accountId
            LIMIT 1
        ];

        data.opportunities = [
            SELECT Id, Name, StageName, Amount, CloseDate, Probability,
                   NextStep, CreatedDate, IsClosed, IsWon, Owner.Name
            FROM Opportunity
            WHERE AccountId = :accountId
            ORDER BY CloseDate DESC
        ];

        data.quotes = [
            SELECT Id, Name, QuoteNumber, Status, TotalPrice, GrandTotal,
                   ExpirationDate, Opportunity.Name
            FROM Quote
            WHERE OpportunityId IN (
                SELECT Id FROM Opportunity WHERE AccountId = :accountId
            )
            ORDER BY CreatedDate DESC
        ];

        data.assets = [
            SELECT Id, Name, Status, Quantity, Price, Product2.Name,
                   InstallDate
            FROM Asset
            WHERE AccountId = :accountId
            ORDER BY CreatedDate DESC
        ];

        data.orders = [
            SELECT Id, OrderNumber, Status, TotalAmount, EffectiveDate
            FROM Order
            WHERE AccountId = :accountId
            ORDER BY EffectiveDate DESC
        ];

        data.cases = [
            SELECT Id, CaseNumber, Subject, Status, Priority, CreatedDate
            FROM Case
            WHERE AccountId = :accountId
            ORDER BY CreatedDate DESC
            LIMIT 10
        ];

        data.contacts = [
            SELECT Id, Name, Title, Email, Phone
            FROM Contact
            WHERE AccountId = :accountId
            ORDER BY Name
        ];

        return data;
    }

    public class DashboardData {
        @AuraEnabled public Account account;
        @AuraEnabled public List<Opportunity> opportunities;
        @AuraEnabled public List<Quote> quotes;
        @AuraEnabled public List<Asset> assets;
        @AuraEnabled public List<Order> orders;
        @AuraEnabled public List<Case> cases;
        @AuraEnabled public List<Contact> contacts;
    }
}
