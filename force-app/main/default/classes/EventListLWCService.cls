public with sharing class EventListLWCService {
    
    @AuraEnabled(cacheable=true)
    public static List<Event__c> fetchUpcomingEvents()
    {
        List<Event__c>  eventList = new List<Event__c>();
        try {
            eventList  = [
            Select Id,Name,CreatedDate,TitleImageUrl__c,
            Location__c,Location__r.Name,
            Location__r.Street__c,Location__r.City__c,Location__r.State__c,
            Location__r.Postal_Code__c,Location__r.Country__c,
            Event_Organizer__c,
            Event_Organizer__r.Name,Event_Organizer__r.Email__c,
            Name__c,Event_Detail__c,
            Start_DateTime__c,End_Date_Time__c,Recurring__c,Max_Seats__c,Live__c,
            PeopleAttending__c,Remaining_Seats__c,Event_Type__c,Frequency__c,
            Location_Verified__c,Status__c
            From Event__c 
            Where Start_DateTime__c >= TODAY AND Live__c = true
           // WITH USER_MODE
        ];
        } catch(Exception e)
        {
            throw new AuraHandledException('Error fetching upcoming events: ' + e.getMessage());
        }
        return eventList;
    }

    
    @AuraEnabled(cacheable=true)
    public static List<Event__c> fetchPastEvents()
    {
        List<Event__c>  eventList = new List<Event__c>();
        try {
            eventList  = [
            Select Id,Name,CreatedDate,TitleImageUrl__c,
            Location__c,Location__r.Name,
            Location__r.Street__c,Location__r.City__c,Location__r.State__c,
            Location__r.Postal_Code__c,Location__r.Country__c,
            Event_Organizer__c,
            Event_Organizer__r.Name,Event_Organizer__r.Email__c,
            Name__c,Event_Detail__c,
            Start_DateTime__c,End_Date_Time__c,Recurring__c,Max_Seats__c,Live__c,
            PeopleAttending__c,Remaining_Seats__c,Event_Type__c,Frequency__c,
            Location_Verified__c,Status__c
            From Event__c 
            Where Start_DateTime__c <= TODAY 
            //WITH USER_MODE
        ];
        } catch(Exception e)
        {
            throw new AuraHandledException('Error fetching past events: ' + e.getMessage());
        }
        return eventList;
    }
}