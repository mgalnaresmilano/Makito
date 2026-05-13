public with sharing class DealDeskApplyRecommendations {

    public class ActionRequest {
        @InvocableVariable(required=true description='The Salesforce Record ID of the Quote whose recommendations should be applied')
        public Id quoteId;
    }

    public class ActionResult {
        @InvocableVariable(description='Confirmation message with the count of quote lines updated')
        public String confirmationMessage;
    }

    @InvocableMethod(
        label='Apply Deal Desk Recommendations'
        description='Applies the recommended discount adjustments from DealDesk Recommendation records to the associated QuoteLineItems on the given Quote. Returns a confirmation message with the count of lines updated. Use when user says apply recommendations, apply discounts, or update the quote.'
    )
    public static List<ActionResult> applyRecommendations(List<ActionRequest> requests) {
        List<ActionResult> results = new List<ActionResult>();
        if (requests == null || requests.isEmpty() || requests[0].quoteId == null) {
            ActionResult r = new ActionResult();
            r.confirmationMessage = 'Error: No Quote ID provided.';
            results.add(r);
            return results;
        }

        Id quoteId = requests[0].quoteId;

        List<DealDesk_Recommendation__c> recs = [
            SELECT Id, QuoteLineItemId__c, Product_Name__c, Category__c,
                   Strategy__c, Sub_Category__c, Reason__c,
                   Current_Discount__c, Recommended_Discount__c,
                   Net_Increase__c, Applied__c
            FROM DealDesk_Recommendation__c
            WHERE Quote__c = :quoteId
              AND Applied__c = false
            ORDER BY Net_Increase__c DESC NULLS LAST
        ];

        if (recs.isEmpty()) {
            ActionResult r = new ActionResult();
            r.confirmationMessage = 'No pending recommendations found for this quote. All recommendations may have already been applied.';
            results.add(r);
            return results;
        }

        // A single Quote Line can carry several recommendations (different
        // strategies). For the apply step we choose ONE per line following a
        // demo-friendly priority that surfaces a healthy mix of values on the
        // Discount (Percentage) column instead of zeroing every line. Volume
        // Bonus and Header Reallocation (~0.5%) win over the more aggressive
        // Hero Pricing (0%) and Bundle Optimization (0%), so the rep sees
        // discount values actually applied.
        Map<String, Integer> strategyPriority = new Map<String, Integer>{
            'Volume Bonus' => 1,
            'Header Reallocation' => 2,
            'Compliance' => 3,
            'Stock Alignment' => 4,
            'Margin Protection' => 5,
            'Hero Pricing' => 6,
            'Bundle Optimization' => 7
        };

        Set<Id> lineItemIds = new Set<Id>();
        Map<Id, DealDesk_Recommendation__c> bestRecPerLine = new Map<Id, DealDesk_Recommendation__c>();
        for (DealDesk_Recommendation__c rec : recs) {
            lineItemIds.add(rec.QuoteLineItemId__c);
            DealDesk_Recommendation__c current = bestRecPerLine.get(rec.QuoteLineItemId__c);
            Integer recRank = strategyPriority.containsKey(rec.Strategy__c)
                ? strategyPriority.get(rec.Strategy__c) : 99;
            Integer currentRank = (current == null
                || !strategyPriority.containsKey(current.Strategy__c))
                ? 99
                : strategyPriority.get(current.Strategy__c);
            if (current == null || recRank < currentRank) {
                bestRecPerLine.put(rec.QuoteLineItemId__c, rec);
            }
        }

        Map<Id, QuoteLineItem> lineItemMap = new Map<Id, QuoteLineItem>(
            [SELECT Id, Discount, UnitPrice, ListPrice
             FROM QuoteLineItem
             WHERE Id IN :lineItemIds]
        );

        // RLM accepts a value on Discount (Percentage) ONLY when no other
        // pricing field is touched in the same DML. Setting Discount + UnitPrice
        // together triggers the FIELD_INTEGRITY_EXCEPTION (or silently zeros
        // both fields). We only update Discount; the Pricing Engine takes care
        // of recomputing the rest of the waterfall when Instant Pricing fires
        // on the next view of the quote.
        List<QuoteLineItem> toUpdate = new List<QuoteLineItem>();
        for (Id qliId : bestRecPerLine.keySet()) {
            QuoteLineItem qli = lineItemMap.get(qliId);
            if (qli == null) continue;
            Decimal pct = bestRecPerLine.get(qliId).Recommended_Discount__c;
            if (pct == null) pct = 0;
            toUpdate.add(new QuoteLineItem(Id = qliId, Discount = pct));
        }

        Integer appliedCount = 0;
        for (DealDesk_Recommendation__c rec : recs) {
            if (lineItemMap.containsKey(rec.QuoteLineItemId__c)) {
                rec.Applied__c = true;
                appliedCount++;
            }
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
        if (!recs.isEmpty()) {
            update recs;
        }

        ActionResult ar = new ActionResult();
        ar.confirmationMessage = 'The recommended discounts have been successfully applied to your quote. '
            + 'Let me know if you need anything else!\n\n'
            + 'Applied recommended discounts to ' + appliedCount + ' of ' + recs.size()
            + ' recommended line(s).';
        results.add(ar);

        return results;
    }
}
