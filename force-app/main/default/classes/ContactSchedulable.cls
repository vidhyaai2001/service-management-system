public class ContactSchedulable implements Schedulable {
public void execute(SchedulableContext context){ 
        List<Employee__c> empList = [
            SELECT Id, Active__c FROM Employee__c
        ]; 
        
            for(Employee__c e : empList) { 
                e.Active__c = true; 
            }	 
            update empList; 
        
    }
}