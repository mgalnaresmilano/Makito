import { LightningElement, api } from 'lwc';
import getProductsByCategory from '@salesforce/apex/PortalProductController.getProductsByCategory';
import searchProducts from '@salesforce/apex/PortalProductController.searchProducts';
import { buildProductSvg } from './productSvgs';

const PAGE_SIZE = 12;

export default class MakitoProductCatalog extends LightningElement {
    @api categoryId;
    @api categoryName;
    @api searchTerm;

    products = [];
    totalCount = 0;
    currentPage = 1;
    isLoading = true;
    viewMode = 'grid';
    filterTerm = '';

    connectedCallback() {
        this.loadProducts();
    }

    @api
    refresh(params) {
        if (params) {
            this.categoryId = params.categoryId || null;
            this.categoryName = params.categoryName || null;
            this.searchTerm = params.searchTerm || null;
        }
        this.currentPage = 1;
        this.loadProducts();
    }

    async loadProducts() {
        this.isLoading = true;
        try {
            if (this.searchTerm) {
                const results = await searchProducts({ searchTerm: this.searchTerm });
                this.products = this.formatProducts(results);
                this.totalCount = results.length;
            } else {
                const offset = (this.currentPage - 1) * PAGE_SIZE;
                const result = await getProductsByCategory({
                    categoryId: this.categoryId || null,
                    pageSize: PAGE_SIZE,
                    pageOffset: offset
                });
                this.products = this.formatProducts(result.products);
                this.totalCount = result.totalCount;
            }
        } catch (error) {
            console.error('Error loading products', error);
            this.products = [];
        }
        this.isLoading = false;
    }

    formatProducts(prods) {
        return (prods || []).map(p => ({
            ...p,
            formattedPrice: p.unitPrice != null
                ? new Intl.NumberFormat('es-ES', { style: 'currency', currency: 'EUR' }).format(p.unitPrice)
                : null
        }));
    }

    renderedCallback() {
        this.renderProductImages();
    }

    renderProductImages() {
        const wraps = this.template.querySelectorAll('.mk-product-card__image-wrap');
        wraps.forEach(el => {
            if (el.children.length > 0) return;
            const imageUrl = el.dataset.imageurl;
            if (imageUrl) {
                const img = document.createElement('img');
                img.src = imageUrl;
                img.alt = el.dataset.name || '';
                img.className = 'mk-product-card__image';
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

    get pageTitle() {
        if (this.searchTerm) return 'Resultados: "' + this.searchTerm + '"';
        return this.categoryName || 'Todos los Productos';
    }

    get totalLabel() {
        return this.totalCount + ' producto' + (this.totalCount !== 1 ? 's' : '') + ' encontrado' + (this.totalCount !== 1 ? 's' : '');
    }

    get displayProducts() {
        if (!this.filterTerm) return this.products;
        const ft = this.filterTerm.toLowerCase();
        return this.products.filter(p =>
            (p.name && p.name.toLowerCase().includes(ft)) ||
            (p.productCode && p.productCode.toLowerCase().includes(ft))
        );
    }

    get hasProducts() { return this.displayProducts.length > 0; }
    get totalPages() { return Math.max(1, Math.ceil(this.totalCount / PAGE_SIZE)); }
    get showPagination() { return this.totalPages > 1 && !this.searchTerm; }
    get isPrevDisabled() { return this.currentPage <= 1; }
    get isNextDisabled() { return this.currentPage >= this.totalPages; }
    get gridClasses() { return this.viewMode === 'grid' ? 'mk-product-grid' : 'mk-product-list'; }
    get gridBtnClass() { return 'mk-view-btn' + (this.viewMode === 'grid' ? ' mk-view-btn--active' : ''); }
    get listBtnClass() { return 'mk-view-btn' + (this.viewMode === 'list' ? ' mk-view-btn--active' : ''); }

    setGridView() { this.viewMode = 'grid'; }
    setListView() { this.viewMode = 'list'; }
    handleFilterKeyup(event) { this.filterTerm = event.target.value; }

    handlePrevPage() {
        if (this.currentPage > 1) { this.currentPage--; this.loadProducts(); }
    }

    handleNextPage() {
        if (this.currentPage < this.totalPages) { this.currentPage++; this.loadProducts(); }
    }

    handleProductClick(event) {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'detail', productId: event.currentTarget.dataset.id },
            bubbles: true, composed: true
        }));
    }

    handleAddToCart(event) {
        event.stopPropagation();
        const btn = event.currentTarget;
        if (btn.dataset.hasattrs === 'true') {
            this.dispatchEvent(new CustomEvent('navigate', {
                detail: { page: 'detail', productId: btn.dataset.id },
                bubbles: true, composed: true
            }));
            return;
        }
        this.dispatchEvent(new CustomEvent('addtocart', {
            detail: {
                productId: btn.dataset.id,
                productName: btn.dataset.name,
                unitPrice: parseFloat(btn.dataset.price) || 0,
                pricebookEntryId: btn.dataset.pbe,
                imageUrl: btn.dataset.imageurl || null,
                quantity: 100
            },
            bubbles: true, composed: true
        }));
    }

    handleHome() {
        this.categoryId = null;
        this.categoryName = null;
        this.searchTerm = null;
        this.currentPage = 1;
        this.loadProducts();
    }
}
