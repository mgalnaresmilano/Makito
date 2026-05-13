import { LightningElement, api } from 'lwc';
import { notifyRecordUpdateAvailable } from 'lightning/uiRecordApi';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import addProductToQuote from '@salesforce/apex/QuoteCatalogAssistantController.addProductToQuote';

const CATALOG = [
    { name: 'Cargador Inalámbrico Vardar', sku: '22321', price: 12.66, stock: 8200, category: 'Tecnología' },
    { name: 'Auriculares Bluetooth Kasyus', sku: '22389', price: 17.04, stock: 3400, category: 'Tecnología' },
    { name: 'Cordón Portamóvil Fery', sku: '20493', price: 4.88, stock: 12500, category: 'Accesorios' },
    { name: 'Cordón Portamóvil Toler', sku: '20494', price: 3.69, stock: 10300, category: 'Accesorios' },
    { name: 'Lanyard Coller', sku: '20338', price: 4.07, stock: 9800, category: 'Accesorios' },
    { name: 'Lanyard Perux', sku: '20337', price: 0.85, stock: 11000, category: 'Accesorios' },
    { name: 'Bolígrafo Negin', sku: '22239', price: 2.59, stock: 14200, category: 'Escritura' },
    { name: 'Bolígrafo Senar', sku: '22205', price: 0.49, stock: 16800, category: 'Escritura' },
    { name: 'Botella Isotérmica Xharly', sku: '22350', price: 8.78, stock: 5100, category: 'Hidratación' },
    { name: 'Vaso Isotérmico Transil', sku: '22313', price: 6.96, stock: 6800, category: 'Hidratación' },
    { name: 'Taza Cerámica Danes', sku: '22031', price: 6.30, stock: 8200, category: 'Hidratación' },
    { name: 'Taza Esmaltada Kampa', sku: '22032', price: 7.89, stock: 6400, category: 'Hidratación' },
    { name: 'Mochila Sammie', sku: '22357', price: 8.50, stock: 2900, category: 'Bolsas' },
    { name: 'Mochila Donic', sku: '22081', price: 3.99, stock: 2100, category: 'Bolsas' },
    { name: 'Polo Cerler', sku: '20502', price: 3.49, stock: 4600, category: 'Textil' },
    { name: 'Camiseta Tecnic Markus', sku: '20501', price: 2.49, stock: 7300, category: 'Textil' },
    { name: 'Gorra Holger', sku: '20504', price: 1.99, stock: 1200, category: 'Textil' },
    { name: 'Llavero Abridor Nikon', sku: '21150', price: 4.10, stock: 22000, category: 'Accesorios' },
    { name: 'Paraguas Automático Berto', sku: '20124', price: 6.66, stock: 3600, category: 'Outdoor' },
    { name: 'Gafas Sol Bunner', sku: '20468', price: 3.49, stock: 5100, category: 'Outdoor' },
    { name: 'Imán Nevera Opner', sku: '21180', price: 8.53, stock: 13600, category: 'Hogar' },
    { name: 'Delantal Viera', sku: '20140', price: 14.93, stock: 2800, category: 'Hogar' },
    { name: 'Botella Elosok', sku: '22030', price: 6.40, stock: 4200, category: 'Hidratación' },
    { name: 'Sacapuntas Eléctrico Deskot', sku: '22303', price: 2.68, stock: 3100, category: 'Escritura' },
    { name: 'Etiqueta Maleta Klimt', sku: '20423', price: 7.22, stock: 8600, category: 'Viaje' },
    { name: 'Neceser Hirdmer', sku: '20420', price: 6.66, stock: 2700, category: 'Viaje' },
    { name: 'Pulsera Festibax', sku: '20480', price: 0.90, stock: 15400, category: 'Eventos' },
    { name: 'Posavasos Set x4 Cortex', sku: '21181', price: 6.59, stock: 4500, category: 'Hogar' },
    { name: 'Set Taza + Cuchara Koler', sku: '22033', price: 7.00, stock: 3700, category: 'Hidratación' },
    { name: 'Almohada Cervical Nanger', sku: '20422', price: 7.94, stock: 3200, category: 'Viaje' },
    // Sin stock
    { name: 'Auriculares Inalámbricos Tempo', sku: 'MK-7820', price: 15.50, stock: 0, category: 'Tecnología' }
];

