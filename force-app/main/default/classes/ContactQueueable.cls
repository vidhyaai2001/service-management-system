public class ContactQueueable implements Queueable { 
    public void execute(QueueableContext context){ 
        List<Employee__c> empList = [
            SELECT Id, Active__c FROM Employee__c
        ]; 
        
            for(Employee__c e : empList) { 
                e.Active__c = false; 
            }	 
            update empList; 
        
    }
}