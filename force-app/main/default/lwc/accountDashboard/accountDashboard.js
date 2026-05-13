import { LightningElement, api, wire } from 'lwc';
import getDashboardData from '@salesforce/apex/AccountDashboardController.getDashboardData';
import IGO_LOGO from '@salesforce/resourceUrl/igoPromoLogo';

const STAGE_ORDER = [
    'Prospecting',
    'Qualification',
    'Needs Analysis',
    'Value Proposition',
    'Id. Decision Makers',
    'Perception Analysis',
    'Proposal/Price Quote',
    'Negotiation/Review',
    'Closed Won',
    'Closed Lost'
];

const STAGE_COLORS = {
    'Prospecting': '#94a3b8',
    'Qualification': '#60a5fa',
    'Needs Analysis': '#818cf8',
    'Value Proposition': '#a78bfa',
    'Id. Decision Makers': '#c084fc',
    'Perception Analysis': '#e879f9',
    'Proposal/Price Quote': '#f472b6',
    'Negotiation/Review': '#fb923c',
    'Closed Won': '#4ade80',
    'Closed Lost': '#f87171',
    'Discovery': '#38bdf8'
};

export default class AccountDashboard extends LightningElement {
    @api recordId;

    logoUrl = IGO_LOGO;
    data;
    error;

    @wire(getDashboardData, { accountId: '$recordId' })
    wiredData({ data, error }) {
        if (data) {
            this.data = data;
            this.error = undefined;
        } else if (error) {
            this.error = error;
            this.data = undefined;
        }
    }

    get isLoading() {
        return !this.data && !this.error;
    }

    get accountName() {
        return this.data?.account?.Name ?? '';
    }

    get accountCity() {
        const a = this.data?.account;
        if (!a) return '';
        return [a.BillingCity, a.BillingCountry].filter(Boolean).join(', ');
    }

    get accountIndustry() {
        return this.data?.account?.Industry ?? '';
    }

    get accountRating() {
        return this.data?.account?.Rating ?? '';
    }

    get ratingClass() {
        const r = this.data?.account?.Rating;
        if (r === 'Hot') return 'badge badge-hot';
        if (r === 'Warm') return 'badge badge-warm';
        return 'badge badge-cold';
    }

    get totalPipeline() {
        if (!this.data?.opportunities) return '0€';
        const total = this.data.opportunities
            .filter(o => !o.IsClosed)
            .reduce((sum, o) => sum + (o.Amount || 0), 0);
        return this.formatCurrency(total);
    }

    get closedWonTotal() {
        if (!this.data?.opportunities) return '0€';
        const total = this.data.opportunities
            .filter(o => o.IsWon)
            .reduce((sum, o) => sum + (o.Amount || 0), 0);
        return this.formatCurrency(total);
    }

    get winRate() {
        if (!this.data?.opportunities) return '0%';
        const closed = this.data.opportunities.filter(o => o.IsClosed);
        if (closed.length === 0) return 'N/A';
        const won = closed.filter(o => o.IsWon).length;
        return Math.round((won / closed.length) * 100) + '%';
    }

    get openOppsCount() {
        if (!this.data?.opportunities) return 0;
        return this.data.opportunities.filter(o => !o.IsClosed).length;
    }

    get quotesCount() {
        return this.data?.quotes?.length ?? 0;
    }

    get assetsCount() {
        return this.data?.assets?.length ?? 0;
    }

    get assetsValue() {
        if (!this.data?.assets) return '0€';
        const total = this.data.assets.reduce((sum, a) => {
            return sum + ((a.Price || 0) * (a.Quantity || 1));
        }, 0);
        return this.formatCurrency(total);
    }

    get casesOpen() {
        if (!this.data?.cases) return 0;
        return this.data.cases.filter(c => c.Status !== 'Closed').length;
    }

    get pipelineSegments() {
        if (!this.data?.opportunities) return [];
        const stageTotals = {};
        this.data.opportunities.forEach(o => {
            const stage = o.StageName;
            if (!stageTotals[stage]) stageTotals[stage] = { stage, amount: 0, count: 0 };
            stageTotals[stage].amount += (o.Amount || 0);
            stageTotals[stage].count++;
        });

        const grandTotal = Object.values(stageTotals).reduce((s, v) => s + v.amount, 0);
        if (grandTotal === 0) return [];

        const allStages = [...STAGE_ORDER, ...Object.keys(stageTotals).filter(s => !STAGE_ORDER.includes(s))];

        return allStages
            .filter(s => stageTotals[s])
            .map(s => {
                const d = stageTotals[s];
                const pct = Math.max((d.amount / grandTotal) * 100, 4);
                return {
                    stage: s,
                    amount: this.formatCurrency(d.amount),
                    count: d.count,
                    percentage: pct,
                    barStyle: `width: ${pct}%; background-color: ${STAGE_COLORS[s] || '#94a3b8'}`,
                    dotStyle: `background-color: ${STAGE_COLORS[s] || '#94a3b8'}`
                };
            });
    }

    get hasKeySteps() {
        return this.keySteps.length > 0;
    }

    get keySteps() {
        if (!this.data?.opportunities) return [];
        return this.data.opportunities
            .filter(o => !o.IsClosed && o.NextStep)
            .sort((a, b) => new Date(a.CloseDate) - new Date(b.CloseDate))
            .slice(0, 4)
            .map((o, idx) => {
                const color = STAGE_COLORS[o.StageName] || '#94a3b8';
                return {
                    id: o.Id || idx,
                    oppName: o.Name,
                    stage: o.StageName,
                    nextStep: o.NextStep,
                    amount: this.formatCurrency(o.Amount || 0),
                    closeDate: this.formatDate(o.CloseDate),
                    stageStyle: `background-color: ${color}`,
                    dotStyle: `background-color: ${color}`
                };
            });
    }

    formatCurrency(value) {
        if (value >= 1000000) return (value / 1000000).toFixed(1) + 'M€';
        if (value >= 1000) return Math.round(value / 1000) + 'K€';
        return Math.round(value) + '€';
    }

    formatDate(dateStr) {
        if (!dateStr) return '-';
        const d = new Date(dateStr);
        return d.toLocaleDateString('es-ES', { day: '2-digit', month: 'short', year: 'numeric' });
    }
}
