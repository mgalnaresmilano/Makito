import { LightningElement } from 'lwc';
import getMyQuotes from '@salesforce/apex/PortalQuoteController.getMyQuotes';

const EUR = new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' });

export default class MakitoMyQuotes extends LightningElement {
    quotes = [];
    isLoading = true;

    connectedCallback() {
        this.loadQuotes();
    }

    async loadQuotes() {
        this.isLoading = true;
        try {
            const data = await getMyQuotes();
            this.quotes = (data || []).map(q => ({
                ...q,
                formattedDate: q.createdDate ? new Date(q.createdDate).toLocaleDateString('es-ES') : '-',
                formattedExpiry: q.expirationDate ? new Date(q.expirationDate).toLocaleDateString('es-ES') : '-',
                formattedTotal: q.totalPrice != null ? EUR.format(q.totalPrice) : 'Pendiente',
                statusClass: 'mk-status-badge mk-status-badge--' + (q.status || 'draft').toLowerCase().replace(/\s/g, '')
            }));
        } catch (error) {
            console.error('Error loading quotes', error);
        }
        this.isLoading = false;
    }

    get hasQuotes() {
        return this.quotes.length > 0;
    }

    get customerQuotes() {
        return this.quotes.filter(q => q.origin === 'customer');
    }

    get vendorQuotes() {
        return this.quotes.filter(q => q.origin !== 'customer');
    }

    get hasCustomerQuotes() {
        return this.customerQuotes.length > 0;
    }

    get hasVendorQuotes() {
        return this.vendorQuotes.length > 0;
    }

    get customerQuoteCount() {
        return this.customerQuotes.length;
    }

    get vendorQuoteCount() {
        return this.vendorQuotes.length;
    }

    handleQuoteClick(event) {
        const quoteId = event.currentTarget.dataset.id;
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'quoteDetail', quoteId },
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
