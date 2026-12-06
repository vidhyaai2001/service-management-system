import { LightningElement, api, track } from 'lwc';
import getSpeakers from '@salesforce/apex/EventDetailsController.getSpeakers';
import getLocationDetails from '@salesforce/apex/EventDetailsController.getLocationDetails';
import getAttendees from '@salesforce/apex/EventDetailsController.getAttendees';
import { NavigationMixin } from 'lightning/navigation';
import { encodeDefaultFieldValues } from 'lightning/pageReferenceUtils';
const columns = [
    {
        label: 'Name', fieldName: 'Name',
        cellAttributes: {
            iconName: 'standard:user',
            iconPosition: 'left'
        }
    },
    {label: 'Email', fieldName: 'Email', type: 'email'},
    {label: 'Phone', fieldName: 'Phone', type: 'phone'},
    {label: 'CompanyName', fieldName: 'CompanyName'}
];

const columnsAtt = [
     {
        label: 'Name', fieldName: 'Name',
        cellAttributes: {
            iconName: 'standard:user',
            iconPosition: 'left'
        }
    },
    {label: 'Email', fieldName: 'Email', type: 'email'},
    {label: 'CompanyName', fieldName: 'CompanyName'},
    {
        label: 'Location', 
        fieldName: 'Location',
         cellAttributes: {
            iconName: 'utility:location',
            iconPosition: 'left'
        }
    }
]

export default class EventDetails extends NavigationMixin(LightningElement) {
    @api recordId;
    @track speakerList;
    @track eventRec;
    @track attendeeList;
    errors;
    columnsList = columns;
    columnAtt = columnsAtt;


    handleSpeakerActive(){
        getSpeakers({
            eventId : this.recordId
        }).then((result)=>{
            console.log('result',result);
            result.forEach(speaker => {
                console.log('Picture URL:', speaker.Speaker__r.Picture__c);
                speaker.Name = speaker.Speaker__r.Name,
                    speaker.Email = speaker.Speaker__r.Email__c,
                    speaker.Phone = speaker.Speaker__r.Phone__c,
                    speaker.Picture__c = speaker.Speaker__r.Picture__c,
                    speaker.About_Me__c = speaker.Speaker__r.About_Me__c,
                    speaker.CompanyName = speaker.Speaker__r.Company__c
            });
            this.speakerList = result;
            this.errors = undefined;
        }).catch((err) =>{
            this.errors = err;
            this.speakerList = undefined;
        });
        
    }
    handleLocationDetails()
    {
        getLocationDetails({
            eventId : this.recordId
        }).then((result)=>{
            if(result.Location__c)
            {
                this.eventRec= result;
            }else
            {
                this.eventRec=undefined;
            }
            this.errors = undefined;
        }).catch((err) =>{
            this.errors = err;
            this.eventRec = undefined;
        });
    }

    handleEventAttendee()
    {
         getAttendees({
            eventId : this.recordId
        }).then((result)=>{
        result.forEach(att =>{
            att.Name = att.Attendee__r.Name;
            att.Email = att.Attendee__r.Email__c;
            att.CompanyName = att.Attendee__r.Company_Name__c;
            if(att.Attendee__r.Location__c)
            {
                att.Location = att.Attendee__r.Location__r.Name;
            }else
            {
                att.Location = 'Preferred Not to Say';
            }

       });
            console.log('result',result);
            this.attendeeList = result;
            this.errors = undefined;
        }).catch((err) =>{
            this.errors = err;
            this.attendeeList = undefined;
        });
    }

    createSpeaker()
    {
        const defaultValues = encodeDefaultFieldValues({
        Event__c: this.recordId
        });
        this[NavigationMixin.Navigate]({
        type: 'standard__objectPage',
        attributes: {
        objectApiName: 'EventSpeakers__c',
        actionName: 'new'
        },
        state: {
        defaultFieldValues: defaultValues
        }
        });
    }

      createAttendee()
    {
        const defaultValues = encodeDefaultFieldValues({
        Event__c: this.recordId
        });
        this[NavigationMixin.Navigate]({
        type: 'standard__objectPage',
        attributes: {
        objectApiName: 'Event_Attendee__c',
        actionName: 'new'
        },
        state: {
        defaultFieldValues: defaultValues
        }
        });
    }
    
}