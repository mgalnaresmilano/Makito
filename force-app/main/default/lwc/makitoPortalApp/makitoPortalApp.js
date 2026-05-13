import { LightningElement } from 'lwc';

export default class MakitoPortalApp extends LightningElement {
    currentView = 'home';
    activeCategoryId = null;
    activeCategoryName = null;
    activeProductId = null;
    activeSearchTerm = null;
    activeQuoteId = null;
    cartCount = 0;

    connectedCallback() {
        try {
            const raw = localStorage.getItem('makito_cart');
            if (raw) {
                const data = JSON.parse(raw);
                this.cartCount = data.length;
            }
        } catch (e) { /* ignore */ }
    }

    get isHome() { return this.currentView === 'home'; }
    get isCatalog() { return this.currentView === 'catalog'; }
    get isDetail() { return this.currentView === 'detail'; }
    get isCart() { return this.currentView === 'cart'; }
    get isQuotes() { return this.currentView === 'quotes'; }
    get isQuoteDetail() { return this.currentView === 'quoteDetail'; }
    get isAccount() { return this.currentView === 'account'; }

    handleNavigate(event) {
        event.stopPropagation();
        const { page, categoryId, categoryName, productId, quoteId, term } = event.detail;

        switch (page) {
            case 'home':
                this.currentView = 'home';
                this.activeCategoryId = null;
                this.activeCategoryName = null;
                this.activeSearchTerm = null;
                break;
            case 'catalog':
                this.currentView = 'catalog';
                this.activeCategoryId = categoryId || null;
                this.activeCategoryName = categoryName || null;
                this.activeSearchTerm = term || null;
                break;
            case 'detail':
                this.currentView = 'detail';
                this.activeProductId = productId;
                break;
            case 'cart':
                this.currentView = 'cart';
                break;
            case 'quotes':
                this.currentView = 'quotes';
                break;
            case 'quoteDetail':
                this.currentView = 'quoteDetail';
                this.activeQuoteId = quoteId || null;
                break;
            case 'account':
                this.currentView = 'account';
                break;
            default:
                this.currentView = 'home';
        }

        this.scrollToTop();
    }

    handleSearch(event) {
        event.stopPropagation();
        const { term } = event.detail;
        if (term) {
            this.currentView = 'catalog';
            this.activeSearchTerm = term;
            this.activeCategoryId = null;
            this.activeCategoryName = null;
            this.scrollToTop();
        }
    }

    handleAddToCart(event) {
        event.stopPropagation();
        const cartComponent = this.template.querySelector('c-makito-quote-cart');
        if (cartComponent) {
            cartComponent.addItem(event.detail);
        } else {
            this.addToLocalStorage(event.detail);
        }
        this.updateCartCountFromStorage();
    }

    handleCartUpdate(event) {
        event.stopPropagation();
        this.cartCount = event.detail.count;
    }

    handleQuoteCreated(event) {
        event.stopPropagation();
        this.cartCount = 0;
        this.currentView = 'quotes';
        this.scrollToTop();
    }

    addToLocalStorage(item) {
        try {
            const raw = localStorage.getItem('makito_cart');
            let data = raw ? JSON.parse(raw) : [];
            const attrs = item.attributes || null;
            const existing = data.find(i => i.productId === item.productId && (i.attributes || null) === attrs);
            if (existing) {
                existing.quantity += item.quantity;
                if (item.discount) existing.discount = item.discount;
            } else {
                data.push({
                    productId: item.productId,
                    productName: item.productName,
                    unitPrice: item.unitPrice,
                    pricebookEntryId: item.pricebookEntryId,
                    imageUrl: item.imageUrl,
                    quantity: item.quantity,
                    attributes: attrs,
                    discount: item.discount || 0
                });
            }
            localStorage.setItem('makito_cart', JSON.stringify(data));
        } catch (e) { /* ignore */ }
    }

    updateCartCountFromStorage() {
        try {
            const raw = localStorage.getItem('makito_cart');
            if (raw) {
                this.cartCount = JSON.parse(raw).length;
            }
        } catch (e) { /* ignore */ }
    }

    scrollToTop() {
        const el = this.template.querySelector('.mk-app__content');
        if (el) {
            el.scrollIntoView({ behavior: 'smooth', block: 'start' });
        }
    }
}
