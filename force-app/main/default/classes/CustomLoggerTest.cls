public class CustomLoggerTest {
    
    public static void runAll(){
        run();
        //run1();
    }

    // CustomLoggerTest.run();
    public static void run(){
        
        Account acc = [SELECT Id, Name FROM Account LIMIT 1];
        update acc;
        List<Case> caseRecords = [SELECT Id, CaseNumber FROM Case WHERE AccountId =: acc.Id];
        
        update caseRecords;
        
        SystemLog__c logger = new CustomLogger(UserInfo.getUserId())
            .withLogLevel('DEBUG')
            .withSource('SystemLogPiiMaskAction')
            .withTransactionId(CustomLogger.getTransactionUUID())
            .withEnvironment(CustomLogger.ENVIRONMENT_NAME)
            .withLogMessage('Reusable, object-agnostic utility that redacts sensitive information')
            .withProject(Project_Config__mdt.getInstance('Max_fit_event_management').Project_ID__c)
            .withAdditionalDetails('contact email - emailc@d.com, Phone - 555-123-4567 ')
            .withStackTrace('withStackTrace password=hunter2')
            .withPriority('High')
            .withMetodName('maskSystemLogs')
            .withLineNumber(234)
            .withLimitsSnapshot('After All processes!')
            .buildWithoutInsert();
        logger.Status__c = 'Success';
        insert logger;
    }
    
    public static void run1(){
        SystemLog__c logger = new CustomLogger(UserInfo.getUserId())
            .withLogLevel('DEBUG')
            .withSource('CustomLoggerTest')
            .withTransactionId(CustomLogger.getTransactionUUID())
            .withEnvironment(CustomLogger.ENVIRONMENT_NAME)
            .withLogMessage('Logging Framework Testing - CustomLogger.getTransactionUUID()')
            .withProject(Project_Config__mdt.getInstance('Stripe_Payment_Integration').Project_Id__c)
            .buildWithoutInsert();
        logger.Additional_Details__c = 'Additional Details';
        logger.Status__c = 'Success';
        insert logger;
    }
}