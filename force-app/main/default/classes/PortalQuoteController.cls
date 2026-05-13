public without sharing class PortalQuoteController {

    @AuraEnabled
    public static Id createQuoteFromCart(String cartItemsJson) {
        List<CartItem> items = (List<CartItem>) JSON.deserialize(cartItemsJson, List<CartItem>.class);
        if (items == null || items.isEmpty()) {
            throw new AuraHandledException('El carrito está vacío.');
        }

        Id accountId;
        Id contactId;

        Id userId = UserInfo.getUserId();
        User u = [SELECT ContactId, Contact.AccountId FROM User WHERE Id = :userId LIMIT 1];
        if (u.ContactId != null && u.Contact.AccountId != null) {
            accountId = u.Contact.AccountId;
            contactId = u.ContactId;
        } else {
            List<Account> fallback = [SELECT Id FROM Account WHERE Name LIKE '%IGO%Promo%' LIMIT 1];
            if (fallback.isEmpty()) {
                fallback = [SELECT Id FROM Account ORDER BY CreatedDate DESC LIMIT 1];
            }
            accountId = fallback[0].Id;
            List<Contact> fallbackContacts = [SELECT Id FROM Contact WHERE AccountId = :accountId LIMIT 1];
            contactId = fallbackContacts.isEmpty() ? null : fallbackContacts[0].Id;
        }

        Account acc = [SELECT Id, Name, OwnerId FROM Account WHERE Id = :accountId LIMIT 1];
        Id stdPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;

        Opportunity opp = new Opportunity(
            Name = acc.Name + ' - Solicitud Portal ' + Date.today().format(),
            AccountId = accountId,
            StageName = 'Proposal/Price Quote',
            CloseDate = Date.today().addDays(30),
            Pricebook2Id = stdPB,
            OwnerId = acc.OwnerId
        );
        insert opp;

        String quoteNum = 'PRT-' + String.valueOf(DateTime.now().getTime()).right(8);
        Quote q = new Quote(
            Name = 'Presupuesto Portal ' + quoteNum,
            OpportunityId = opp.Id,
            Pricebook2Id = stdPB,
            Status = 'Draft',
            ExpirationDate = Date.today().addDays(30),
            Description = 'Presupuesto generado desde el portal de cliente Makito.',
            ContactId = contactId,
            QuoteAccountId = accountId
        );
        insert q;

        Set<Id> productIds = new Set<Id>();
        Map<Id, Integer> qtyMap = new Map<Id, Integer>();
        Map<Id, String> attrMap = new Map<Id, String>();
        Map<Id, Decimal> discountMap = new Map<Id, Decimal>();
        for (CartItem ci : items) {
            productIds.add(ci.productId);
            qtyMap.put(ci.productId, ci.quantity);
            if (String.isNotBlank(ci.attributes)) {
                attrMap.put(ci.productId, ci.attributes);
            }
            if (ci.discount != null && ci.discount > 0) {
                discountMap.put(ci.productId, ci.discount);
            }
        }

        Map<Id, PricebookEntry> pbeMap = new Map<Id, PricebookEntry>();
        Map<Id, PricebookEntry> pbeMapFallback = new Map<Id, PricebookEntry>();
        for (PricebookEntry pbe : [
            SELECT Id, Product2Id, UnitPrice, ProductSellingModelId,
                   ProductSellingModel.SellingModelType
            FROM PricebookEntry
            WHERE Pricebook2Id = :stdPB AND Product2Id IN :productIds AND IsActive = true
            ORDER BY Product2Id
        ]) {
            if (!pbeMapFallback.containsKey(pbe.Product2Id)) {
                pbeMapFallback.put(pbe.Product2Id, pbe);
            }
            if (pbeMap.containsKey(pbe.Product2Id)) continue;
            Boolean isOneTime = (pbe.ProductSellingModelId == null)
                || (pbe.ProductSellingModel.SellingModelType == 'OneTime');
            if (isOneTime) {
                pbeMap.put(pbe.Product2Id, pbe);
            }
        }
        for (Id pid : pbeMapFallback.keySet()) {
            if (!pbeMap.containsKey(pid)) {
                pbeMap.put(pid, pbeMapFallback.get(pid));
            }
        }

        List<QuoteLineItem> qlis = new List<QuoteLineItem>();
        for (CartItem ci : items) {
            PricebookEntry pbe = pbeMap.get(ci.productId);
            if (pbe == null) continue;
            QuoteLineItem qli = new QuoteLineItem(
                QuoteId = q.Id,
                PricebookEntryId = pbe.Id,
                Quantity = ci.quantity,
                UnitPrice = pbe.UnitPrice,
                Product2Id = ci.productId
            );
            if (discountMap.containsKey(ci.productId)) {
                qli.Discount = discountMap.get(ci.productId);
            }
            if (attrMap.containsKey(ci.productId)) {
                qli.Description = attrMap.get(ci.productId);
            }
            qlis.add(qli);
        }
        if (!qlis.isEmpty()) insert qlis;

        Decimal totalAmount = 0;
        for (QuoteLineItem qli : qlis) {
            Decimal lineTotal = qli.UnitPrice * qli.Quantity;
            if (qli.Discount != null && qli.Discount > 0) {
                lineTotal = lineTotal * (1 - qli.Discount / 100);
            }
            totalAmount += lineTotal;
        }
        opp.Amount = totalAmount;
        update opp;

        return q.Id;
    }

    @AuraEnabled(cacheable=true)
    public static AccountInfoWrapper getAccountInfo() {
        Id accountId;
        Id userId = UserInfo.getUserId();
        User u = [SELECT ContactId, Contact.AccountId FROM User WHERE Id = :userId LIMIT 1];
        if (u.ContactId != null && u.Contact.AccountId != null) {
            accountId = u.Contact.AccountId;
        } else {
            List<Account> fallback = [SELECT Id FROM Account WHERE Name LIKE '%IGO%Promo%' LIMIT 1];
            if (fallback.isEmpty()) return null;
            accountId = fallback[0].Id;
        }

        Account acc = [
            SELECT Id, Name, Phone, Website, Industry, BillingStreet, BillingCity,
                   BillingState, BillingPostalCode, BillingCountry,
                   ShippingStreet, ShippingCity, ShippingState, ShippingPostalCode, ShippingCountry,
                   Owner.Name, Owner.Email, NumberOfEmployees, AnnualRevenue, Description
            FROM Account WHERE Id = :accountId LIMIT 1
        ];

        AccountInfoWrapper info = new AccountInfoWrapper();
        info.id = acc.Id;
        info.name = acc.Name;
        info.phone = acc.Phone;
        info.website = acc.Website;
        info.industry = acc.Industry;
        info.billingStreet = acc.BillingStreet;
        info.billingCity = acc.BillingCity;
        info.billingState = acc.BillingState;
        info.billingPostalCode = acc.BillingPostalCode;
        info.billingCountry = acc.BillingCountry;
        info.shippingStreet = acc.ShippingStreet;
        info.shippingCity = acc.ShippingCity;
        info.shippingState = acc.ShippingState;
        info.shippingPostalCode = acc.ShippingPostalCode;
        info.shippingCountry = acc.ShippingCountry;
        info.ownerName = acc.Owner?.Name;
        info.ownerEmail = acc.Owner?.Email;
        info.numberOfEmployees = acc.NumberOfEmployees;
        info.annualRevenue = acc.AnnualRevenue;
        info.description = acc.Description;

        AggregateResult[] agg = [SELECT COUNT(Id) cnt FROM Quote WHERE QuoteAccountId = :accountId];
        info.totalQuotes = (Integer) agg[0].get('cnt');

        return info;
    }

    @AuraEnabled(cacheable=true)
    public static List<QuoteWrapper> getMyQuotes() {
        Id accountId;
        Id userId = UserInfo.getUserId();
        User u = [SELECT ContactId, Contact.AccountId FROM User WHERE Id = :userId LIMIT 1];
        if (u.ContactId != null && u.Contact.AccountId != null) {
            accountId = u.Contact.AccountId;
        } else {
            List<Account> fallback = [SELECT Id FROM Account WHERE Name LIKE '%IGO%Promo%' LIMIT 1];
            if (fallback.isEmpty()) return new List<QuoteWrapper>();
            accountId = fallback[0].Id;
        }

        List<QuoteWrapper> results = new List<QuoteWrapper>();
        for (Quote q : [
            SELECT Id, Name, QuoteNumber, Status, TotalPrice, GrandTotal,
                   ExpirationDate, CreatedDate, Description,
                   (SELECT Id, Product2.Name, Quantity, UnitPrice, TotalPrice
                    FROM QuoteLineItems ORDER BY Product2.Name)
            FROM Quote
            WHERE QuoteAccountId = :accountId
            ORDER BY CreatedDate DESC
            LIMIT 50
        ]) {
            QuoteWrapper qw = new QuoteWrapper();
            qw.id = q.Id;
            qw.name = q.Name;
            qw.quoteNumber = q.QuoteNumber;
            qw.status = q.Status;
            qw.totalPrice = q.GrandTotal != null ? q.GrandTotal : q.TotalPrice;
            qw.expirationDate = q.ExpirationDate;
            qw.createdDate = q.CreatedDate;
            qw.lineCount = q.QuoteLineItems != null ? q.QuoteLineItems.size() : 0;
            qw.origin = (q.Name != null && q.Name.containsIgnoreCase('Portal')) ? 'customer' : 'vendor';
            results.add(qw);
        }
        return results;
    }

    @AuraEnabled(cacheable=true)
    public static QuoteDetailWrapper getQuoteDetail(Id quoteId) {
        Quote q = [
            SELECT Id, Name, QuoteNumber, Status, TotalPrice, GrandTotal,
                   ExpirationDate, CreatedDate, Description,
                   (SELECT Id, Product2.Name, Product2.DisplayUrl, Quantity,
                           UnitPrice, TotalPrice, Discount, Description
                    FROM QuoteLineItems ORDER BY Product2.Name)
            FROM Quote WHERE Id = :quoteId LIMIT 1
        ];

        QuoteDetailWrapper detail = new QuoteDetailWrapper();
        detail.id = q.Id;
        detail.name = q.Name;
        detail.quoteNumber = q.QuoteNumber;
        detail.status = q.Status;
        detail.totalPrice = q.GrandTotal != null ? q.GrandTotal : q.TotalPrice;
        detail.expirationDate = q.ExpirationDate;
        detail.createdDate = q.CreatedDate;
        detail.description = q.Description;
        detail.lines = new List<QuoteLineWrapper>();
        if (q.QuoteLineItems != null) {
            for (QuoteLineItem qli : q.QuoteLineItems) {
                QuoteLineWrapper lw = new QuoteLineWrapper();
                lw.id = qli.Id;
                lw.productName = qli.Product2.Name;
                lw.imageUrl = qli.Product2.DisplayUrl;
                lw.quantity = qli.Quantity;
                lw.unitPrice = qli.UnitPrice;
                lw.totalPrice = qli.TotalPrice;
                lw.discount = qli.Discount;
                lw.attributes = qli.Description;
                detail.lines.add(lw);
            }
        }
        return detail;
    }

    public class CartItem {
        @AuraEnabled public Id productId;
        @AuraEnabled public Integer quantity;
        @AuraEnabled public String attributes;
        @AuraEnabled public Decimal discount;
    }

    public class QuoteWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String quoteNumber;
        @AuraEnabled public String status;
        @AuraEnabled public Decimal totalPrice;
        @AuraEnabled public Date expirationDate;
        @AuraEnabled public Datetime createdDate;
        @AuraEnabled public Integer lineCount;
        @AuraEnabled public String origin;
    }

    public class AccountInfoWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String phone;
        @AuraEnabled public String website;
        @AuraEnabled public String industry;
        @AuraEnabled public String billingStreet;
        @AuraEnabled public String billingCity;
        @AuraEnabled public String billingState;
        @AuraEnabled public String billingPostalCode;
        @AuraEnabled public String billingCountry;
        @AuraEnabled public String shippingStreet;
        @AuraEnabled public String shippingCity;
        @AuraEnabled public String shippingState;
        @AuraEnabled public String shippingPostalCode;
        @AuraEnabled public String shippingCountry;
        @AuraEnabled public String ownerName;
        @AuraEnabled public String ownerEmail;
        @AuraEnabled public Integer numberOfEmployees;
        @AuraEnabled public Decimal annualRevenue;
        @AuraEnabled public String description;
        @AuraEnabled public Integer totalQuotes;
    }

    public class QuoteDetailWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String quoteNumber;
        @AuraEnabled public String status;
        @AuraEnabled public Decimal totalPrice;
        @AuraEnabled public Date expirationDate;
        @AuraEnabled public Datetime createdDate;
        @AuraEnabled public String description;
        @AuraEnabled public List<QuoteLineWrapper> lines;
    }

    public class QuoteLineWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String productName;
        @AuraEnabled public String imageUrl;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public Decimal unitPrice;
        @AuraEnabled public Decimal totalPrice;
        @AuraEnabled public Decimal discount;
        @AuraEnabled public String attributes;
    }
}
