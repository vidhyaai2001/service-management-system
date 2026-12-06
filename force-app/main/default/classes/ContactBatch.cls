public class ContactBatch implements Database.Batchable<sObject> {
       public Database.QueryLocator start(Database.BatchableContext BC){
           return Database.getQueryLocator('SELECT Id FROM Employee__c') ;
           }
            public void execute(Database.BatchableContext BC,List<Employee__c> scope)
                {
                    for(Employee__c e : scope)
                        {
                            e.Active__c = true;
                        }	
                    update scope;
                    
        }
        public void finish(Database.BatchableContext BC)
            {
                system.debug('Employee update succefully');
             }
    }