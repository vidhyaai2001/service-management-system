/**
 * Unit tests for SensitiveDataMasker and the SystemLogPiiMaskAction Flow action.
 */
@IsTest(testFor='ApexClass:SensitiveDataMasker, ApexClass:SystemLogPiiMaskAction')
private class SensitiveDataMaskerTest {
    @IsTest
    static void masksEmail() {
        String out = SensitiveDataMasker.mask('Contact john.doe@acme.com for help');
        System.assert(out.contains('j****@acme.com'), 'Email local part should be masked: ' + out);
        System.assert(!out.contains('john.doe@acme.com'), 'Raw email must be gone: ' + out);
    }

    @IsTest
    static void masksCreditCardKeepingLastFour() {
        String out = SensitiveDataMasker.mask('card 4111-1111-1111-1234 charged');
        System.assert(out.contains('1234'), 'Last 4 should be preserved: ' + out);
        System.assert(!out.contains('4111'), 'Leading digits must be masked: ' + out);
    }

    @IsTest
    static void masksSsnKeepingLastFour() {
        String out = SensitiveDataMasker.mask('SSN 123-45-6789');
        System.assert(out.contains('6789'), 'Last 4 should be preserved: ' + out);
        System.assert(!out.contains('123-45-6789'), 'Raw SSN must be gone: ' + out);
    }

    @IsTest
    static void masksPhone() {
        String out = SensitiveDataMasker.mask('call (555) 123-4567 now');
        System.assert(out.contains('4567'), 'Last 4 should be preserved: ' + out);
        System.assert(!out.contains('555) 123'), 'Phone prefix must be masked: ' + out);
    }

    @IsTest
    static void masksIpAddress() {
        String out = SensitiveDataMasker.mask('from 192.168.10.55 today');
        System.assert(!out.contains('192.168.10.55'), 'IP must be masked: ' + out);
        System.assert(out.contains('.'), 'Dots should remain: ' + out);
    }

    @IsTest
    static void masksSecretsKeepingKey() {
        String out = SensitiveDataMasker.mask('password=hunter2 api_key: sk_live_ABC123');
        System.assert(out.contains('password=****'), 'Password value masked, key kept: ' + out);
        System.assert(!out.contains('hunter2'), 'Secret value must be gone: ' + out);
        System.assert(!out.contains('sk_live_ABC123'), 'API key must be gone: ' + out);
    }

    @IsTest
    static void blankInputIsReturnedUnchanged() {
        System.assertEquals(null, SensitiveDataMasker.mask(null));
        System.assertEquals('', SensitiveDataMasker.mask(''));
    }

    @IsTest
    static void selectiveTypeMaskingLeavesOthersAlone() {
        // Only mask emails; a phone number in the same string should survive.
        String out = SensitiveDataMasker.mask(
            'a@b.com 555-123-4567',
            new Set<SensitiveDataMasker.MaskType>{ SensitiveDataMasker.MaskType.EMAIL }
        );
        System.assert(out.contains('555-123-4567'), 'Phone should be untouched: ' + out);
        System.assert(!out.contains('a@b.com'), 'Email should be masked: ' + out);
    }

    @IsTest
    static void flowActionMasksDefaultFields() {
        SystemLog__c log = new SystemLog__c(
            Log_Message__c = 'user john.doe@acme.com card 4111111111111234',
            Stack_Trace__c = 'token=abcdef123456'
        );

        SystemLogPiiMaskAction.Request req = new SystemLogPiiMaskAction.Request();
        req.record = log;

        Test.startTest();
        List<SystemLogPiiMaskAction.Result> results =
            SystemLogPiiMaskAction.maskSystemLogs(
                new List<SystemLogPiiMaskAction.Request>{ req }
            );
        Test.stopTest();

        SystemLogPiiMaskAction.Result res = results[0];
        System.assertEquals(true, res.changed, 'Record should have been changed');
        System.assert(!res.record.Log_Message__c.contains('john.doe@acme.com'), 'Email not masked');
        System.assert(!res.record.Log_Message__c.contains('4111'), 'Card not masked');
        System.assert(res.record.Stack_Trace__c.contains('token=****'), 'Token not masked');
    }

    @IsTest
    static void flowActionHonorsCustomFieldList() {
        SystemLog__c log = new SystemLog__c(
            Log_Message__c = 'email a@b.com',
            Additional_Details__c = 'email c@d.com'
        );

        SystemLogPiiMaskAction.Request req = new SystemLogPiiMaskAction.Request();
        req.record = log;
        req.fieldsToMask = 'Log_Message__c';

        List<SystemLogPiiMaskAction.Result> results =
            SystemLogPiiMaskAction.maskSystemLogs(
                new List<SystemLogPiiMaskAction.Request>{ req }
            );

        // Only Log_Message__c was requested, so Additional_Details__c is untouched.
        System.assert(!results[0].record.Log_Message__c.contains('a@b.com'), 'Requested field not masked');
        System.assert(results[0].record.Additional_Details__c.contains('c@d.com'), 'Non-requested field should be untouched');
    }

    @IsTest
    static void flowActionHandlesNullRecord() {
        SystemLogPiiMaskAction.Request req = new SystemLogPiiMaskAction.Request();
        req.record = null;

        List<SystemLogPiiMaskAction.Result> results =
            SystemLogPiiMaskAction.maskSystemLogs(
                new List<SystemLogPiiMaskAction.Request>{ req }
            );
        System.assertEquals(false, results[0].changed, 'Null record should report no change');
    }
}