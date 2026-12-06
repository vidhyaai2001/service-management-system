public with sharing class AttendeeEventsService {
    
    @AuraEnabled
    public static List<Event_Attendee__c> upcomingEvents(String attendeeId)
    {
        List<Event_Attendee__c> eventList = [
            Select 
            Id,
            Name,
            Event__c,
            Event__r.Location__c,
            Event__r.Location__r.Name,
            Event__r.Event_Organizer__c,
            Event__r.Event_Organizer__r.Name,
            Event__r.Name__c,
            Event__r.Start_DateTime__c
            From Event_Attendee__c
            Where Attendee__c = :attendeeId
            AND Event__r.Start_DateTime__c >= today
            AND Event__r.Live__c = true
             WITH USER_MODE
        ];
        return eventList;
    }

    
    @AuraEnabled
    public static List<Event_Attendee__c> pastEvents(String attendeeId)
    {
        List<Event_Attendee__c> eventList = [
            Select 
            Id,
            Name,
            Event__c,
            Event__r.Location__c,
            Event__r.Location__r.Name,
            Event__r.Event_Organizer__c,
            Event__r.Event_Organizer__r.Name,
            Event__r.Name__c,
            Event__r.Start_DateTime__c
            From Event_Attendee__c
            Where Attendee__c = :attendeeId
            AND Event__r.Start_DateTime__c < today
            WITH USER_MODE
        ];
        return eventList;
    }
}