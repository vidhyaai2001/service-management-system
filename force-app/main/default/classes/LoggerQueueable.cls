public class LoggerQueueable implements System.Queueable {
    
    private List<SystemLog__c> logRecords;
    
    public LoggerQueueable(SystemLog__c log){
        logRecords = new List<SystemLog__c>();
        logRecords.add(log);
    }
    
    public LoggerQueueable(List<SystemLog__c> logRecords){
        this.logRecords = logRecords;
    }

    public void execute(System.QueueableContext qc){
        Database.insert(this.logRecords, false, AccessLevel.SYSTEM_MODE);
    }
}