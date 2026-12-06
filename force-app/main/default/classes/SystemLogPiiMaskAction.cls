/**
 * SystemLogPiiMaskAction
 * ----------------------
 * Flow entry point (Invocable Apex) that masks sensitive information in the
 * free-text fields of a System Log record.
 *
 * Recommended usage: a BEFORE-SAVE record-triggered Flow on System_Log__c.
 *   1. Trigger: A record is created or updated.
 *   2. Action : "Mask Sensitive Data on System Log", pass {!$Record}.
 *   3. Map the returned record's fields back onto {!$Record}
 *      (or use the individual masked outputs).
 * Because it runs before save, the masked values are what gets committed to the
 * database - the raw PII is never stored.
 *
 * The heavy lifting is delegated to SensitiveDataMasker so the same rules can be
 * reused outside of Flow.
 */
public with sharing class SystemLogPiiMaskAction {
    // Free-text fields most likely to contain sensitive data. Override per call
    // via Request.fieldsToMask when needed.
    private static final List<String> DEFAULT_FIELDS = new List<String>{
        'Log_Message__c',
        'Stack_Trace__c',
        'Additional_Details__c',
        'Resolution_Notes__c',
        'Source__c'
    };

    public class Request {
        @InvocableVariable(
            label='System Log Record'
            description='The System Log record to sanitize. Pass {!$Record} from a before-save flow.'
            required=true
        )
        public SystemLog__c record;

        @InvocableVariable(
            label='Fields to Mask (optional)'
            description='Comma-separated field API names to mask. Leave blank to use the default text fields.'
        )
        public String fieldsToMask;
    }

    public class Result {
        @InvocableVariable(label='Masked Record')
        public SystemLog__c record;

        @InvocableVariable(label='Changed')
        public Boolean changed;
    }

    @InvocableMethod(
        label='Mask Sensitive Data on System Log'
        description='Redacts PII/PCI/PHI (emails, cards, SSNs, phones, IPs, secrets) from System Log text fields.'
        category='System Log'
    )
    public static List<Result> maskSystemLogs(List<Request> requests) {
        List<Result> results = new List<Result>();

        for (Request req : requests) {
            Result res = new Result();
            SystemLog__c record = req.record;
            Boolean changed = false;

            if (record != null) {
                for (String field : resolveFields(req.fieldsToMask)) {
                    changed = maskField(record, field) || changed;
                }
            }

            res.record = record;
            res.changed = changed;
            results.add(res);
        }
        return results;
    }

    /**
     * Reads one field, masks its string value, and writes it back if it changed.
     * Unknown or non-text fields are skipped safely so a bad config never blows
     * up the whole save.
     * @return true if the field value was modified.
     */
    private static Boolean maskField(SystemLog__c record, String field) {
        try {
            Object value = record.get(field);
            if (value instanceof String && value <> null) {
                String original = (String) value;
                String masked = SensitiveDataMasker.mask(original);
                if (masked != original) {
                    record.put(field, masked);// record.Log_Message__c = '';
                    return true;
                }
            }
        } catch (SObjectException e) {
            // Field not present on the record / not queried - skip quietly.
        }
        return false;
    }

    private static List<String> resolveFields(String csv) {
        if (String.isBlank(csv)) {
            return DEFAULT_FIELDS;
        }
        List<String> fields = new List<String>();
        for (String raw : csv.split(',')) {
            String trimmed = raw.trim();
            if (String.isNotBlank(trimmed)) {
                fields.add(trimmed);
            }
        }
        return fields.isEmpty() ? DEFAULT_FIELDS : fields;
    }
}