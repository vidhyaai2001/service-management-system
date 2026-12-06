import { LightningElement } from 'lwc';

export default class ParantCmp extends LightningElement {
    
     showModal = false;

    handleOpen() {
        this.showModal = true;
    }

    handleClose(event) {
         console.log('Parent:', event.detail);
         
          this.dispatchEvent(
        new CustomEvent('grandmessage', {
            detail: event.detail,
            bubbles: true,
            composed: true
        })
    );
       // this.showModal = false;
    }

}