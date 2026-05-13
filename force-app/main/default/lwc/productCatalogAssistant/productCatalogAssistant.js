import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createQuoteForProduct from '@salesforce/apex/ProductCatalogAssistantController.createQuoteForProduct';

const SEARCHED_PRODUCT = {
    name: 'Auriculares Inalámbricos Tempo',
    sku: 'MK-7820',
    stock: 0,
    restockDate: '28/04/2026',
    category: 'Tecnología'
};

const SIMILAR_PRODUCTS = [
    {
        key: 'alt1',
        rank: 1,
        name: 'Auriculares Bluetooth Kasyus',
        sku: '22389',
        price: 17.04,
        stock: 3400,
        similarity: 94,
        reason: 'Misma categoría Bluetooth, formato in-ear, personalización en estuche y auricular'
    },
    {
        key: 'alt2',
        rank: 2,
        name: 'Cargador Inalámbrico Vardar',
        sku: '22321',
        price: 12.66,
        stock: 8200,
        similarity: 87,
        reason: 'Tecnología inalámbrica, alta percepción de valor, mismo rango de precio por unidad'
    },
    {
        key: 'alt3',
        rank: 3,
        name: 'Cordón Portamóvil Fery',
        sku: '20493',
        price: 4.88,
        stock: 12500,
        similarity: 79,
        reason: 'Accesorio tech para móvil, bajo coste unitario, alto stock para pedidos grandes'
    }
];

const STOCK_MAX = 15000;
const STOCK_HIGH = 5000;
const STOCK_MED = 1500;
const SEARCH_DELAY_MS = 1800;

export default class ProductCatalogAssistant extends NavigationMixin(LightningElement) {
    @api recordId;

    searchTerm = '';
    // idle → searching → results → quantity → confirm → creating
    state = 'idle';
    selectedProduct = null;
    quantityValue = 500;

    get isIdle() { return this.state === 'idle'; }
    get isSearching() { return this.state === 'searching'; }
    get hasResults() {
        return ['results', 'quantity', 'confirm', 'creating'].includes(this.state);
    }
    get isQuantityStep() { return this.state === 'quantity'; }
    get isConfirmStep() { return this.state === 'confirm'; }
    get isCreating() { return this.state === 'creating'; }
    get showCards() { return this.state === 'results'; }

    get searchDisabled() {
        return !this.searchTerm.trim() || this.isSearching || this.state !== 'idle';
    }

    get searched() { return SEARCHED_PRODUCT; }

    get selectedName() {
        return this.selectedProduct ? this.selectedProduct.name : '';
    }

    get selectedPriceFormatted() {
        return this.selectedProduct
            ? this.selectedProduct.price.toFixed(2).replace('.', ',') + ' €/ud'
            : '';
    }

    get quantityTotalFormatted() {
        if (!this.selectedProduct) return '';
        const total = this.selectedProduct.price * this.quantityValue;
        return new Intl.NumberFormat('es-ES', {
            style: 'currency', currency: 'EUR'
        }).format(total);
    }

    get quantityFormatted() {
        return new Intl.NumberFormat('es-ES').format(this.quantityValue);
    }

    get confirmSummary() {
        if (!this.selectedProduct) return '';
        return `${this.selectedProduct.name} — ${this.quantityFormatted} uds. × ${this.selectedPriceFormatted} = ${this.quantityTotalFormatted}`;
    }

    get alternatives() {
        return SIMILAR_PRODUCTS.map(p => ({
            ...p,
            rankClass: 'alt-rank alt-rank-' + p.rank,
            priceFormatted: p.price.toFixed(2).replace('.', ',') + ' €/ud',
            stockFormatted: new Intl.NumberFormat('es-ES').format(p.stock),
            barStyle: `width: ${Math.min(Math.round((p.stock / STOCK_MAX) * 100), 100)}%`,
            barClass: 'alt-bar-fill alt-bar-fill--' + (p.stock >= STOCK_HIGH ? 'high' : p.stock >= STOCK_MED ? 'med' : 'low'),
            dotClass: 'alt-dot alt-dot--' + (p.stock >= STOCK_HIGH ? 'high' : p.stock >= STOCK_MED ? 'med' : 'low'),
            similarityStyle: `color: ${p.similarity >= 90 ? '#16a34a' : p.similarity >= 85 ? '#d97706' : '#3b82f6'}`
        }));
    }

    handleSearchInput(event) {
        this.searchTerm = event.target.value;
    }

    handleSearchKeyup(event) {
        if (event.key === 'Enter' && !this.searchDisabled) {
            this.handleSearch();
        }
    }

    handleSearch() {
        if (this.searchDisabled) return;
        this.state = 'searching';
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => { this.state = 'results'; }, SEARCH_DELAY_MS);
    }

    handleSelectProduct(event) {
        const key = event.currentTarget.dataset.key;
        this.selectedProduct = SIMILAR_PRODUCTS.find(p => p.key === key);
        this.quantityValue = 500;
        this.state = 'quantity';
    }

    handleQuantityChange(event) {
        const val = parseInt(event.target.value, 10);
        this.quantityValue = isNaN(val) || val < 1 ? 1 : val;
    }

    handleQuantityConfirm() {
        this.state = 'confirm';
    }

    handleQuantityBack() {
        this.selectedProduct = null;
        this.state = 'results';
    }

    handleAddAnother() {
        this.selectedProduct = null;
        this.state = 'results';
    }

    async handleConfirmCreate() {
        this.state = 'creating';
        try {
            const quoteId = await createQuoteForProduct({
                accountId: this.recordId,
                productName: this.selectedProduct.name,
                quantity: this.quantityValue
            });

            this.dispatchEvent(new ShowToastEvent({
                title: 'Presupuesto creado',
                message: this.confirmSummary,
                variant: 'success'
            }));

            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: quoteId,
                    objectApiName: 'Quote',
                    actionName: 'view'
                }
            });
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: error.body?.message || 'No se pudo crear el presupuesto.',
                variant: 'error'
            }));
            this.state = 'confirm';
        }
    }

    handleReset() {
        this.state = 'idle';
        this.searchTerm = '';
        this.selectedProduct = null;
        this.quantityValue = 500;
    }
}
