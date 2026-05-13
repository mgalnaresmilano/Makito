public with sharing class CeoQuoteDashboardController {

    @AuraEnabled(cacheable=true)
    public static DashboardPayload getDashboardData(String periodFilter) {
        DashboardPayload payload = new DashboardPayload();

        DateRange dr = resolveDateRange(periodFilter);
        Date startDate = dr.startDate;
        Date endDate = dr.endDate;
        Date prevStart = dr.prevStart;
        Date prevEnd = dr.prevEnd;

        List<Quote> currentQuotes = [
            SELECT Id, Name, QuoteNumber, Status, TotalPrice, GrandTotal,
                   ExpirationDate, CreatedDate, Discount,
                   Opportunity.StageName, Opportunity.IsClosed, Opportunity.IsWon,
                   Opportunity.Amount, Opportunity.CloseDate, Opportunity.Name,
                   Opportunity.Owner.Name, Opportunity.OwnerId,
                   (SELECT Id, Product2.Name, Product2.Family, Quantity,
                           UnitPrice, TotalPrice, Discount
                    FROM QuoteLineItems)
            FROM Quote
            WHERE CreatedDate >= :startDate AND CreatedDate <= :endDate
            ORDER BY CreatedDate DESC
        ];

        List<Quote> previousQuotes = [
            SELECT Id, GrandTotal, TotalPrice, Status,
                   Opportunity.IsClosed, Opportunity.IsWon
            FROM Quote
            WHERE CreatedDate >= :prevStart AND CreatedDate <= :prevEnd
        ];

        payload.summary = buildSummary(currentQuotes, previousQuotes);
        payload.statusDistribution = buildStatusDistribution(currentQuotes);
        payload.monthlyTrend = buildMonthlyTrend();
        payload.topProducts = buildTopProducts(currentQuotes);
        payload.repLeaderboard = buildRepLeaderboard(currentQuotes);
        payload.discountAnalysis = buildDiscountAnalysis(currentQuotes);
        payload.recentQuotes = buildRecentQuotes(currentQuotes);
        payload.quoteAging = buildQuoteAging(currentQuotes);

        return payload;
    }

    private static SummaryMetrics buildSummary(List<Quote> current, List<Quote> previous) {
        SummaryMetrics s = new SummaryMetrics();

        s.totalQuotes = current.size();
        s.prevTotalQuotes = previous.size();

        Decimal totalValue = 0;
        Decimal prevTotalValue = 0;
        Integer accepted = 0;
        Integer rejected = 0;
        Integer pending = 0;
        Integer prevAccepted = 0;
        Decimal totalDiscount = 0;
        Integer discountCount = 0;
        Decimal totalDays = 0;
        Integer closedCount = 0;

        for (Quote q : current) {
            Decimal val = q.GrandTotal != null ? q.GrandTotal : (q.TotalPrice != null ? q.TotalPrice : 0);
            totalValue += val;

            if (q.Status == 'Accepted' || q.Status == 'Approved' ||
                (q.Opportunity != null && q.Opportunity.IsWon)) {
                accepted++;
            } else if (q.Status == 'Rejected' || q.Status == 'Denied') {
                rejected++;
            } else {
                pending++;
            }

            if (q.QuoteLineItems != null) {
                for (QuoteLineItem qli : q.QuoteLineItems) {
                    if (qli.Discount != null && qli.Discount > 0) {
                        totalDiscount += qli.Discount;
                        discountCount++;
                    }
                }
            }

            if (q.Opportunity != null && q.Opportunity.IsClosed && q.CreatedDate != null && q.Opportunity.CloseDate != null) {
                Long daysBetween = q.CreatedDate.date().daysBetween(q.Opportunity.CloseDate);
                if (daysBetween >= 0) {
                    totalDays += daysBetween;
                    closedCount++;
                }
            }
        }

        for (Quote q : previous) {
            Decimal val = q.GrandTotal != null ? q.GrandTotal : (q.TotalPrice != null ? q.TotalPrice : 0);
            prevTotalValue += val;
            if (q.Status == 'Accepted' || q.Status == 'Approved' ||
                (q.Opportunity != null && q.Opportunity.IsWon)) {
                prevAccepted++;
            }
        }

        s.totalPipeline = totalValue;
        s.prevTotalPipeline = prevTotalValue;
        s.acceptedQuotes = accepted;
        s.rejectedQuotes = rejected;
        s.pendingQuotes = pending;
        s.winRate = s.totalQuotes > 0 ? (Decimal) accepted / s.totalQuotes * 100 : 0;
        s.prevWinRate = previous.size() > 0 ? (Decimal) prevAccepted / previous.size() * 100 : 0;
        s.avgDealSize = s.totalQuotes > 0 ? totalValue / s.totalQuotes : 0;
        s.avgDiscount = discountCount > 0 ? totalDiscount / discountCount : 0;
        s.avgDaysToClose = closedCount > 0 ? totalDays / closedCount : 0;

        Decimal acceptedValue = 0;
        for (Quote q : current) {
            if (q.Status == 'Accepted' || q.Status == 'Approved' ||
                (q.Opportunity != null && q.Opportunity.IsWon)) {
                acceptedValue += q.GrandTotal != null ? q.GrandTotal : (q.TotalPrice != null ? q.TotalPrice : 0);
            }
        }
        s.closedWonValue = acceptedValue;

        return s;
    }

    private static List<StatusSegment> buildStatusDistribution(List<Quote> quotes) {
        Map<String, StatusSegment> statusMap = new Map<String, StatusSegment>();
        Decimal grandTotal = 0;

        for (Quote q : quotes) {
            String st = q.Status != null ? q.Status : 'Unknown';
            Decimal val = q.GrandTotal != null ? q.GrandTotal : (q.TotalPrice != null ? q.TotalPrice : 0);
            grandTotal += val;

            if (!statusMap.containsKey(st)) {
                StatusSegment seg = new StatusSegment();
                seg.status = st;
                seg.count = 0;
                seg.totalValue = 0;
                statusMap.put(st, seg);
            }
            StatusSegment seg = statusMap.get(st);
            seg.count++;
            seg.totalValue += val;
        }

        List<StatusSegment> result = new List<StatusSegment>();
        for (StatusSegment seg : statusMap.values()) {
            seg.percentage = grandTotal > 0 ? seg.totalValue / grandTotal * 100 : 0;
            result.add(seg);
        }
        result.sort();
        return result;
    }

    private static List<MonthlyData> buildMonthlyTrend() {
        List<MonthlyData> months = new List<MonthlyData>();
        Date today = Date.today();
        Date twelveMonthsAgo = today.addMonths(-11).toStartOfMonth();

        List<AggregateResult> aggs = [
            SELECT CALENDAR_MONTH(CreatedDate) mo, CALENDAR_YEAR(CreatedDate) yr,
                   COUNT(Id) cnt, SUM(GrandTotal) total
            FROM Quote
            WHERE CreatedDate >= :twelveMonthsAgo
            GROUP BY CALENDAR_MONTH(CreatedDate), CALENDAR_YEAR(CreatedDate)
            ORDER BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
        ];

        Map<String, AggregateResult> aggMap = new Map<String, AggregateResult>();
        for (AggregateResult ar : aggs) {
            String key = String.valueOf(ar.get('yr')) + '-' + String.valueOf(ar.get('mo'));
            aggMap.put(key, ar);
        }

        List<AggregateResult> wonAggs = [
            SELECT CALENDAR_MONTH(CreatedDate) mo, CALENDAR_YEAR(CreatedDate) yr,
                   COUNT(Id) cnt
            FROM Quote
            WHERE CreatedDate >= :twelveMonthsAgo
                  AND (Status = 'Accepted' OR Status = 'Approved')
            GROUP BY CALENDAR_MONTH(CreatedDate), CALENDAR_YEAR(CreatedDate)
        ];

        Map<String, Integer> wonMap = new Map<String, Integer>();
        for (AggregateResult ar : wonAggs) {
            String key = String.valueOf(ar.get('yr')) + '-' + String.valueOf(ar.get('mo'));
            wonMap.put(key, (Integer) ar.get('cnt'));
        }

        for (Integer i = 0; i < 12; i++) {
            Date d = twelveMonthsAgo.addMonths(i);
            String key = String.valueOf(d.year()) + '-' + String.valueOf(d.month());
            MonthlyData md = new MonthlyData();
            md.monthLabel = getMonthLabel(d.month()) + ' ' + String.valueOf(d.year()).right(2);
            md.monthKey = key;

            if (aggMap.containsKey(key)) {
                AggregateResult ar = aggMap.get(key);
                md.quoteCount = (Integer) ar.get('cnt');
                md.totalValue = ar.get('total') != null ? (Decimal) ar.get('total') : 0;
            } else {
                md.quoteCount = 0;
                md.totalValue = 0;
            }
            md.wonCount = wonMap.containsKey(key) ? wonMap.get(key) : 0;
            months.add(md);
        }

        return months;
    }

    private static List<ProductMetric> buildTopProducts(List<Quote> quotes) {
        Map<String, ProductMetric> prodMap = new Map<String, ProductMetric>();

        for (Quote q : quotes) {
            if (q.QuoteLineItems == null) continue;
            for (QuoteLineItem qli : q.QuoteLineItems) {
                String name = qli.Product2 != null ? qli.Product2.Name : 'Sin Producto';
                if (!prodMap.containsKey(name)) {
                    ProductMetric pm = new ProductMetric();
                    pm.productName = name;
                    pm.family = qli.Product2 != null ? qli.Product2.Family : null;
                    pm.totalQuantity = 0;
                    pm.totalRevenue = 0;
                    pm.quoteAppearances = 0;
                    pm.avgDiscount = 0;
                    prodMap.put(name, pm);
                }
                ProductMetric pm = prodMap.get(name);
                pm.totalQuantity += qli.Quantity != null ? qli.Quantity : 0;
                pm.totalRevenue += qli.TotalPrice != null ? qli.TotalPrice : 0;
                pm.quoteAppearances++;
                if (qli.Discount != null) {
                    pm.avgDiscount += qli.Discount;
                }
            }
        }

        List<ProductMetric> result = new List<ProductMetric>();
        for (ProductMetric pm : prodMap.values()) {
            if (pm.quoteAppearances > 0) {
                pm.avgDiscount = pm.avgDiscount / pm.quoteAppearances;
            }
            result.add(pm);
        }
        result.sort();
        if (result.size() > 8) {
            List<ProductMetric> trimmed = new List<ProductMetric>();
            for (Integer i = 0; i < 8; i++) {
                trimmed.add(result[i]);
            }
            return trimmed;
        }
        return result;
    }

    private static List<RepMetric> buildRepLeaderboard(List<Quote> quotes) {
        Map<Id, RepMetric> repMap = new Map<Id, RepMetric>();

        for (Quote q : quotes) {
            if (q.Opportunity == null || q.Opportunity.OwnerId == null) continue;
            Id ownerId = q.Opportunity.OwnerId;
            if (!repMap.containsKey(ownerId)) {
                RepMetric rm = new RepMetric();
                rm.repName = q.Opportunity.Owner.Name;
                rm.repId = ownerId;
                rm.totalQuotes = 0;
                rm.totalValue = 0;
                rm.wonQuotes = 0;
                rm.wonValue = 0;
                repMap.put(ownerId, rm);
            }
            RepMetric rm = repMap.get(ownerId);
            rm.totalQuotes++;
            Decimal val = q.GrandTotal != null ? q.GrandTotal : (q.TotalPrice != null ? q.TotalPrice : 0);
            rm.totalValue += val;

            if (q.Status == 'Accepted' || q.Status == 'Approved' ||
                (q.Opportunity.IsWon)) {
                rm.wonQuotes++;
                rm.wonValue += val;
            }
        }

        List<RepMetric> result = new List<RepMetric>();
        for (RepMetric rm : repMap.values()) {
            rm.winRate = rm.totalQuotes > 0 ? (Decimal) rm.wonQuotes / rm.totalQuotes * 100 : 0;
            result.add(rm);
        }
        result.sort();
        if (result.size() > 6) {
            List<RepMetric> trimmed = new List<RepMetric>();
            for (Integer i = 0; i < 6; i++) {
                trimmed.add(result[i]);
            }
            return trimmed;
        }
        return result;
    }

    private static List<DiscountBucket> buildDiscountAnalysis(List<Quote> quotes) {
        Integer noDiscount = 0;
        Integer low = 0;
        Integer medium = 0;
        Integer high = 0;
        Integer veryHigh = 0;

        for (Quote q : quotes) {
            if (q.QuoteLineItems == null) continue;
            for (QuoteLineItem qli : q.QuoteLineItems) {
                Decimal d = qli.Discount != null ? qli.Discount : 0;
                if (d == 0) { noDiscount++; }
                else if (d <= 5) { low++; }
                else if (d <= 15) { medium++; }
                else if (d <= 25) { high++; }
                else { veryHigh++; }
            }
        }

        Integer total = noDiscount + low + medium + high + veryHigh;
        List<DiscountBucket> result = new List<DiscountBucket>();
        result.add(createBucket('Sin descuento', noDiscount, total));
        result.add(createBucket('1-5%', low, total));
        result.add(createBucket('6-15%', medium, total));
        result.add(createBucket('16-25%', high, total));
        result.add(createBucket('>25%', veryHigh, total));
        return result;
    }

    private static DiscountBucket createBucket(String label, Integer count, Integer total) {
        DiscountBucket b = new DiscountBucket();
        b.label = label;
        b.count = count;
        b.percentage = total > 0 ? (Decimal) count / total * 100 : 0;
        return b;
    }

    private static List<RecentQuoteRow> buildRecentQuotes(List<Quote> quotes) {
        List<RecentQuoteRow> rows = new List<RecentQuoteRow>();
        Integer limit_val = Math.min(quotes.size(), 15);
        for (Integer i = 0; i < limit_val; i++) {
            Quote q = quotes[i];
            RecentQuoteRow r = new RecentQuoteRow();
            r.id = q.Id;
            r.name = q.Name;
            r.quoteNumber = q.QuoteNumber;
            r.status = q.Status;
            r.totalValue = q.GrandTotal != null ? q.GrandTotal : q.TotalPrice;
            r.createdDate = q.CreatedDate;
            r.expirationDate = q.ExpirationDate;
            r.oppName = q.Opportunity != null ? q.Opportunity.Name : null;
            r.ownerName = q.Opportunity != null && q.Opportunity.Owner != null ? q.Opportunity.Owner.Name : null;
            r.lineCount = q.QuoteLineItems != null ? q.QuoteLineItems.size() : 0;
            r.discount = q.Discount;
            rows.add(r);
        }
        return rows;
    }

    private static List<AgingBucket> buildQuoteAging(List<Quote> quotes) {
        Integer lt7 = 0;
        Integer lt14 = 0;
        Integer lt30 = 0;
        Integer gt30 = 0;
        Date today = Date.today();

        for (Quote q : quotes) {
            if (q.Status == 'Accepted' || q.Status == 'Approved' ||
                q.Status == 'Rejected' || q.Status == 'Denied') continue;

            Integer age = q.CreatedDate.date().daysBetween(today);
            if (age <= 7) { lt7++; }
            else if (age <= 14) { lt14++; }
            else if (age <= 30) { lt30++; }
            else { gt30++; }
        }

        List<AgingBucket> result = new List<AgingBucket>();
        Integer total = lt7 + lt14 + lt30 + gt30;
        result.add(createAgingBucket('< 7 días', lt7, total, 'fresh'));
        result.add(createAgingBucket('7-14 días', lt14, total, 'normal'));
        result.add(createAgingBucket('15-30 días', lt30, total, 'aging'));
        result.add(createAgingBucket('> 30 días', gt30, total, 'stale'));
        return result;
    }

    private static AgingBucket createAgingBucket(String label, Integer count, Integer total, String severity) {
        AgingBucket b = new AgingBucket();
        b.label = label;
        b.count = count;
        b.percentage = total > 0 ? (Decimal) count / total * 100 : 0;
        b.severity = severity;
        return b;
    }

    private static DateRange resolveDateRange(String periodFilter) {
        DateRange dr = new DateRange();
        Date today = Date.today();

        if (periodFilter == 'THIS_MONTH') {
            dr.startDate = today.toStartOfMonth();
            dr.endDate = today;
            dr.prevStart = today.addMonths(-1).toStartOfMonth();
            dr.prevEnd = today.addMonths(-1).toStartOfMonth().addDays(Date.daysInMonth(today.addMonths(-1).year(), today.addMonths(-1).month()) - 1);
        } else if (periodFilter == 'THIS_QUARTER') {
            Integer qMonth = ((Math.mod(today.month() - 1, 3)) * -1) + today.month() - (Math.mod(today.month() - 1, 3));
            Integer quarterStartMonth = today.month() - Math.mod(today.month() - 1, 3);
            dr.startDate = Date.newInstance(today.year(), quarterStartMonth, 1);
            dr.endDate = today;
            Date prevQStart = dr.startDate.addMonths(-3);
            dr.prevStart = prevQStart;
            dr.prevEnd = dr.startDate.addDays(-1);
        } else if (periodFilter == 'THIS_YEAR') {
            dr.startDate = Date.newInstance(today.year(), 1, 1);
            dr.endDate = today;
            dr.prevStart = Date.newInstance(today.year() - 1, 1, 1);
            dr.prevEnd = Date.newInstance(today.year() - 1, 12, 31);
        } else {
            dr.startDate = today.addYears(-2);
            dr.endDate = today;
            dr.prevStart = today.addYears(-4);
            dr.prevEnd = today.addYears(-2);
        }

        return dr;
    }

    private static String getMonthLabel(Integer m) {
        List<String> labels = new List<String>{
            'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
            'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
        };
        return labels[m - 1];
    }

    public class DateRange {
        public Date startDate;
        public Date endDate;
        public Date prevStart;
        public Date prevEnd;
    }

    public class DashboardPayload {
        @AuraEnabled public SummaryMetrics summary;
        @AuraEnabled public List<StatusSegment> statusDistribution;
        @AuraEnabled public List<MonthlyData> monthlyTrend;
        @AuraEnabled public List<ProductMetric> topProducts;
        @AuraEnabled public List<RepMetric> repLeaderboard;
        @AuraEnabled public List<DiscountBucket> discountAnalysis;
        @AuraEnabled public List<RecentQuoteRow> recentQuotes;
        @AuraEnabled public List<AgingBucket> quoteAging;
    }

    public class SummaryMetrics {
        @AuraEnabled public Integer totalQuotes;
        @AuraEnabled public Integer prevTotalQuotes;
        @AuraEnabled public Decimal totalPipeline;
        @AuraEnabled public Decimal prevTotalPipeline;
        @AuraEnabled public Integer acceptedQuotes;
        @AuraEnabled public Integer rejectedQuotes;
        @AuraEnabled public Integer pendingQuotes;
        @AuraEnabled public Decimal winRate;
        @AuraEnabled public Decimal prevWinRate;
        @AuraEnabled public Decimal avgDealSize;
        @AuraEnabled public Decimal avgDiscount;
        @AuraEnabled public Decimal avgDaysToClose;
        @AuraEnabled public Decimal closedWonValue;
    }

    public class StatusSegment implements Comparable {
        @AuraEnabled public String status;
        @AuraEnabled public Integer count;
        @AuraEnabled public Decimal totalValue;
        @AuraEnabled public Decimal percentage;

        public Integer compareTo(Object other) {
            StatusSegment o = (StatusSegment) other;
            if (this.totalValue > o.totalValue) return -1;
            if (this.totalValue < o.totalValue) return 1;
            return 0;
        }
    }

    public class MonthlyData {
        @AuraEnabled public String monthLabel;
        @AuraEnabled public String monthKey;
        @AuraEnabled public Integer quoteCount;
        @AuraEnabled public Decimal totalValue;
        @AuraEnabled public Integer wonCount;
    }

    public class ProductMetric implements Comparable {
        @AuraEnabled public String productName;
        @AuraEnabled public String family;
        @AuraEnabled public Decimal totalQuantity;
        @AuraEnabled public Decimal totalRevenue;
        @AuraEnabled public Integer quoteAppearances;
        @AuraEnabled public Decimal avgDiscount;

        public Integer compareTo(Object other) {
            ProductMetric o = (ProductMetric) other;
            if (this.totalRevenue > o.totalRevenue) return -1;
            if (this.totalRevenue < o.totalRevenue) return 1;
            return 0;
        }
    }

    public class RepMetric implements Comparable {
        @AuraEnabled public String repName;
        @AuraEnabled public Id repId;
        @AuraEnabled public Integer totalQuotes;
        @AuraEnabled public Decimal totalValue;
        @AuraEnabled public Integer wonQuotes;
        @AuraEnabled public Decimal wonValue;
        @AuraEnabled public Decimal winRate;

        public Integer compareTo(Object other) {
            RepMetric o = (RepMetric) other;
            if (this.totalValue > o.totalValue) return -1;
            if (this.totalValue < o.totalValue) return 1;
            return 0;
        }
    }

    public class DiscountBucket {
        @AuraEnabled public String label;
        @AuraEnabled public Integer count;
        @AuraEnabled public Decimal percentage;
    }

    public class RecentQuoteRow {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String quoteNumber;
        @AuraEnabled public String status;
        @AuraEnabled public Decimal totalValue;
        @AuraEnabled public Datetime createdDate;
        @AuraEnabled public Date expirationDate;
        @AuraEnabled public String oppName;
        @AuraEnabled public String ownerName;
        @AuraEnabled public Integer lineCount;
        @AuraEnabled public Decimal discount;
    }

    public class AgingBucket {
        @AuraEnabled public String label;
        @AuraEnabled public Integer count;
        @AuraEnabled public Decimal percentage;
        @AuraEnabled public String severity;
    }
}
