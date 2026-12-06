public class DeleteEventBatch implements Database.Batchable<sObject> {

    public Database.QueryLocator start(Database.BatchableContext batchContext)
    {
        String Query = 'Select Id ,Name From Event__c Where  Live__c = true AND End_Date_Time__c < LAST_N_MONTHS:2';
        return Database.getQueryLocator(Query);
     }
    public void Execute(Database.BatchableContext batchContext, List<Event__c> eventList)
    {
        if(!eventList.isEmpty())
         {
             List<Database.DeleteResult> deleteResult = Database.delete(eventList);
             for(Database.DeleteResult dr : deleteResult)
             {
                 if(!dr.isSuccess())
                     {
                         List<Database.Error> errors = dr.getErrors();
                         String errorInString = String.join(errors,',');
                         TrasactionLoghandler.doHandleExceptionWithError(errorInString,'DeleteEventBatch');
                      }
              }
        }
    }
    public void finish(Database.BatchableContext batchContext)
    {
         Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        
        mail.setSubject('Batch Proccessing Completed');
            List<String> toAddress = new List<String>();
            toAddress.add('vidhyap318@gmail.com');
            mail.setToAddresses(toAddress);
            mail.setSenderDisplayName('SFDCPATHER');
             mail.setHtmlBody('The DeleteEventbatch Batch Proccessing Has been completed');
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage> {mail};
        Messaging.sendEmail(emails);
        
    }
    
}