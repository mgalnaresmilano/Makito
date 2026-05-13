import { LightningElement } from 'lwc';
import getAccountInfo from '@salesforce/apex/PortalQuoteController.getAccountInfo';

const EUR = new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR', maximumFractionDigits: 0 });

export default class MakitoMyAccount extends LightningElement {
    account = null;
    isLoading = true;

    connectedCallback() {
        this.loadAccount();
    }

    async loadAccount() {
        this.isLoading = true;
        try {
            this.account = await getAccountInfo();
        } catch (e) {
            console.error('Error loading account', e);
        }
        this.isLoading = false;
    }

    get initials() {
        if (!this.account?.name) return '?';
        return this.account.name
            .split(/\s+/)
            .filter(w => w.length > 0)
            .slice(0, 2)
            .map(w => w[0].toUpperCase())
            .join('');
    }

    get ownerInitials() {
        if (!this.account?.ownerName) return '?';
        return this.account.ownerName
            .split(/\s+/)
            .filter(w => w.length > 0)
            .slice(0, 2)
            .map(w => w[0].toUpperCase())
            .join('');
    }

    get formattedRevenue() {
        return this.account?.annualRevenue ? EUR.format(this.account.annualRevenue) : null;
    }

    get formattedEmployees() {
        return this.account?.numberOfEmployees
            ? this.account.numberOfEmployees.toLocaleString('es-ES')
            : null;
    }

    get hasBillingAddress() {
        const a = this.account;
        return a && (a.billingStreet || a.billingCity || a.billingCountry);
    }

    get hasShippingAddress() {
        const a = this.account;
        return a && (a.shippingStreet || a.shippingCity || a.shippingCountry);
    }

    get billingCityLine() {
        const a = this.account;
        return [a.billingPostalCode, a.billingCity, a.billingState].filter(Boolean).join(', ');
    }

    get shippingCityLine() {
        const a = this.account;
        return [a.shippingPostalCode, a.shippingCity, a.shippingState].filter(Boolean).join(', ');
    }

    handleHome() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'home' },
            bubbles: true, composed: true
        }));
    }

    handleQuotes() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'quotes' },
            bubbles: true, composed: true
        }));
    }

    handleCatalog() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }
}
