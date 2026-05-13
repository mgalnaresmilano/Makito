import { LightningElement, wire } from 'lwc';
import getCategories from '@salesforce/apex/PortalProductController.getCategories';

const CATEGORY_SVGS = {
    'Packs Promocionales': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="10" y="22" width="44" height="32" rx="3"/><path d="M10 30h44"/><path d="M26 22v-6a6 6 0 0112 0v6"/><rect x="24" y="26" width="16" height="8" rx="2"/><line x1="32" y1="38" x2="32" y2="54"/></svg>',

    'Digital': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="8" y="12" width="48" height="32" rx="3"/><line x1="8" y1="38" x2="56" y2="38"/><path d="M24 44h16"/><path d="M32 44v6"/><path d="M22 50h20"/><circle cx="32" cy="41" r="1.5" fill="#3D4A5C" stroke="none"/></svg>',

    'Escritura': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M42 10L18 54"/><path d="M38 10h8l-4 8"/><path d="M18 54l-2 4 4-2"/><line x1="26" y1="10" x2="26" y2="56"/><path d="M22 10h8"/></svg>',

    'Hogar y Decoración': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M8 32l24-20 24 20"/><rect x="14" y="30" width="36" height="24" rx="2"/><rect x="26" y="40" width="12" height="14"/><rect x="18" y="34" width="8" height="8" rx="1"/><rect x="38" y="34" width="8" height="8" rx="1"/></svg>',

    'Packaging': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M32 6L8 18v28l24 12 24-12V18L32 6z"/><path d="M8 18l24 12"/><path d="M56 18l-24 12"/><line x1="32" y1="30" x2="32" y2="58"/><path d="M20 12l24 12 12-6"/></svg>',

    'Personalización': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="22" cy="22" r="8"/><circle cx="22" cy="22" r="3"/><rect x="34" y="14" width="22" height="16" rx="2"/><line x1="38" y1="20" x2="52" y2="20"/><line x1="38" y1="24" x2="48" y2="24"/><path d="M12 40h40v14a2 2 0 01-2 2H14a2 2 0 01-2-2V40z"/><path d="M20 40v-4h24v4"/></svg>',

    'Regalos y Premiums': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="10" y="26" width="44" height="28" rx="3"/><rect x="6" y="20" width="52" height="10" rx="3"/><line x1="32" y1="20" x2="32" y2="54"/><path d="M32 20c-4-8-16-8-16 0"/><path d="M32 20c4-8 16-8 16 0"/></svg>',

    'Tazas, Jarras y Termos': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M14 20h28v28a6 6 0 01-6 6H20a6 6 0 01-6-6V20z"/><path d="M42 26h6a6 6 0 010 12h-6"/><line x1="12" y1="54" x2="44" y2="54"/><path d="M22 10c0-4 4-6 6-2"/><path d="M28 8c0-4 4-6 6-2"/><path d="M34 10c0-4 4-6 6-2"/></svg>',

    'Tecnología y Accesorios': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="16" y="8" width="32" height="48" rx="4"/><line x1="16" y1="16" x2="48" y2="16"/><line x1="16" y1="46" x2="48" y2="46"/><circle cx="32" cy="51" r="2"/><rect x="22" y="22" width="20" height="18" rx="1"/></svg>',

    'Textil': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M18 16h28l-4 8H22l-4-8z"/><path d="M22 24h20v30a2 2 0 01-2 2H24a2 2 0 01-2-2V24z"/><path d="M22 24l-8-4"/><path d="M42 24l8-4"/><path d="M28 34h8"/><path d="M28 40h6"/></svg>',

    'Viajes y Ocio': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="14" y="18" width="36" height="28" rx="4"/><path d="M24 18v-4a4 4 0 014-4h8a4 4 0 014 4v4"/><line x1="14" y1="32" x2="50" y2="32"/><circle cx="32" cy="32" r="3"/><rect x="10" y="46" width="44" height="4" rx="2"/></svg>',

    'Bolsas': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M12 22h40l-4 34H16l-4-34z"/><path d="M22 22v-6a10 10 0 0120 0v6"/></svg>',

    'Mochilas': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="14" y="16" width="36" height="38" rx="6"/><path d="M24 16a8 8 0 0116 0"/><rect x="22" y="30" width="20" height="10" rx="3"/><line x1="14" y1="38" x2="10" y2="52"/><line x1="50" y1="38" x2="54" y2="52"/></svg>',

    'Deporte y Aventura': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="32" cy="32" r="20"/><path d="M32 12c-6 7-6 14 0 20s6 13 0 20"/><path d="M32 12c6 7 6 14 0 20s-6 13 0 20"/><line x1="12" y1="32" x2="52" y2="32"/></svg>',

    'Novedades': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><polygon points="32,10 38,26 54,26 42,36 46,52 32,42 18,52 22,36 10,26 26,26"/></svg>',

    'Eventos y Fiesta': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M20 54l6-30"/><path d="M44 54l-6-30"/><path d="M14 24c0-8 8-14 18-14s18 6 18 14"/><circle cx="20" cy="16" r="3"/><circle cx="44" cy="16" r="3"/></svg>',

    'Artículos Sostenibles': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><path d="M32 54V30"/><path d="M32 30c-12-14-22-4-18 6 2 5 8 8 18 0"/><path d="M32 30c12-14 22-4 18 6-2 5-8 8-18 0"/><path d="M24 54h16"/></svg>',

    'Servicios': '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="32" cy="28" r="16"/><path d="M32 12v4"/><path d="M32 40v4"/><path d="M16 28h4"/><path d="M44 28h4"/><line x1="32" y1="28" x2="32" y2="20"/><line x1="32" y1="28" x2="38" y2="28"/><circle cx="32" cy="28" r="2" fill="#3D4A5C" stroke="none"/><rect x="24" y="48" width="16" height="6" rx="2"/></svg>'
};

const DEFAULT_SVG = '<svg viewBox="0 0 64 64" fill="none" stroke="#3D4A5C" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><rect x="12" y="12" width="40" height="40" rx="4"/><line x1="12" y1="24" x2="52" y2="24"/><circle cx="20" cy="18" r="2" fill="#3D4A5C" stroke="none"/><circle cx="28" cy="18" r="2" fill="#3D4A5C" stroke="none"/><path d="M20 34h24"/><path d="M20 42h16"/></svg>';

export default class MakitoCategoryNav extends LightningElement {
    categories = [];
    isLoading = true;
    placeholders = [1, 2, 3, 4, 5, 6, 7, 8];

    @wire(getCategories)
    wiredCategories({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.categories = data.filter(c => c.productCount > 0);
            Promise.resolve().then(() => this.renderIcons());
        }
        if (error) {
            console.error('Error loading categories', error);
        }
    }

    renderedCallback() {
        this.renderIcons();
    }

    renderIcons() {
        const wraps = this.template.querySelectorAll('.mk-cat-card__icon-wrap');
        wraps.forEach(el => {
            if (el.children.length > 0) return;
            const catName = el.dataset.cat;
            const svg = CATEGORY_SVGS[catName] || DEFAULT_SVG;
            el.innerHTML = svg;
        });
    }

    get showAllBtn() {
        return this.categories.length > 0;
    }

    handleCategoryClick(event) {
        const catId = event.currentTarget.dataset.id;
        const catName = event.currentTarget.dataset.name;
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog', categoryId: catId, categoryName: catName },
            bubbles: true, composed: true
        }));
    }

    handleShowAll() {
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page: 'catalog' },
            bubbles: true, composed: true
        }));
    }
}
