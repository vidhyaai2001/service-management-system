import { LightningElement, wire } from 'lwc';
import getAccounts from '@salesforce/apex/AccountController.getAccounts';

import { publish, MessageContext } from 'lightning/messageService';
import ACCOUNT_MESSAGE_CHANNEL
    from '@salesforce/messageChannel/AccountMessageChannel__c';
export default class AccountSelector extends LightningElement {

      accounts;

      @wire(MessageContext)
messageContext;

  @wire(getAccounts, {
    pageSize: 10,
    offsetValue: 0
})
wiredAccounts({ data, error }) {
    if (data) {
        this.accounts = data;
    }

    if (error) {
        console.error(error);
    }
}

    handleSelect(event) {
    const accountId = event.currentTarget.dataset.id;

    const message = {
        accountId: accountId
    };

    publish(
        this.messageContext,
        ACCOUNT_MESSAGE_CHANNEL,
        message
    );
}
}