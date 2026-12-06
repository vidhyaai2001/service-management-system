import { LightningElement, wire } from 'lwc';

import {
    subscribe,
    unsubscribe,
    MessageContext
} from 'lightning/messageService';

import ACCOUNT_MESSAGE_CHANNEL
    from '@salesforce/messageChannel/AccountMessageChannel__c';

export default class AccountLogger extends LightningElement {

    accountId;
    subscription;

    @wire(MessageContext)
    messageContext;

    connectedCallback() {
        this.subscription = subscribe(
            this.messageContext,
            ACCOUNT_MESSAGE_CHANNEL,
            (message) => {
                this.accountId = message.accountId;
            }
        );
    }

    disconnectedCallback() {
        if (this.subscription) {
            unsubscribe(this.subscription);
            this.subscription = undefined;
        }
    }
}