import { LightningElement, api } from 'lwc';
import getQuoteDetail from '@salesforce/apex/PortalQuoteController.getQuoteDetail';
import { buildProductSvg } from './productSvgs';

const EUR = new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' });

export default class MakitoQuoteDetail extends LightningElement {
    @api quoteId;

    quote = null;
    isLoading = true;

    _svgsRendered = false;

    connectedCallback() {
        this.loadDetail();
    }

    renderedCallback() {
        if (this._svgsRendered) return;
        const wraps = this.template.querySelectorAll('.mk-qd__line-img');
        if (wraps.length === 0) return;
        wraps.forEach(el => {
            if (el.children.length > 0) return;
            el.innerHTML = buildProductSvg(el.dataset.name);
        });
        this._svgsRendered = true;
    }

    async loadDetail() {
        this.isLoading = true;
        this._svgsRendered = false;
        try {
            const data = await getQuoteDetail({ quoteId: this.quoteId });
            this.quote = data;
        } catch (e) {
            console.error('Error loading quote detail', e);
        }
        this.isLoading = false;
    }

    get quoteName() {
        return this.quote ? this.quote.name : '';
    }

    get statusClass() {
        const s = (this.quote?.status || 'draft').toLowerCase().replace(/\s/g, '');
        return 'mk-qd__badge mk-qd__badge--' + s;
    }

    get formattedDate() {
        return this.quote?.createdDate
            ? new Date(this.quote.createdDate).toLocaleDateString('es-ES', { day: 'numeric', month: 'long', year: 'numeric' })
            : '-';
    }

    get formattedExpiry() {
        return this.quote?.expirationDate
            ? new Date(this.quote.expirationDate).toLocaleDateString('es-ES', { day: 'numeric', month: 'long', year: 'numeric' })
            : '-';
    }

    get formattedTotal() {
        return this.quote?.totalPrice != null ? EUR.format(this.quote.totalPrice) : 'Pendiente';
    }

    get lineCount() {
        return this.lines.length;
    }

    get linePlural() {
        return this.lines.length === 1 ? '' : 's';
    }

    get lines() {
        if (!this.quote?.lines) return [];
        return this.quote.lines.map(l => ({
            ...l,
            formattedQty: l.quantity != null ? l.quantity.toLocaleString('es-ES') : '-',
            formattedUnitPrice: l.unitPrice != null ? EUR.format(l.unitPrice) : '-',
            formattedTotal: l.totalPrice != null ? EUR.format(l.totalPrice) : '-',
            formattedDiscount: l.discount != null && l.discount > 0 ? `-${l.discount}%` : '—',
            hasDiscount: l.discount != null && l.discount > 0
        }));
    }

    handleBack() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'quotes' },
            bubbles: true, composed: true
        }));
    }

    handleHome() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'home' },
            bubbles: true, composed: true
        }));
    }

    handleNewQuote() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }
}
