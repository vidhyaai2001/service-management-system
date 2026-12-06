public class EventAttedndeeTriggerHandler {

    public static void sendConfirmationEmail(List<Event_Attendee__c> newRecordList){
        
        Set<Id> attendeeIdsSet = new Set<Id>();
        Set<Id> eventIdsSet = new Set<Id>();
        
        for(Event_Attendee__c ea:newRecordList)
            {
                attendeeIdsSet.add(ea.Attendee__c);
                eventIdsSet.add(ea.Event__c);
            }
        
        System.debug('Attendee IDs: ' + attendeeIdsSet);
System.debug('Event IDs: ' + eventIdsSet);
        
        Map<Id,Attendee__c> attendeeMap = new Map<Id,Attendee__c>([Select Id,Name,Email__c From Attendee__c Where ID IN: attendeeIdsSet]);
        
        Map<Id,Event__c> eventMap = new Map<Id,Event__c>([SELECT Id,Name,Start_DateTime__c,Event_Organizer__c,Event_Organizer__r.Name,Location__c,Location__r.Name,
                                    Location__r.City__c,Location__r.State__c,Location__r.Country__c,
                                    Location__r.Postal_Code__c,Location__r.Street__c
														From Event__c Where ID IN : eventIdsSet]);
        
        List<Messaging.SingleEmailMessage> emailList = new List<Messaging.SingleEmailMessage>();
        System.debug('Email List: ' + emailList);
        
        System.debug('Attendee Map: ' + attendeeMap);
System.debug('Event Map: ' + eventMap);
        for(Event_Attendee__c ea:newRecordList)
        {
        		Attendee__c att = attendeeMap.get(ea.Attendee__c);
            	Event__c evt = eventMap.get(ea.Event__c);
            
            
            System.debug('Attendee Name: ' + att.Name);
System.debug('Attendee Email: ' + att.Email__c);
System.debug('Event Name: ' + evt.Name__c);
System.debug('Event Start: ' + evt.Start_DateTime__c);
            /*Prepare Email Tamplate *
             */
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            
            /*
             * To,CC,bcc
             * Subject
             * Body 
             * Signature
             * Attachment
             */ 
            
            mail.setSubject('Pass for the'+evt.Name__c);
            List<String> toAddress = new List<String>();
            toAddress.add(att.Email__c);
            mail.setToAddresses(toAddress);
            mail.setSenderDisplayName(evt.Event_Organizer__r.Name);
            
            String location = 'https://www.google.com/maps/place/'+evt.Location__r.Street__c+''+	evt.Location__r.City__c+''+evt.Location__r.State__c+''+
                				evt.Location__r.Country__c+''+evt.Location__r.Postal_Code__c;	
            
            String hrefForLocation = '<a href="'+location+'"'+'target="_blank">Here</a>';	
            	
            String emailBody = 'Dear '+ att.Name + ','+
                				'Thank you for registering for '+evt.Name__c+' Which will be Organized on'+
                				evt.Start_DateTime__c+'& Will be held in '+evt.Location__r.Name+	'. We are excited to have you,'+
                                'see you in the event. <br/>'+
                				'Find the Google Map Location for the Event'+ hrefForLocation +'. <br/>'+
                				'Thanks,<br/>'
                				+evt.Event_Organizer__r.Name;
                
                mail.setHtmlBody(emailBody);
            	emailList.add(mail);
            
            
        }
        try{
            //sfdxc
           	List<Messaging.SendEmailResult> results =  Messaging.sendEmail(emailList,false);
            for(Messaging.SendEmailResult email : results)
                {
                    if(!email.isSuccess())
                        {
                            List<Messaging.SendEmailError> errors = email.getErrors();
                              System.debug('EMAIL FAILED');
    System.debug('EMAIL ERRORS: ' + email.getErrors());

                           TrasactionLoghandler.doHandleExceptionWithError(JSON.serialize(errors),'EventAttendeeTriggerHandler');
                            
                            
                            }
            else
{
    System.debug('EMAIL SENT SUCCESSFULLY');
}
                    }
            }catch(System.Exception ex){
                TrasactionLoghandler.doHandleException(ex, 'EventAttendeeTriggerHandler');
                }
        }
}