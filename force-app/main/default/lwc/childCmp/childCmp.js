import { LightningElement } from 'lwc';

export default class ChildCmp extends LightningElement {

//     handleClick() {

//     const event = new CustomEvent('sendname', {
//     detail: 'Vidhya'
// });

//     this.dispatchEvent(event);
// }

//  handleCancel() {

//         const event = new CustomEvent('close');

//         this.dispatchEvent(event);
//     }

handleClick() {

        const event = new CustomEvent('message', {
            detail: 'Hello from Child',
            bubbles: true,
            composed: true
        });

        this.dispatchEvent(event);
    }

}