import { LightningElement } from 'lwc';

export default class MakitoHeroBanner extends LightningElement {
    handleExplore() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }

    handleCatalog() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }

    handleQuotes() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'quotes' },
            bubbles: true, composed: true
        }));
    }
}
