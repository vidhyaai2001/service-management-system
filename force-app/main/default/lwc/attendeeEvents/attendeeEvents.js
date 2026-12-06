import { LightningElement, api, track } from 'lwc';
import upcomingEvents from '@salesforce/apex/AttendeeEventsService.upcomingEvents';
import pastEvents from '@salesforce/apex/AttendeeEventsService.pastEvents';

const columns = [
    {
        label: "Event Name",
        fieldName: "detailsPage",
        type: "url",
        wrapText: "true",
        typeAttributes: {
            label: {
                fieldName: "Name"
            }
        }
    },
     {
        label: 'EVNTORG', fieldName: 'EVNTORG',
        cellAttributes: {
            iconName: 'standard:user',
            iconPosition: 'left'
        }
    },
    {
        label: 'StartDateTime', fieldName: 'StartDateTime', type: 'datetime'
    },
    {
        label: 'Location', fieldName: 'Location', type: 'text',
         cellAttributes: {
            iconName: 'utility:location',
            iconPosition: 'left'
        }
    }
];


export default class AttendeeEvents extends LightningElement {
    @api recordId;
    @track events;
    @track past_events;
    columnsList = columns;
    errors;
    connectedCallback()
    {
        this.upcomingEventsFromApex();
        this.pastEventsFromApex();
    }   
    
    upcomingEventsFromApex(){
        upcomingEvents({attendeeId: this.recordId})
        .then((result) =>{
            result.forEach(record =>
            {
                record.Name = record.Event__r.Name__c;
                record.detailsPage = "http://"+ location.host + "/" + record.Event__c;
                record.EVNTORG = record.Event__r.Event_Organizer__r.Name;
                record.StartDateTime = record.Event__r.Start_DateTime__c;
                if(record.Event__r.Location__c)
                {
                    record.Location = record.Event__r.Location__r.Name;
                }else
                {
                    record.Location = "This is a virtual event";
                }
            })
            console.log("res",result);
            this.events = result;
            this.errors = undefined;
        }).catch((error) =>{
            console.log("err",error);
            this.errors = JSON.stringify(error);
            this.events = undefined;
        });
    }
    pastEventsFromApex(){
        pastEvents({attendeeId: this.recordId})
        .then((result) =>{
            result.forEach(record =>
            {
                record.Name = record.Event__r.Name__c;
                record.detailsPage = "http://"+ location.host + "/" + record.Event__c;
                record.EVNTORG = record.Event__r.Event_Organizer__r.Name;
                record.StartDateTime = record.Event__r.Start_DateTime__c;
                if(record.Event__r.Location__c)
                {
                    record.Location = record.Event__r.Location__r.Name;
                }else
                {
                    record.Location = "This is a virtual event";
                }
            })
            console.log("res past events",result);
            this.past_events = result;
            this.errors = undefined;
        }).catch((error) =>{
            console.log("err past events",error);
            this.errors = JSON.stringify(error);
            this.past_events = undefined;
        });
    }
}