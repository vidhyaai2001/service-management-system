import { LightningElement, wire, track } from 'lwc';
import upcommingEvents from '@salesforce/apex/EventDetailsService.upcommingEvents' ;

const columns = [
    {
        label: "View",
        fieldName: "URL",
        type: "url",
        wrapText: "true",
        typeAttributes: {
            label: {
                fieldName: "Name__c"
            }
        }
    },
    {
        label: 'Name', fieldName: 'Name',
        cellAttributes: {
            iconName: 'standard:event',
            iconPosition: 'left'
        }
    },
     {
        label: 'Event_ORG', fieldName: 'EVNT_ORG',
        cellAttributes: {
            iconName: 'standard:user',
            iconPosition: 'left'
        }
    },
    {
        label: 'Location', fieldName: 'Location', type: 'text',
         cellAttributes: {
            iconName: 'utility:location',
            iconPosition: 'left'
        }
    },
    {label: 'Details', fieldName: 'Details', type: 'text',wrapText:true}
];

export default class EventList extends LightningElement {
    columnsList = columns;
    error;
    startdattime;
    @track result;
    @track recordsToDisplay;
    connectedCallback()
    {
        this.upcommingEventsFromApex();
    }
    upcommingEventsFromApex()
    {
        upcommingEvents()
        .then((data)=>{
            data.forEach(record => {
                record.URL =
                "https://"+ location.host + "/" + record.Id;
                record.EVNT_ORG = record.Event_Organizer__r.Name;
                if(record.Location__c)
                {
                    record.Location = record.Location__r.Name;
                }else
                {
                    record.Location = "This is Virtual Event";
                }
            });
            this.result = data;
            this.recordsToDisplay = data;
            this.error = undefined;
        }).catch((err)=>{
            console.log("error ",err);
             this.result = undefined;
            this.error = JSON.stringify(err);
        });
    }

    handleSearch(event)
    {
        let keyword = event.detail.value;

         let filteredEvents = this.result.filter((record,index,arrayobject) => {
            return record.Name__c.toLowerCase().includes(keyword.toLowerCase());
        });
        if(keyword && keyword.length >= 2)
        {
            this.recordsToDisplay = filteredEvents;
        }else{
            this.recordsToDisplay = this.result;
        }
    }

    handleStartDate(event)
    {
        // let valuedatetime = event.target.value;
        //  let filteredEvents = this.result.filter((record,index,arrayobject) => {
        //     return new Date(record.Start_DateTime__c) >= new Date(valuedatetime);
        // });
        // this.recordsToDisplay =filteredEvents;

        let selectedDate = new Date(event.target.value);

        let filteredEvents = this.result.filter((record) => {
        let eventDate = new Date(record.Start_DateTime__c);

        return eventDate.getFullYear() === selectedDate.getFullYear()
            && eventDate.getMonth() === selectedDate.getMonth()
            && eventDate.getDate() === selectedDate.getDate();
    });

        this.recordsToDisplay = filteredEvents;
    }

    handleLocationSearch(event)
    {
                let keyword = event.detail.value;

         let filteredEvents = this.result.filter((record,index,arrayobject) => {
            return record.Location.toLowerCase().includes(keyword.toLowerCase());
        });
        if(keyword && keyword.length >= 2)
        {
            this.recordsToDisplay = filteredEvents;
        }else{
            this.recordsToDisplay = this.result;
        }
    }
}