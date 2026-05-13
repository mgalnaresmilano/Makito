import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import createOpportunityForNBA from '@salesforce/apex/NextBestActionController.createOpportunityForNBA';
import placeQuoteForNBA from '@salesforce/apex/NextBestActionController.placeQuoteForNBA';

const STOCK_HIGH = 5000;
const STOCK_MED = 1500;
const STOCK_MAX_FOR_BAR = 15000;

const RECOMMENDATIONS = [
    {
        key: 'tech_premium',
        rank: 1,
        title: 'Cargador Vardar + 3 gadgets tech',
        reason: 'IGO Promo asiste al MWC Barcelona. Cross-sell de Cargador Inalámbrico Vardar, Auriculares Kasyus, Cordón Portamóvil Fery y Lanyard Coller — engagement 3.2x en ferias tech.',
        confidence: 94,
        revenue: '11.3K€',
        productCount: 4,
        products: [
            { name: 'Cargador Inalámbrico Vardar', stock: 8200 },
            { name: 'Auriculares Bluetooth Kasyus', stock: 3400 },
            { name: 'Cordón Portamóvil Fery', stock: 12500 },
            { name: 'Lanyard Coller', stock: 9800 }
        ]
    },
    {
        key: 'textil_corp',
        rank: 2,
        title: 'Polo Cerler + 3 prendas verano',
        reason: 'Pedido previo de 120 polos y 80 incorporaciones en Q2. Cross-sell de Polo Cerler, Camiseta Tecnic Markus, Gorra Holger y Sudadera Capucha Marvin.',
        confidence: 87,
        revenue: '5.2K€',
        productCount: 4,
        products: [
            { name: 'Polo Cerler', stock: 4600 },
            { name: 'Camiseta Tecnic Markus', stock: 7300 },
            { name: 'Gorra Holger', stock: 1200 },
            { name: 'Sudadera Capucha Marvin', stock: 850 }
        ]
    },
    {
        key: 'eco_q2',
        rank: 3,
        title: 'Botella Xharly + 3 productos eco',
        reason: 'NPS 72 en Q1 con eco valorado 4.8/5. Cross-sell de Botella Isotérmica Xharly, Vaso Transil, Mochila Sammie y Bolígrafo Negin para fidelización Q2.',
        confidence: 82,
        revenue: '8.6K€',
        productCount: 4,
        products: [
            { name: 'Botella Isotérmica Xharly', stock: 5100 },
            { name: 'Vaso Isotérmico Transil', stock: 6800 },
            { name: 'Mochila Sammie', stock: 2900 },
            { name: 'Bolígrafo Negin', stock: 14200 }
        ]
    }
];

export default class NextBestAction extends NavigationMixin(LightningElement) {
    @api recordId;

    loadingKey = null;

    get isProcessing() {
        return this.loadingKey !== null;
    }

    get recommendations() {
        return RECOMMENDATIONS.map(r => ({
            ...r,
            rankClass: 'nba-rank nba-rank-' + r.rank,
            confidenceStyle: `color: ${r.confidence >= 90 ? '#16a34a' : r.confidence >= 85 ? '#d97706' : '#3b82f6'}`,
            isLoading: this.loadingKey === r.key,
            stockExpanded: this._expandedKeys.has(r.key),
            stockChevronIcon: this._expandedKeys.has(r.key) ? 'utility:chevronup' : 'utility:chevrondown',
            enrichedProducts: r.products.map((p, idx) => ({
                ...p,
                id: r.key + '-' + idx,
                stockFormatted: new Intl.NumberFormat('es-ES').format(p.stock),
                stockLevel: p.stock >= STOCK_HIGH ? 'high' : p.stock >= STOCK_MED ? 'med' : 'low',
                stockClass: 'stock-dot stock-dot--' + (p.stock >= STOCK_HIGH ? 'high' : p.stock >= STOCK_MED ? 'med' : 'low'),
                barStyle: `width: ${Math.min(Math.round((p.stock / STOCK_MAX_FOR_BAR) * 100), 100)}%`,
                barClass: 'stock-bar-fill stock-bar-fill--' + (p.stock >= STOCK_HIGH ? 'high' : p.stock >= STOCK_MED ? 'med' : 'low')
            })),
            totalStock: new Intl.NumberFormat('es-ES').format(
                r.products.reduce((sum, p) => sum + p.stock, 0)
            ),
            allInStock: r.products.every(p => p.stock >= STOCK_MED)
        }));
    }

    _expandedKeys = new Set();

    handleToggleStock(event) {
        const key = event.currentTarget.dataset.key;
        if (this._expandedKeys.has(key)) {
            this._expandedKeys.delete(key);
        } else {
            this._expandedKeys.add(key);
        }
        this._expandedKeys = new Set(this._expandedKeys);
    }

    async handleCreateQuote(event) {
        const key = event.currentTarget.dataset.key;
        this.loadingKey = key;

        try {
            const oppId = await createOpportunityForNBA({
                accountId: this.recordId,
                nbaKey: key
            });

            const quoteId = await placeQuoteForNBA({
                opportunityId: oppId,
                accountId: this.recordId,
                nbaKey: key
            });

            const rec = RECOMMENDATIONS.find(r => r.key === key);
            this.dispatchEvent(new ShowToastEvent({
                title: 'Presupuesto creado',
                message: `"${rec.title}" — Quote generado con ${rec.productCount} productos.`,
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
        } finally {
            this.loadingKey = null;
        }
    }
}
