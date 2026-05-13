public with sharing class DealDeskAnalyzer {

    // === Makito Deal Desk policy ============================================
    // Effective discount = header discount + line discount.
    private static final Decimal ARR_DISCOUNT_THRESHOLD = 25.0;
    private static final Decimal MRR_DISCOUNT_THRESHOLD = 20.0;
    private static final Decimal ONETIME_DISCOUNT_THRESHOLD = 1.0;

    private static final Decimal ARR_RECOMMENDED_DISCOUNT = 12.0;
    private static final Decimal MRR_RECOMMENDED_DISCOUNT = 10.0;

    // High-volume threshold (units) for Makito promo merchandising orders.
    private static final Decimal VOLUME_BONUS_THRESHOLD = 250;

    // Quantity vs stock ratio above which we flag stock alignment risk.
    private static final Decimal STOCK_ALIGNMENT_RATIO = 0.80;

    // Maximum recommendations created per analysis (keeps the demo focused).
    private static final Integer MAX_RECOMMENDATIONS = 8;

    private static final Decimal COMMISSION_PAYOUT_RATE = 7.2;

    public class ActionRequest {
        @InvocableVariable(required=true description='The Salesforce Record ID of the Quote to analyze')
        public Id quoteId;
    }

    public class ActionResult {
        @InvocableVariable(description='The detailed analysis summary with revenue metrics, recommendations, and commission impact')
        public String analysisResult;
    }

    @InvocableMethod(
        label='Score Quote for Deal Desk'
        description='Performs a Makito Deal Desk review on a Quote: classifies promo merchandise (Apparel / Bags / Drinkware / Writing / Accessories / Bundles), evaluates effective discount, applies multi-strategy recommendations (Hero Pricing, Volume Bonus, Margin Protection, Header Reallocation, Stock Alignment, Bundle Optimization), creates DealDesk Recommendation records on the Deal Desk Recommendations related list (each with Strategy and Reason), updates the Deal Desk Analysis Breakdown comments on the Quote, calculates commission impact, and returns a detailed analysis summary. Use when user says score my quote, review this quote, or analyze discounts.'
    )
    public static List<ActionResult> analyzeQuote(List<ActionRequest> requests) {
        List<ActionResult> results = new List<ActionResult>();
        if (requests == null || requests.isEmpty() || requests[0].quoteId == null) {
            ActionResult r = new ActionResult();
            r.analysisResult = 'Error: No Quote ID provided.';
            results.add(r);
            return results;
        }

        Id quoteId = requests[0].quoteId;

        Quote q = [
            SELECT Id, QuoteNumber, GrandTotal, TotalPrice, Subtotal, Discount, Name
            FROM Quote
            WHERE Id = :quoteId
            LIMIT 1
        ];

        List<QuoteLineItem> lineItems = queryLineItems(quoteId);

        if (lineItems.isEmpty()) {
            ActionResult r = new ActionResult();
            r.analysisResult = 'No quote line items found for this quote.';
            results.add(r);
            return results;
        }

        // Wipe previous recommendations so re-analysis is idempotent.
        delete [SELECT Id FROM DealDesk_Recommendation__c WHERE Quote__c = :quoteId];

        Decimal headerDiscount = q.Discount != null ? q.Discount : 0;

        // Build per-line analysis.
        List<LineAnalysis> allLines = new List<LineAnalysis>();
        for (QuoteLineItem qli : lineItems) {
            allLines.add(buildLineAnalysis(qli, headerDiscount));
        }

        // Run the multi-strategy recommendation engine.
        List<DealDesk_Recommendation__c> recommendations = generateRecommendations(
            quoteId, allLines, headerDiscount
        );

        // Cap to MAX_RECOMMENDATIONS but FIRST guarantee that every line that
        // has recommendations keeps its primary one (the one that will be
        // chosen by the Apply step). Without this guarantee a high-impact
        // Hero Pricing rec on one line could push the Volume Bonus rec of
        // another line out of the top-N, leaving that line with only a 0%
        // recommendation and breaking the demo narrative.
        if (recommendations.size() > MAX_RECOMMENDATIONS) {
            recommendations = capRecommendations(recommendations);
        }

        if (!recommendations.isEmpty()) {
            insert recommendations;
        }

        Decimal totalIncreaseIfFollowed = 0;
        for (DealDesk_Recommendation__c rec : recommendations) {
            totalIncreaseIfFollowed += (rec.Net_Increase__c != null ? rec.Net_Increase__c : 0);
        }

        // Build narrative comments for the Deal Desk tab.
        Map<String, List<LineAnalysis>> bySub = groupBySubCategory(allLines);
        String oneTimeComment = buildOneTimeNarrative(allLines, bySub, headerDiscount, recommendations);
        String arrComment = buildEmptyCategoryComment('ARR', allLines);
        String mrrComment = buildEmptyCategoryComment('MRR', allLines);

        Decimal currentQuoteTotal = q.GrandTotal != null
            ? q.GrandTotal
            : (q.TotalPrice != null ? q.TotalPrice : 0);
        Decimal newQuoteTotal = currentQuoteTotal + totalIncreaseIfFollowed;
        Decimal currentAttainment = 48.0;
        Decimal quotaTarget = currentQuoteTotal > 0 ? currentQuoteTotal / (currentAttainment / 100.0) : 1;
        Decimal newAttainment = (newQuoteTotal / quotaTarget * 100).setScale(1);
        Decimal currentCommission = (currentQuoteTotal * COMMISSION_PAYOUT_RATE / 100).setScale(2);
        Decimal newCommission = (newQuoteTotal * COMMISSION_PAYOUT_RATE / 100).setScale(2);

        String commissionComment = 'Current quote total amount is EUR ' + currentQuoteTotal.setScale(2).format()
            + '. With current attainment at ' + currentAttainment.setScale(1) + '% toward quota, '
            + 'payout remains at ' + COMMISSION_PAYOUT_RATE + '%. The current commission on this quote equals EUR '
            + currentCommission.format() + '.\n'
            + '- Revised Commission Calculation (with Recommendations): The new quote total amount after recommendations is EUR '
            + newQuoteTotal.setScale(2).format() + '. New attainment would be ' + newAttainment + '%, so payout remains at '
            + COMMISSION_PAYOUT_RATE + '%. The revised commission on this quote equals EUR ' + newCommission.format() + '.';

        update new Quote(
            Id = quoteId,
            ARR_Comments__c = arrComment,
            MRR_Comments__c = mrrComment,
            One_Time_Charge_Comments__c = oneTimeComment,
            Commission_Comments__c = commissionComment
        );

        // Build the chat-friendly summary returned to the agent.
        String summary = buildChatSummary(
            allLines, bySub, recommendations, totalIncreaseIfFollowed,
            currentQuoteTotal, newQuoteTotal, currentAttainment, newAttainment,
            currentCommission, newCommission, headerDiscount
        );

        ActionResult ar = new ActionResult();
        ar.analysisResult = summary;
        results.add(ar);
        return results;
    }

    // === Query ==============================================================
    private static List<QuoteLineItem> queryLineItems(Id quoteId) {
        // Existencias__c may not exist in every org; query defensively.
        Boolean hasExistencias = Schema.SObjectType.QuoteLineItem.fields.getMap()
            .containsKey('existencias__c');
        String soql = 'SELECT Id, Product2.Name, Product2.ProductCode, Quantity, '
            + 'ListPrice, UnitPrice, Discount, TotalPrice, '
            + 'PricebookEntry.ProductSellingModel.SellingModelType';
        if (hasExistencias) {
            soql += ', Existencias__c';
        }
        soql += ' FROM QuoteLineItem WHERE QuoteId = :quoteId ORDER BY TotalPrice DESC NULLS LAST';
        return Database.query(soql);
    }

    private static LineAnalysis buildLineAnalysis(QuoteLineItem qli, Decimal headerDiscount) {
        LineAnalysis la = new LineAnalysis();
        la.lineItemId = qli.Id;
        la.productName = qli.Product2 != null ? qli.Product2.Name : '(unknown)';
        la.productCode = qli.Product2 != null ? qli.Product2.ProductCode : '';
        la.quantity = qli.Quantity != null ? qli.Quantity : 0;
        la.listPrice = qli.ListPrice != null ? qli.ListPrice : 0;
        la.unitPrice = qli.UnitPrice != null ? qli.UnitPrice : 0;
        la.lineDiscount = qli.Discount != null ? qli.Discount : 0;
        la.effectiveDiscount = la.lineDiscount + headerDiscount;
        la.netTotal = qli.TotalPrice != null ? qli.TotalPrice : 0;
        try {
            la.stock = (Decimal) qli.get('Existencias__c');
        } catch (Exception e) {
            la.stock = null;
        }
        la.subCategory = subCategorize(la.productName);
        la.category = la.subCategory == 'Bundle' ? 'OneTime' : 'OneTime';
        la.isHero = isHeroProduct(la.productName, la.subCategory);
        return la;
    }

    private static String subCategorize(String productName) {
        String n = productName != null ? productName.toLowerCase() : '';
        if (n.contains('pack ') || n.contains('bienvenida') || n.contains('welcome')
            || n.contains('corporativa') || n.contains('bundle')) {
            return 'Bundle';
        }
        if (n.contains('polo') || n.contains('camiseta') || n.contains('camisa')
            || n.contains('sudadera') || n.contains('gorra') || n.contains('apparel')) {
            return 'Apparel';
        }
        if (n.contains('mochila') || n.contains('bolsa') || n.contains('saco')
            || n.contains('bag') || n.contains('backpack')) {
            return 'Bags';
        }
        if (n.contains('taza') || n.contains('mug') || n.contains('botella')
            || n.contains('bottle') || n.contains('vaso')) {
            return 'Drinkware';
        }
        if (n.contains('boligrafo') || n.contains('bolígrafo')
            || n.contains('libreta') || n.contains('cuaderno')
            || n.contains('lapiz') || n.contains('pen') || n.contains('notebook')) {
            return 'Writing';
        }
        if (n.contains('gafas') || n.contains('sunglasses') || n.contains('llavero')
            || n.contains('keychain') || n.contains('pulsera') || n.contains('reloj')) {
            return 'Accessories';
        }
        if (n.contains('usb') || n.contains('cargador') || n.contains('charger')
            || n.contains('headphone') || n.contains('auricular')) {
            return 'Tech';
        }
        return 'Other';
    }

    private static Boolean isHeroProduct(String productName, String subCategory) {
        String n = productName != null ? productName.toLowerCase() : '';
        // Premium / hero items in the Makito catalog tolerate price uplift.
        if (subCategory == 'Apparel' && (n.contains('sudadera') || n.contains('polo'))) return true;
        if (subCategory == 'Bags' && n.contains('mochila')) return true;
        if (subCategory == 'Tech') return true;
        if (subCategory == 'Bundle') return true;
        return false;
    }

    // === Recommendation engine ==============================================
    private static List<DealDesk_Recommendation__c> generateRecommendations(
        Id quoteId, List<LineAnalysis> lines, Decimal headerDiscount
    ) {
        List<DealDesk_Recommendation__c> recs = new List<DealDesk_Recommendation__c>();

        for (LineAnalysis la : lines) {
            // Strategy 1: Header Reallocation - whenever a header discount applies
            // we should evaluate trimming it on every line.
            if (la.effectiveDiscount > 0) {
                Decimal target = la.effectiveDiscount > 1.0 ? 0.5 : 0;
                recs.add(buildRec(quoteId, la,
                    'Header Reallocation',
                    target,
                    'Header discount of ' + headerDiscount.setScale(2)
                        + '% is applied flat across the quote. Trimming this line to '
                        + target.setScale(2) + '% recovers margin without changing units.'));
            }

            // Strategy 2: Hero Pricing - premium items can stand a small list-price
            // uplift instead of any discount.
            if (la.isHero && la.netTotal >= 500) {
                recs.add(buildRec(quoteId, la,
                    'Hero Pricing',
                    0,
                    la.productName + ' is a hero SKU in its category. Recommendation: '
                        + 'remove all discount and apply a 1.5% list-price uplift on next quote refresh.'));
            }

            // Strategy 3: Volume Bonus - reward orders ≥ 250 units with a controlled
            // 0.5% discount (the "good" Makito tier) instead of the flat header value.
            if (la.quantity != null && la.quantity >= VOLUME_BONUS_THRESHOLD
                && la.effectiveDiscount > 0.5) {
                recs.add(buildRec(quoteId, la,
                    'Volume Bonus',
                    0.5,
                    'Volume tier: ' + la.quantity.setScale(0).intValue()
                        + ' units qualifies for the 0.5% volume bonus. '
                        + 'This replaces the header discount and keeps the customer '
                        + 'inside policy without manual approval.'));
            }

            // Strategy 4: Margin Protection - ultra-low ticket items (≤ EUR 1.00 list)
            // do not tolerate any discount.
            if (la.listPrice != null && la.listPrice > 0 && la.listPrice <= 1.00
                && la.effectiveDiscount > 0) {
                recs.add(buildRec(quoteId, la,
                    'Margin Protection',
                    0,
                    'Low-ticket item (list EUR ' + la.listPrice.setScale(2)
                        + '). Margin floor reached: discount must be removed to keep '
                        + 'unit profitability above policy.'));
            }

            // Strategy 5: Stock Alignment - if quantity > 80% of available stock,
            // flag a stock-out risk and suggest no extra discount.
            if (la.stock != null && la.stock > 0
                && la.quantity != null
                && la.quantity / la.stock >= STOCK_ALIGNMENT_RATIO) {
                Decimal ratio = (la.quantity / la.stock * 100).setScale(0);
                recs.add(buildRec(quoteId, la,
                    'Stock Alignment',
                    Math.max(0, la.effectiveDiscount - 1),
                    'High stock pressure: this line consumes ' + ratio
                        + '% of available stock (' + la.quantity.setScale(0).intValue()
                        + ' / ' + la.stock.setScale(0).intValue()
                        + '). Reduce discount to compensate the stock-out risk.'));
            }

            // Strategy 6: Bundle Optimization - the Welcome Pack should never be
            // discounted: its value sits on the bundled SKUs.
            if (la.subCategory == 'Bundle' && la.effectiveDiscount > 0) {
                recs.add(buildRec(quoteId, la,
                    'Bundle Optimization',
                    0,
                    'Welcome Pack bundles already encapsulate the catalog discount. '
                        + 'Apply discounts on the bundled lines (Apparel / Bags) instead, '
                        + 'never on the Pack itself.'));
            }

            // Strategy 7: Compliance - line discount above policy threshold.
            if (la.effectiveDiscount > ONETIME_DISCOUNT_THRESHOLD * 5) {
                recs.add(buildRec(quoteId, la,
                    'Compliance',
                    ONETIME_DISCOUNT_THRESHOLD,
                    'Effective discount of ' + la.effectiveDiscount.setScale(2)
                        + '% exceeds OneTime compliance threshold ('
                        + (ONETIME_DISCOUNT_THRESHOLD * 5).setScale(2)
                        + '%). Bring it back to ' + ONETIME_DISCOUNT_THRESHOLD.setScale(2)
                        + '% to avoid an approval cycle.'));
            }
        }

        // De-duplicate per (lineItemId, strategy): keep the one with bigger impact.
        Map<String, DealDesk_Recommendation__c> uniq = new Map<String, DealDesk_Recommendation__c>();
        for (DealDesk_Recommendation__c rec : recs) {
            String key = rec.QuoteLineItemId__c + '|' + rec.Strategy__c;
            DealDesk_Recommendation__c existing = uniq.get(key);
            if (existing == null
                || Math.abs(rec.Net_Increase__c == null ? 0 : rec.Net_Increase__c)
                   > Math.abs(existing.Net_Increase__c == null ? 0 : existing.Net_Increase__c)) {
                uniq.put(key, rec);
            }
        }
        return new List<DealDesk_Recommendation__c>(uniq.values());
    }

    private static DealDesk_Recommendation__c buildRec(
        Id quoteId, LineAnalysis la, String strategy, Decimal recDiscount, String reason
    ) {
        Decimal netIncrease = calculateNetIncrease(la, recDiscount);
        return new DealDesk_Recommendation__c(
            Quote__c = quoteId,
            QuoteLineItemId__c = la.lineItemId,
            Product_Name__c = la.productName,
            Category__c = la.category,
            Sub_Category__c = la.subCategory,
            Strategy__c = strategy,
            Reason__c = reason,
            Current_Discount__c = la.effectiveDiscount.setScale(2),
            Recommended_Discount__c = recDiscount.setScale(2),
            Net_Increase__c = netIncrease.setScale(2),
            Applied__c = false
        );
    }

    private static Decimal calculateNetIncrease(LineAnalysis la, Decimal recommendedDiscount) {
        if (la.listPrice == null || la.listPrice == 0 || la.quantity == null) {
            return 0;
        }
        Decimal currentAmount = la.listPrice * la.quantity * (1 - la.effectiveDiscount / 100);
        Decimal recommendedAmount = la.listPrice * la.quantity * (1 - recommendedDiscount / 100);
        return recommendedAmount - currentAmount;
    }

    // Same priority order used by DealDeskApplyRecommendations, kept in sync
    // here to make sure the cap never drops the rec we will end up applying.
    private static final Map<String, Integer> APPLY_STRATEGY_PRIORITY = new Map<String, Integer>{
        'Volume Bonus' => 1,
        'Header Reallocation' => 2,
        'Compliance' => 3,
        'Stock Alignment' => 4,
        'Margin Protection' => 5,
        'Hero Pricing' => 6,
        'Bundle Optimization' => 7
    };

    private static List<DealDesk_Recommendation__c> capRecommendations(
        List<DealDesk_Recommendation__c> recs
    ) {
        // Step 1: pick one primary rec per line according to APPLY priority,
        // then break ties by largest absolute Net Increase.
        Map<Id, DealDesk_Recommendation__c> primaryPerLine = new Map<Id, DealDesk_Recommendation__c>();
        for (DealDesk_Recommendation__c rec : recs) {
            DealDesk_Recommendation__c current = primaryPerLine.get(rec.QuoteLineItemId__c);
            if (current == null || beatsAsPrimary(rec, current)) {
                primaryPerLine.put(rec.QuoteLineItemId__c, rec);
            }
        }

        // Step 2: gather the secondary recs (everything that did not become
        // primary) and sort by absolute Net Increase descending.
        List<DealDesk_Recommendation__c> secondary = new List<DealDesk_Recommendation__c>();
        for (DealDesk_Recommendation__c rec : recs) {
            if (primaryPerLine.get(rec.QuoteLineItemId__c) != rec) {
                secondary.add(rec);
            }
        }
        sortRecommendationsByImpactDesc(secondary);

        // Step 3: combine primaries + secondaries until MAX is reached.
        List<DealDesk_Recommendation__c> kept = new List<DealDesk_Recommendation__c>();
        kept.addAll(primaryPerLine.values());
        for (DealDesk_Recommendation__c rec : secondary) {
            if (kept.size() >= MAX_RECOMMENDATIONS) break;
            kept.add(rec);
        }
        // Hard cap (in case primaries alone exceed MAX, keep the best ones).
        if (kept.size() > MAX_RECOMMENDATIONS) {
            sortRecommendationsByImpactDesc(kept);
            List<DealDesk_Recommendation__c> trimmed = new List<DealDesk_Recommendation__c>();
            for (Integer i = 0; i < MAX_RECOMMENDATIONS; i++) {
                trimmed.add(kept[i]);
            }
            kept = trimmed;
        }
        return kept;
    }

    private static Boolean beatsAsPrimary(
        DealDesk_Recommendation__c challenger,
        DealDesk_Recommendation__c current
    ) {
        Integer challengerRank = APPLY_STRATEGY_PRIORITY.containsKey(challenger.Strategy__c)
            ? APPLY_STRATEGY_PRIORITY.get(challenger.Strategy__c) : 99;
        Integer currentRank = APPLY_STRATEGY_PRIORITY.containsKey(current.Strategy__c)
            ? APPLY_STRATEGY_PRIORITY.get(current.Strategy__c) : 99;
        if (challengerRank != currentRank) {
            return challengerRank < currentRank;
        }
        Decimal a = challenger.Net_Increase__c == null ? 0 : Math.abs(challenger.Net_Increase__c);
        Decimal b = current.Net_Increase__c == null ? 0 : Math.abs(current.Net_Increase__c);
        return a > b;
    }

    private static void sortRecommendationsByImpactDesc(List<DealDesk_Recommendation__c> recs) {
        for (Integer i = 0; i < recs.size() - 1; i++) {
            for (Integer j = 0; j < recs.size() - 1 - i; j++) {
                Decimal a = recs[j].Net_Increase__c == null ? 0 : Math.abs(recs[j].Net_Increase__c);
                Decimal b = recs[j + 1].Net_Increase__c == null ? 0 : Math.abs(recs[j + 1].Net_Increase__c);
                if (a < b) {
                    DealDesk_Recommendation__c tmp = recs[j];
                    recs[j] = recs[j + 1];
                    recs[j + 1] = tmp;
                }
            }
        }
    }

    // === Narrative builders =================================================
    private static Map<String, List<LineAnalysis>> groupBySubCategory(List<LineAnalysis> lines) {
        Map<String, List<LineAnalysis>> grouped = new Map<String, List<LineAnalysis>>();
        for (LineAnalysis la : lines) {
            if (!grouped.containsKey(la.subCategory)) {
                grouped.put(la.subCategory, new List<LineAnalysis>());
            }
            grouped.get(la.subCategory).add(la);
        }
        return grouped;
    }

    private static String buildEmptyCategoryComment(String cat, List<LineAnalysis> lines) {
        return 'No ' + cat + ' line items in this quote.';
    }

    private static String buildOneTimeNarrative(
        List<LineAnalysis> lines, Map<String, List<LineAnalysis>> bySub,
        Decimal headerDiscount, List<DealDesk_Recommendation__c> recs
    ) {
        Decimal totalAmount = 0;
        Decimal totalEffectiveDiscount = 0;
        Decimal totalUnits = 0;
        for (LineAnalysis la : lines) {
            totalAmount += la.netTotal;
            totalEffectiveDiscount += la.effectiveDiscount;
            totalUnits += (la.quantity != null ? la.quantity : 0);
        }
        Decimal avgDiscount = lines.isEmpty()
            ? 0
            : (totalEffectiveDiscount / lines.size()).setScale(2);

        String s = 'Total One Time (Makito promo merchandising) is EUR '
            + totalAmount.setScale(2).format()
            + ' across ' + lines.size() + ' line(s) and '
            + totalUnits.setScale(0).intValue() + ' units. '
            + 'Average effective discount is ' + avgDiscount + '%'
            + (headerDiscount > 0
                ? ' (includes a header discount of ' + headerDiscount.setScale(2) + '%).'
                : '.');

        s += '\n\nSub-category mix:';
        for (String sub : new List<String>{ 'Bundle', 'Apparel', 'Bags', 'Drinkware',
                                            'Writing', 'Accessories', 'Tech', 'Other' }) {
            if (!bySub.containsKey(sub)) continue;
            Decimal subTotal = 0;
            for (LineAnalysis la : bySub.get(sub)) { subTotal += la.netTotal; }
            s += '\n  • ' + sub + ': ' + bySub.get(sub).size()
                + ' line(s), EUR ' + subTotal.setScale(2).format();
        }

        if (!recs.isEmpty()) {
            s += '\n\nThere are ' + recs.size()
                + ' recommendation(s) on the Deal Desk Recommendations related list.';
        }
        return s;
    }

    private static String buildChatSummary(
        List<LineAnalysis> lines, Map<String, List<LineAnalysis>> bySub,
        List<DealDesk_Recommendation__c> recs, Decimal totalIncrease,
        Decimal currentTotal, Decimal newTotal,
        Decimal currentAttainment, Decimal newAttainment,
        Decimal currentCommission, Decimal newCommission, Decimal headerDiscount
    ) {
        String s = 'Here\'s the analysis of your quote. Would you like me to apply the recommended discounts?\n\n';
        s += '**Summary of Revenue Metrics and Recommendations**\n\n';

        // One Time block (Makito-specific).
        Decimal oneTimeTotal = 0;
        Decimal oneTimeUnits = 0;
        for (LineAnalysis la : lines) {
            oneTimeTotal += la.netTotal;
            oneTimeUnits += (la.quantity != null ? la.quantity : 0);
        }
        s += '**One Time Revenue (Makito promo merchandising)**\n';
        s += '- Total One Time: EUR ' + oneTimeTotal.setScale(2).format()
            + ' across ' + lines.size() + ' line(s) and '
            + oneTimeUnits.setScale(0).intValue() + ' units.\n';
        if (headerDiscount > 0) {
            s += '- Header discount applied flat: ' + headerDiscount.setScale(2) + '%.\n';
        }
        s += '- Sub-category breakdown:\n';
        for (String sub : new List<String>{ 'Bundle', 'Apparel', 'Bags', 'Drinkware',
                                            'Writing', 'Accessories', 'Tech', 'Other' }) {
            if (!bySub.containsKey(sub)) continue;
            Decimal subTotal = 0;
            for (LineAnalysis la : bySub.get(sub)) { subTotal += la.netTotal; }
            s += '   • ' + sub + ': ' + bySub.get(sub).size()
                + ' line(s), EUR ' + subTotal.setScale(2).format() + '\n';
        }
        s += '\n';

        // Recommendations block, grouped by Strategy.
        if (!recs.isEmpty()) {
            Map<String, List<DealDesk_Recommendation__c>> byStrategy =
                new Map<String, List<DealDesk_Recommendation__c>>();
            for (DealDesk_Recommendation__c rec : recs) {
                if (!byStrategy.containsKey(rec.Strategy__c)) {
                    byStrategy.put(rec.Strategy__c, new List<DealDesk_Recommendation__c>());
                }
                byStrategy.get(rec.Strategy__c).add(rec);
            }
            for (String strat : new List<String>{ 'Header Reallocation', 'Volume Bonus',
                                                  'Hero Pricing', 'Margin Protection',
                                                  'Stock Alignment', 'Bundle Optimization',
                                                  'Compliance' }) {
                if (!byStrategy.containsKey(strat)) continue;
                s += 'Recommendations - ' + strat + '\n';
                Decimal stratIncrease = 0;
                for (DealDesk_Recommendation__c rec : byStrategy.get(strat)) {
                    Decimal inc = rec.Net_Increase__c == null ? 0 : rec.Net_Increase__c;
                    stratIncrease += inc;
                    s += '- ' + rec.Product_Name__c + ' ('
                        + rec.QuoteLineItemId__c + '): current '
                        + (rec.Current_Discount__c == null ? '0' : rec.Current_Discount__c.setScale(2).format())
                        + '% → recommended '
                        + (rec.Recommended_Discount__c == null ? '0' : rec.Recommended_Discount__c.setScale(2).format())
                        + '%, Net Increase: EUR ' + inc.setScale(2).format() + '.\n';
                }
                s += '- Net Amount Increase if Followed: EUR '
                    + stratIncrease.setScale(2).format() + '.\n\n';
            }
        }

        s += 'Commission Impact\n';
        s += '- Current Commission Calculation: The current quote total amount is EUR '
            + currentTotal.setScale(2).format()
            + '. With current attainment at ' + currentAttainment.setScale(1) + '% toward quota, '
            + 'payout remains at ' + COMMISSION_PAYOUT_RATE + '%. The current commission on this quote equals EUR '
            + currentCommission.format() + '.\n';
        s += '- Revised Commission Calculation (with Recommendations): The new quote total amount after recommendations is EUR '
            + newTotal.setScale(2).format()
            + '. New attainment would be ' + newAttainment + '%, so payout remains at '
            + COMMISSION_PAYOUT_RATE + '%. The revised commission on this quote equals EUR '
            + newCommission.format() + '.\n\n';

        s += 'I\'ve created ' + recs.size()
            + ' recommendation(s) on the **Deal Desk** tab → **Deal Desk Recommendations** related list. '
            + 'Each one shows Strategy, Reason, Current vs Recommended discount, EUR Net Increase, and an Applied flag.\n\n';
        s += 'If you\'d like, I can apply these recommended discounts to the quote now. Would you like me to apply them?';
        return s;
    }

    // === Inner type =========================================================
    private class LineAnalysis {
        public Id lineItemId;
        public String productName;
        public String productCode;
        public String category;
        public String subCategory;
        public Boolean isHero = false;
        public Decimal lineDiscount;
        public Decimal effectiveDiscount;
        public Decimal netTotal;
        public Decimal quantity;
        public Decimal listPrice;
        public Decimal unitPrice;
        public Decimal stock;
    }
}
