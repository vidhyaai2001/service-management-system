import { LightningElement, wire } from 'lwc';

import {
    subscribe,
    unsubscribe,
    MessageContext
} from 'lightning/messageService';

import ACCOUNT_MESSAGE_CHANNEL
    from '@salesforce/messageChannel/AccountMessageChannel__c';

    import { getRecord, getFieldValue } from 'lightning/uiRecordApi';

import NAME_FIELD from '@salesforce/schema/Account.Name';
import PHONE_FIELD from '@salesforce/schema/Account.Phone';
import INDUSTRY_FIELD from '@salesforce/schema/Account.Industry';

export default class AccountDetails extends LightningElement {

    accountId;
    subscription;

    @wire(MessageContext)
    messageContext;

    @wire(getRecord, {
    recordId: '$accountId',
    fields: [NAME_FIELD, PHONE_FIELD, INDUSTRY_FIELD]
})
accountRecord;

    connectedCallback() {
        this.subscription = subscribe(
            this.messageContext,
            ACCOUNT_MESSAGE_CHANNEL,
            (message) => {
                this.handleMessage(message);
            }
        );
    }

    handleMessage(message) {
        this.accountId = message.accountId;

        console.log('Received Account Id:', this.accountId);
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = undefined;
        }
    }
}