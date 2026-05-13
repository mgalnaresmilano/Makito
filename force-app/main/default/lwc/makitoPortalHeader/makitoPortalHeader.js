import { LightningElement, api, wire } from 'lwc';
import getCategories from '@salesforce/apex/PortalProductController.getCategories';

export default class MakitoPortalHeader extends LightningElement {
    @api cartCount = 0;
    searchTerm = '';
    navCategories = [];
    navOpen = false;

    @wire(getCategories)
    wiredCategories({ data, error }) {
        if (data) {
            this.navCategories = data
                .filter(c => c.productCount > 0)
                .slice(0, 10);
        }
        if (error) {
            console.error('Error loading categories', error);
        }
    }

    get navClasses() {
        return 'mk-nav__list' + (this.navOpen ? ' mk-nav__list--open' : '');
    }

    toggleNav() {
        this.navOpen = !this.navOpen;
    }

    handleSearchKeyup(event) {
        this.searchTerm = event.target.value;
        if (event.key === 'Enter') {
            this.handleSearch();
        }
    }

    handleSearch() {
        this.dispatchEvent(new CustomEvent('search', {
            detail: { term: this.searchTerm },
            bubbles: true, composed: true
        }));
    }

    handleLogoClick() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'home' },
            bubbles: true, composed: true
        }));
    }

    handleCategoryClick(event) {
        const categoryId = event.currentTarget.dataset.id;
        const categoryName = event.currentTarget.textContent;
        this.navOpen = false;
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog', categoryId, categoryName },
            bubbles: true, composed: true
        }));
    }

    handleCartClick() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'cart' },
            bubbles: true, composed: true
        }));
    }

    handleQuotesClick() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'quotes' },
            bubbles: true, composed: true
        }));
    }

    handleAccountClick() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'account' },
            bubbles: true, composed: true
        }));
    }
}
