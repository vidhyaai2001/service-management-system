public class ContactCreator {
    public static Contact createContact(){
        Long uniqueId = DateTime.now().getTime();
        Contact contact = new Contact(
            FirstName = 'Amit',
            LastName = 'Singh ' + uniqueId,
            Email = 'amit' + uniqueId + '@cloudforge.com',
            Phone = '90000' + String.valueOf(Math.mod(uniqueId, 100000)).leftPad(5, '0'),
            Department = 'Engineering',
            Title = 'Technical Lead'
        );
        try{
            insert contact;
        }catch(System.DMLException ex){
            preareLog(ex, contact);
        } catch(System.Exception ex){
            preareLog(ex, contact);
        } finally {
            
        }
        
		return contact;
    }
    
    private static void preareLog(System.Exception ex, Contact contact){
        SystemLog__c logger = new CustomLogger(UserInfo.getUserId())
            .withLogLevel('ERROR')
            .withSource('ContactCreator')
            .withTransactionId(CustomLogger.getTransactionUUID())
            .withEnvironment(CustomLogger.ENVIRONMENT_NAME)
            .withLogMessage('Exception occured while creating the contact record!')
            .withStackTrace(ex.getStackTraceString())
            .withPriority('High')
            .withMetodName('createContact')
            .withRecordName(contact.FirstName+' '+contact.LastName)
            .withAdditionalDetails(JSON.serializePretty(contact))
            .withRecordType('Contact')
            .buildWithoutInsert();
        insert logger;
    }

    public inherited sharing class Response{
        @AuraEnabled 
        public Contact contactRecord;
        @AuraEnabled
        public String errorMessage;
        @AuraEnabled
        public Boolean success;
    }
}