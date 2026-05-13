import { LightningElement, api } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createQuoteFromCart from '@salesforce/apex/PortalQuoteController.createQuoteFromCart';
import { buildProductSvg } from './productSvgs';

export default class MakitoQuoteCart extends LightningElement {
    _cartItems = [];
    isCreating = false;

    @api
    get cartItems() {
        return this._cartItems;
    }
    set cartItems(value) {
        this._cartItems = (value || []).map(item => this._enrichItem(item));
    }

    _enrichItem(item) {
        const disc = item.discount || 0;
        const effectivePrice = disc > 0 ? item.unitPrice * (1 - disc / 100) : item.unitPrice;
        return {
            ...item,
            formattedPrice: item.unitPrice != null
                ? new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(item.unitPrice)
                : '-',
            formattedTotal: item.unitPrice != null
                ? new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(effectivePrice * item.quantity)
                : '-',
            discountLabel: disc > 0 ? `Cliente VIP: -${disc}% (>200 uds.)` : null
        };
    }

    @api
    addItem(item) {
        const existing = this._cartItems.find(i => i.productId === item.productId && i.attributes === (item.attributes || null));
        if (existing) {
            existing.quantity += item.quantity;
            existing.discount = item.discount || existing.discount || 0;
            const disc = existing.discount || 0;
            const ep = disc > 0 ? existing.unitPrice * (1 - disc / 100) : existing.unitPrice;
            existing.formattedTotal = new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' })
                .format(ep * existing.quantity);
            existing.discountLabel = disc > 0 ? `Cliente VIP: -${disc}% (>200 uds.)` : null;
            this._cartItems = [...this._cartItems];
        } else {
            this._cartItems = [...this._cartItems, this._enrichItem(item)];
        }
        this.saveToStorage();
        this.dispatchCartUpdate();
    }

    connectedCallback() {
        this.loadFromStorage();
    }

    get itemCount() {
        return this._cartItems.length;
    }

    get pluralS() {
        return this._cartItems.length !== 1 ? 's' : '';
    }

    get hasItems() {
        return this._cartItems.length > 0;
    }

    get subtotal() {
        return this._cartItems.reduce((sum, item) => {
            const disc = item.discount || 0;
            const ep = disc > 0 ? item.unitPrice * (1 - disc / 100) : item.unitPrice;
            return sum + (ep || 0) * item.quantity;
        }, 0);
    }

    get formattedSubtotal() {
        return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(this.subtotal);
    }

    handleQtyChange(event) {
        const productId = event.currentTarget.dataset.id;
        const action = event.currentTarget.dataset.action;
        this._cartItems = this._cartItems.map(item => {
            if (item.productId === productId) {
                let newQty = item.quantity;
                if (action === 'increase') {
                    newQty = newQty >= 100 ? newQty + 50 : newQty + 10;
                } else {
                    newQty = newQty > 100 ? newQty - 50 : newQty - 10;
                    if (newQty < 1) newQty = 1;
                }
                const disc = item.discount || 0;
                const ep = disc > 0 ? item.unitPrice * (1 - disc / 100) : item.unitPrice;
                return {
                    ...item,
                    quantity: newQty,
                    formattedTotal: new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' })
                        .format(ep * newQty)
                };
            }
            return item;
        });
        this.saveToStorage();
        this.dispatchCartUpdate();
    }

    handleRemove(event) {
        const productId = event.currentTarget.dataset.id;
        this._cartItems = this._cartItems.filter(item => item.productId !== productId);
        this.saveToStorage();
        this.dispatchCartUpdate();
    }

    handleClear() {
        this._cartItems = [];
        this.saveToStorage();
        this.dispatchCartUpdate();
    }

    async handleCreateQuote() {
        this.isCreating = true;
        try {
            const cartItemsPayload = this._cartItems.map(item => ({
                productId: item.productId,
                quantity: item.quantity,
                attributes: item.attributes || null,
                discount: item.discount || 0
            }));

            const quoteId = await createQuoteFromCart({
                cartItemsJson: JSON.stringify(cartItemsPayload)
            });

            this.dispatchEvent(new ShowToastEvent({
                title: 'Presupuesto creado',
                message: 'Tu presupuesto ha sido generado correctamente en Revenue Cloud.',
                variant: 'success'
            }));

            this._cartItems = [];
            this.saveToStorage();
            this.dispatchCartUpdate();

            this.dispatchEvent(new CustomEvent('quotecreated', {
                detail: { quoteId },
                bubbles: true, composed: true
            }));
        } catch (error) {
            console.error('Error creating quote', error);
            const msg = error?.body?.message || error?.message || 'Error al crear el presupuesto.';
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: msg,
                variant: 'error'
            }));
        }
        this.isCreating = false;
    }

    handleBrowse() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }

    saveToStorage() {
        try {
            const data = this._cartItems.map(i => ({
                productId: i.productId,
                productName: i.productName,
                unitPrice: i.unitPrice,
                pricebookEntryId: i.pricebookEntryId,
                imageUrl: i.imageUrl,
                quantity: i.quantity,
                attributes: i.attributes || null,
                discount: i.discount || 0
            }));
            localStorage.setItem('makito_cart', JSON.stringify(data));
        } catch (e) { /* storage unavailable */ }
    }

    loadFromStorage() {
        try {
            const raw = localStorage.getItem('makito_cart');
            if (raw) {
                const data = JSON.parse(raw);
                this.cartItems = data;
            }
        } catch (e) { /* storage unavailable */ }
    }

    dispatchCartUpdate() {
        this.dispatchEvent(new CustomEvent('cartupdate', {
            detail: { count: this._cartItems.length },
            bubbles: true, composed: true
        }));
    }

    renderedCallback() {
        const wraps = this.template.querySelectorAll('.mk-cart-item__image-wrap');
        wraps.forEach(el => {
            if (el.children.length > 0) return;
            const imageUrl = el.dataset.imageurl;
            if (imageUrl) {
                const img = document.createElement('img');
                img.src = imageUrl;
                img.alt = el.dataset.name || '';
                img.className = 'mk-cart-item__image';
                img.onerror = () => {
                    img.remove();
                    el.innerHTML = buildProductSvg(el.dataset.name);
                };
                el.appendChild(img);
            } else {
                el.innerHTML = buildProductSvg(el.dataset.name);
            }
        });
    }
}
