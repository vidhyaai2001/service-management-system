import { LightningElement, api } from 'lwc';

export default class CustomModal extends LightningElement {

    @api title;

    handleCancel() {
        this.dispatchEvent(
            new CustomEvent('cancel')
        );
    }

    handleConfirm() {
        this.dispatchEvent(
            new CustomEvent('confirm')
        );
    }
}