const STOCK_MAX = 25000;
const STOCK_HIGH = 5000;
const STOCK_MED = 1500;
const SEARCH_DELAY_MS = 1200;

function normalize(str) {
    return str.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
}

export default class QuoteCatalogAssistant extends LightningElement {
    @api recordId;

    searchTerm = '';
    state = 'idle'; // idle | searching | found | nostock | adding | success
    foundProduct = null;
    quantityValue = 300;

    get isIdle() { return this.state === 'idle'; }
    get isSearching() { return this.state === 'searching'; }
    get isFound() { return this.state === 'found'; }
    get isNoStock() { return this.state === 'nostock'; }
    get isAdding() { return this.state === 'adding'; }
    get isSuccess() { return this.state === 'success'; }

    get showResult() {
        return ['found', 'adding', 'success'].includes(this.state);
    }

    get searchDisabled() {
        return !this.searchTerm.trim() || this.isSearching || this.isAdding;
    }

    get addDisabled() {
        return this.isAdding || this.quantityValue < 1 || this.quantityValue > this.foundProduct?.stock;
    }

    get product() {
        if (!this.foundProduct) return null;
        const p = this.foundProduct;
        const level = p.stock >= STOCK_HIGH ? 'high' : p.stock >= STOCK_MED ? 'med' : 'low';
        return {
            ...p,
            priceFormatted: p.price.toFixed(2).replace('.', ',') + ' €/ud',
            stockFormatted: new Intl.NumberFormat('es-ES').format(p.stock),
            dotClass: 'qca-dot qca-dot--' + level,
            barStyle: `width: ${Math.min(Math.round((p.stock / STOCK_MAX) * 100), 100)}%`,
            barClass: 'qca-bar-fill qca-bar-fill--' + level,
            stockLabel: p.stock >= STOCK_HIGH ? 'Stock alto' : p.stock >= STOCK_MED ? 'Stock medio' : 'Stock bajo',
            stockBadgeClass: 'qca-stock-badge qca-stock-badge--' + level
        };
    }

    get quantityFormatted() {
        return new Intl.NumberFormat('es-ES').format(this.quantityValue);
    }

    get totalFormatted() {
        if (!this.foundProduct) return '';
        return new Intl.NumberFormat('es-ES', {
            style: 'currency', currency: 'EUR'
        }).format(this.foundProduct.price * this.quantityValue);
    }

    get overStock() {
        return this.foundProduct && this.quantityValue > this.foundProduct.stock;
    }

    get stockWarning() {
        if (!this.foundProduct) return '';
        return `Máximo disponible: ${new Intl.NumberFormat('es-ES').format(this.foundProduct.stock)} uds.`;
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

        const term = normalize(this.searchTerm.trim());
        const match = CATALOG.find(p =>
            normalize(p.name).includes(term) || normalize(p.sku).includes(term)
        );

        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => {
            if (match) {
                this.foundProduct = match;
                this.quantityValue = 300;
                this.state = match.stock > 0 ? 'found' : 'nostock';
            } else {
                this.foundProduct = null;
                this.state = 'nostock';
            }
        }, SEARCH_DELAY_MS);
    }

    handleQuantityChange(event) {
        const val = parseInt(event.target.value, 10);
        this.quantityValue = isNaN(val) || val < 1 ? 1 : val;
    }

    async handleAddToQuote() {
        if (this.addDisabled || !this.foundProduct) return;
        this.state = 'adding';

        try {
            await addProductToQuote({
                quoteId: this.recordId,
                productName: this.foundProduct.name,
                quantity: this.quantityValue
            });

            this.state = 'success';

            this.dispatchEvent(new ShowToastEvent({
                title: 'Producto añadido',
                message: `${this.foundProduct.name} — ${this.quantityFormatted} uds. añadidas al presupuesto`,
                variant: 'success'
            }));

            await notifyRecordUpdateAvailable([{ recordId: this.recordId }]);
        } catch (error) {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Error',
                message: error.body?.message || 'No se pudo añadir el producto.',
                variant: 'error'
            }));
            this.state = 'found';
        }
    }

    handleNewSearch() {
        this.state = 'idle';
        this.searchTerm = '';
        this.foundProduct = null;
        this.quantityValue = 300;
    }
}
