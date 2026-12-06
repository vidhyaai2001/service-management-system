import { LightningElement, track } from 'lwc';

import {createRecord} from 'lightning/uiRecordApi';
import EVT_OBJECT from '@salesforce/schema/Event__c';
import NAME_F from '@salesforce/schema/Event__c.Name__c';
import Event_Organizer__c from '@salesforce/schema/Event__c.Event_Organizer__c';
import Start_DateTime__c from '@salesforce/schema/Event__c.Start_DateTime__c';
import End_Date_Time__c from '@salesforce/schema/Event__c.End_Date_Time__c';
import Max_Seats__c from '@salesforce/schema/Event__c.Max_Seats__c';
import Location__c from '@salesforce/schema/Event__c.Location__c';
import Event_Detail__c from '@salesforce/schema/Event__c.Event_Detail__c';

import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class AddEvent extends NavigationMixin(LightningElement) {
    @track eventRecord = {
        Name__c: '',
        Event_Organizer__c: '',
        Start_DateTime__c: null,
        End_Date_Time__c: null,
        Max_Seats__c: null,
        Location__c: '',
        Event_Detail__c: ''
    };

    @track errors;

    handleChange(event) {
        let value = event.target.value;
        let name = event.target.name;
        this.eventRecord[name] = value;
    }

    handleLookup(event) {
        let selectedRecordId = event.detail.selectedRecordId;
        let parentField = event.detail.parentfield;

        console.log('Selected ID:', selectedRecordId);
        console.log('Parent Field:', parentField);

        this.eventRecord[parentField] = selectedRecordId;

        console.log('Event Record:', JSON.stringify(this.eventRecord));
    }

    handleClick()
    {
        const fields = {};
        fields[NAME_F.fieldApiName] = this.eventRecord.Name__c;
        fields[Event_Organizer__c.fieldApiName] = this.eventRecord.Event_Organizer__c;
        fields[Start_DateTime__c.fieldApiName] = this.eventRecord.Start_DateTime__c;
        fields[End_Date_Time__c.fieldApiName] = this.eventRecord.End_Date_Time__c;
        fields[Max_Seats__c.fieldApiName] = this.eventRecord.Max_Seats__c;
        fields[Location__c.fieldApiName] = this.eventRecord.Location__c;
        fields[Event_Detail__c.fieldApiName] = this.eventRecord.Event_Detail__c;
        
        const eventRecord = { apiName: EVT_OBJECT.objectApiName, fields };

        createRecord(eventRecord)
        .then(eventRec => {
            this.dispatchEvent(new ShowToastEvent({
                title: 'Record saved',
                message: 'Event Draft is Read',
                variant: 'success'
            })
        );
            this[NavigationMixin.Navigate]({    
                type: 'standard__recordPage',
                attributes: {
                    recordId: eventRec.id,
                    actionName: 'view'
                }
            });
        })
        .catch(error => {
           this.errors = JSON.stringify(error);
           this.dispatchEvent(new ShowToastEvent({
                title: 'Error Occurred',
                message: this.errors,
                variant: 'error'
            })
        );
        });
    }

    handleCancel() {
        this[NavigationMixin.Navigate]({
            type: 'standard__objectPage',
            attributes: {
                objectApiName: 'Event__c',
                actionName: 'home'
            }
        }); 
    }

}