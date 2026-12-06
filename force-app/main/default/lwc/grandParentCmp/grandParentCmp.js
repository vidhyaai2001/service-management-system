import { LightningElement } from 'lwc';

export default class GrandParentCmp extends LightningElement {


    isModalOpen = false;

    openModal() {
        this.isModalOpen = true;
    }

    closeModal() {
        this.isModalOpen = false;
    }

    handleDelete() {
        console.log('Delete clicked');
        this.isModalOpen = false;
    }
//@api studentName;

//    message = 'hello';

//     handleMessage(event) {
//         this.message = event.detail;

//         console.log('Hello I am GP Event');
//     }
}