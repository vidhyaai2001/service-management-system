public class LoggerInvocable {

    @InvocableMethod(label='Create log record for tracing purpose!'
                     description ='Create the System Log record which will be helpful for tracing the issues in various environments like UAT/PROD'
                     category ='System Log'
                     iconName = 'slds:utility:bug'
                    )
    public static void log(List<Request> requestList){
        if(requestList.isEmpty() == false){
            Request req = requestList.get(0);
            /** Call the logger Framework from here **/
            SystemLog__c logger = new CustomLogger(UserInfo.getUserId())
                .withLogLevel(req.loglevel)
                .withSource(req.source)
                .withTransactionId(CustomLogger.getTransactionUUID())
                .withEnvironment(CustomLogger.ENVIRONMENT_NAME)
                .withLogMessage(req.logMessage)
                .withStackTrace(req.stackTrace)
                .withPriority(req.priority)
                .withMetodName('NA')
                .withRecordId(req.recordId)
                .withRecordName(req.recordName)
                .withRecordType(req.objectLabel)
                .buildWithoutInsert();
            logger.Flow_Type__c = req.flowType;
            logger.Flow_Interview_Guied__c = req.flowInterviewGuid;
            logger.Flow_Node__c = req.flowNode;
            insert logger;
        }
    }
    
    public class Request {
        @InvocableVariable(label='The source of the Log Record. i.e Flow' required=true)
        public String source;
        
        @InvocableVariable(label='Log level' 
                           description='Provide the Level of the Log. Valid values are DEBUG, WARN, ERROR, INFO' required=true)
        public String loglevel;
        
        @InvocableVariable(label='Priority' 
                           description='Please provide the Priority of the Log. The Valid values are High, Medium & Low' required=true)
        public String priority;
        
        @InvocableVariable(label='Log Title' 
                           description='Title of the Log. e.g. Error While creating Contact Record' required=true)
        public String logMessage;
        
        @InvocableVariable(label='Log Details' 
                           description='More information about the log. eg. error details or informational value' required=true)
        public String stackTrace;
        
        @InvocableVariable(label='Type of Flow' 
                           description='Valid values are Screen Flow, Record Trigger Flow, Scheduled Flow, Auto launched Flow, Approval Process Flow, Platform Event Trigger Flow' required=true)
        public String flowType;
        
        @InvocableVariable(label='Flow Element Name' 
                           description='Provide the label of the Element which is Failing.' required=true)
        public String flowNode;
        
        @InvocableVariable(label='Unique GUID' required=true)
        public String flowInterviewGuid;
        
        @InvocableVariable(label='Additional Information'
                           description ='Provide more information which will be helpful in case of debugging. i.e. Record Information, field values & etc.' required=false)
        public String additionalDetails;
        
        @InvocableVariable(label='Id of the record which is failing' required=false)
        public String recordId;
        
        @InvocableVariable(label='The name identifier' description ='The The name identifier. eg. CaseNumber for case, name for Account' required=false)
        public String recordName;
        
        @InvocableVariable(label='Object Label' description ='The Object level. eg. Account, Opportunity, Order, System Log & etc.' required=false)
        public String objectLabel;
        
    }
}