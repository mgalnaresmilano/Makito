import { LightningElement } from 'lwc';

export default class MakitoPortalFooter extends LightningElement {
    handleNav(event) {
        const page = event.currentTarget.dataset.page;
        this.dispatchEvent(new CustomEvent('navigate', {
            detail: { page },
            bubbles: true, composed: true
        }));
    }
}
