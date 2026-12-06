import { LightningElement, wire } from 'lwc';

import fetchUpcomingEvents from '@salesforce/apex/EventListLWCService.fetchUpcomingEvents';
import fetchPastEvents from '@salesforce/apex/EventListLWCService.fetchPastEvents';

import { NavigationMixin } from 'lightning/navigation';

import EventTitle from '@salesforce/resourceUrl/EventTitle';

export default class EventListComponent extends NavigationMixin( LightningElement ) {

    upcomingEvents;
    pastEvents;
    __error;
    isSpinner = false;

     images = {
        event : EventTitle
    }

    @wire(fetchUpcomingEvents)
    wiredUpcomingEventData({ error, data }) {
      if (data) {
        this.upcomingEvents = data;
      } else if (error) {
        console.error('Error:', error);
        this.upcomingEvents = undefined;
        this.__error = error;
      }
    }

    @wire(fetchPastEvents)
    wiredPastEventData({ error, data }) {
      if (data) {
        this.pastEvents = data;
      } else if (error) {
        console.error('Error:', error);
        this.pastEvents = undefined;
        this.__error = error;
      }
    }

     handleEventClick = event => {

        event.preventDefault();
        let selectedEventId = event.detail.eventId;

        let navigationTarget = {
            type: 'comm__namedPage',
            attributes: {
                name: "eventDetails__c"
            },
            state : {
                eventId : selectedEventId,
                source  : 'eventListPage'
            }
        }
        
        this[NavigationMixin.Navigate](navigationTarget);
    }
}