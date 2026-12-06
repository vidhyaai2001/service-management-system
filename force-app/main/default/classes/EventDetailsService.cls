public with sharing class EventDetailsService {
    
    @AuraEnabled
    public static List<Event__c> upcommingEvents(){
        List<Event__c> e = [
        Select Id,Name,Name__c,Event_Detail__c,Location__c,Location__r.Name,
        Event_Organizer__c,Start_DateTime__c,Event_Organizer__r.Name 
        From Event__c 
        Where Start_DateTime__c >= Today And Live__c = true
        WITH USER_MODE
        ];
        return e;
    }
}