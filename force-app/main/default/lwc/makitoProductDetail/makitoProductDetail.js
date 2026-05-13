import { LightningElement, api } from 'lwc';
import getProductDetail from '@salesforce/apex/PortalProductController.getProductDetail';
import getProductAttributes from '@salesforce/apex/PortalProductController.getProductAttributes';
import { buildProductSvg } from './productSvgs';

export default class MakitoProductDetail extends LightningElement {
    @api productId;
    product = null;
    isLoading = true;
    quantity = 100;
    attributes = [];
    selectedAttributes = {};

    connectedCallback() {
        if (this.productId) this.loadProduct();
    }

    @api
    load(productId) {
        this.productId = productId;
        this.quantity = 100;
        this.attributes = [];
        this.selectedAttributes = {};
        this.loadProduct();
    }

    async loadProduct() {
        this.isLoading = true;
        try {
            const [detail, attrs] = await Promise.all([
                getProductDetail({ productId: this.productId }),
                getProductAttributes({ productId: this.productId })
            ]);
            this.product = detail;
            this.attributes = (attrs || []).map(a => ({
                ...a,
                options: a.values.map(v => ({ label: v, value: v }))
            }));
            const sel = {};
            this.attributes.forEach(a => { sel[a.developerName] = ''; });
            this.selectedAttributes = sel;
        } catch (error) {
            console.error('Error loading product detail', error);
        }
        this.isLoading = false;
    }

    get hasAttributes() {
        return this.attributes.length > 0;
    }

    handleAttributeChange(event) {
        const devName = event.target.dataset.attr;
        this.selectedAttributes = {
            ...this.selectedAttributes,
            [devName]: event.target.value
        };
    }

    get attributeSummary() {
        const parts = [];
        for (const attr of this.attributes) {
            const val = this.selectedAttributes[attr.developerName];
            if (val) parts.push(attr.name + ': ' + val);
        }
        return parts.join(' | ');
    }

    get isVipEligible() {
        return this.product?.productCode === '22409';
    }

    get vipDiscountActive() {
        return this.isVipEligible && this.quantity > 200;
    }

    get vipDiscountPercent() {
        return 1;
    }

    get discountedUnitPrice() {
        if (!this.product?.unitPrice) return null;
        return this.product.unitPrice * (1 - this.vipDiscountPercent / 100);
    }

    get formattedDiscountedPrice() {
        if (!this.discountedUnitPrice) return '';
        return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(this.discountedUnitPrice);
    }

    get subtotal() {
        if (!this.product || !this.product.unitPrice) return null;
        const price = this.vipDiscountActive ? this.discountedUnitPrice : this.product.unitPrice;
        return price * this.quantity;
    }

    get savings() {
        if (!this.vipDiscountActive || !this.product?.unitPrice) return null;
        return (this.product.unitPrice - this.discountedUnitPrice) * this.quantity;
    }

    get formattedSavings() {
        if (!this.savings) return '';
        return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(this.savings);
    }

    renderedCallback() {
        if (this.product) {
            const el = this.template.querySelector('.mk-detail__image-main');
            if (el && el.children.length === 0) {
                const imageUrl = el.dataset.imageurl;
                if (imageUrl) {
                    const img = document.createElement('img');
                    img.src = imageUrl;
                    img.alt = this.product.name || '';
                    img.className = 'mk-detail__image';
                    img.onerror = () => {
                        img.remove();
                        el.innerHTML = buildProductSvg(this.product.name);
                    };
                    el.appendChild(img);
                } else {
                    el.innerHTML = buildProductSvg(this.product.name);
                }
            }
        }
    }

    get formattedPrice() {
        if (!this.product || !this.product.unitPrice) return '';
        return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(this.product.unitPrice);
    }

    get formattedSubtotal() {
        if (!this.subtotal) return '';
        return new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(this.subtotal);
    }

    handleQtyChange(event) {
        const val = parseInt(event.target.value, 10);
        this.quantity = val > 0 ? val : 1;
    }

    decreaseQty() {
        if (this.quantity > 1) {
            this.quantity = this.quantity >= 100 ? this.quantity - 50 : this.quantity - 1;
            if (this.quantity < 1) this.quantity = 1;
        }
    }

    increaseQty() {
        this.quantity = this.quantity >= 100 ? this.quantity + 50 : this.quantity + 10;
    }

    handleAddToCart() {
        this.dispatchEvent(new CustomEvent('addtocart', {
            detail: {
                productId: this.product.id,
                productName: this.product.name,
                unitPrice: this.product.unitPrice,
                pricebookEntryId: this.product.pricebookEntryId,
                imageUrl: this.product.imageUrl || null,
                quantity: this.quantity,
                attributes: this.attributeSummary || null,
                discount: this.vipDiscountActive ? this.vipDiscountPercent : 0
            },
            bubbles: true, composed: true
        }));
    }

    handleHome() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'home' },
            bubbles: true, composed: true
        }));
    }

    handleBack() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }
}
