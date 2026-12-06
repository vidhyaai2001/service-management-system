public class CustomLogger {
	public static String ENVIRONMENT_NAME;
    static {
        Boolean isSandbox = [SELECT IsSandbox FROM Organization].IsSandbox;
        ENVIRONMENT_NAME = isSandbox ? 'Sandbox': 'Production';
    }
    private SystemLog__c log;
    
    private static String transactionUUID;
    private static Boolean isUUIDGenerated = false;
    
    public CustomLogger(String userId){
        log = new SystemLog__c(User__c = userId, Process_Type__c = System.Request.getCurrent().getQuiddity().toString(),
                               Request_Id__c = System.Request.getCurrent().getRequestId());
    }
    
    public static String getTransactionUUID(){
        if(isUUIDGenerated == false){
            /** Generate UUID **/
            transactionUUID = UUID.randomUUID().toString();
            isUUIDGenerated = true;
        }
        return transactionUUID;
    }
    
    public CustomLogger withLogLevel(String value){
        this.log.Log_Level__c = value;
        return this;
    }
    
    public CustomLogger withSource(String value){
        this.log.Source__c = value;
        return this;
    }
    
    public CustomLogger withTransactionId(String value){
        this.log.Transaction_ID__c = value;
        return this;
    }
    
    public CustomLogger withEnvironment(String value){
        this.log.Environment__c = value;
        return this;
    }
    
    public CustomLogger withPriority(String value){
        this.log.Priority__c = value;
        return this;
    }
    
    public CustomLogger withMetodName(String value){
        this.log.Method_Name__c = value;
        return this;
    }
    
    public CustomLogger withLineNumber(Integer value){
        this.log.Line_Number__c = value;
        return this;
    }
    
    public CustomLogger withProject(String value){
        this.log.Initiative__c = value;
        return this;
    }
    
    public CustomLogger withLogMessage(String value){
        this.log.Log_Message__c = value;
        return this;
    }

    public CustomLogger withMaskedLogMessage(String value){
        this.log.Log_Message__c = SensitiveDataMasker.mask(value);
        return this;
    }
    
    public CustomLogger withStackTrace(String value){
        this.log.Stack_Trace__c = value;
        return this;
    }

    public CustomLogger withMaskedStackTrace(String value){
        this.log.Stack_Trace__c = SensitiveDataMasker.mask(value);
        return this;
    }
    
    public CustomLogger withAdditionalDetails(String value){
        this.log.Additional_Details__c = value;
        return this;
    }

    public CustomLogger withMaskedAdditionalDetails(String value){
        this.log.Additional_Details__c = SensitiveDataMasker.mask(value);
        return this;
    }
    
    public CustomLogger withRecordId(String value){
        this.log.Record_ID__c = value;
        return this;
    }
    
    public CustomLogger withRecordName(String value){
        this.log.Record_Name__c = value;
        return this;
    }
    
    public CustomLogger withRecordType(String value){
        this.log.Record_Type__c = value;
        return this;
    }
    
    public CustomLogger withLimitsSnapshot(String value) {
        Map<String, Object> limits = new Map<String, Object>{
            'label' => value,
            'cpuTime' => new Map<String, Integer>{
                'used' => Limits.getCpuTime(),
                'limit' => Limits.getLimitCpuTime()
            },
            'heapSize' => new Map<String, Integer>{
                'used' => Limits.getHeapSize(),
                'limit' => Limits.getLimitHeapSize()
            },
            'soqlQueries' => new Map<String, Integer>{
                'used' => Limits.getQueries(),
                'limit' => Limits.getLimitQueries()
            },
            'queryRows' => new Map<String, Integer>{
                'used' => Limits.getQueryRows(),
                'limit' => Limits.getLimitQueryRows()
            },
            'dmlStatements' => new Map<String, Integer>{
                'used' => Limits.getDmlStatements(),
                'limit' => Limits.getLimitDmlStatements()
            },
            'dmlRows' => new Map<String, Integer>{
                'used' => Limits.getDmlRows(),
                'limit' => Limits.getLimitDmlRows()
            },
            'callouts' => new Map<String, Integer>{
                'used' => Limits.getCallouts(),
                'limit' => Limits.getLimitCallouts()
            },
            'futureCalls' => new Map<String, Integer>{
                'used' => Limits.getFutureCalls(),
                'limit' => Limits.getLimitFutureCalls()
            },
            'queueableJobs' => new Map<String, Integer>{
                'used' => Limits.getQueueableJobs(),
                'limit' => Limits.getLimitQueueableJobs()
            },
            'emailInvocations' => new Map<String, Integer>{
                'used' => Limits.getEmailInvocations(),
                'limit' => Limits.getLimitEmailInvocations()
            }
        };
        String snapshot = JSON.serializePretty(limits);
        this.log.Limit_Snapshots__c = snapshot;
        return this;
    } 
    
    public SystemLog__c build(){
        insert as system log;
        return log;
    }
    
    public void buildAsync(SystemLog__c log){
        if((Limits.getLimitQueueableJobs() - Limits.getQueueableJobs()) >= 1){
            System.enqueueJob( new LoggerQueueable( log ) );
        } else {
            Database.insert(log, false, AccessLevel.SYSTEM_MODE);
        }
    }
    
    public void buildAsync(List<SystemLog__c> logRecords){
        // 100, 90
        // 100 - 90 = 10
        if((Limits.getLimitQueueableJobs() - Limits.getQueueableJobs()) >= 1){
            System.enqueueJob( new LoggerQueueable(logRecords) );
        } else {
            Database.insert(logRecords, false, AccessLevel.SYSTEM_MODE);
        }
        
    }
    
    public SystemLog__c buildWithoutInsert(){
        return log;
    }
    
}