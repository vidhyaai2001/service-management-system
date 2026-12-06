/**
 * SensitiveDataMasker
 * -------------------
 * Reusable, object-agnostic utility that redacts sensitive information
 * (PII / PCI / PHI / secrets) from free-text strings before they are
 * persisted or logged.
 *
 * It is intentionally free of any dependency on System_Log__c so it can be
 * reused by triggers, batch jobs, LWC controllers, etc. The Flow entry point
 * lives in SystemLogPiiMaskAction.
 *
 * What it masks:
 *   - Secrets in key=value form (password, token, api_key, secret, bearer ...)
 *   - Email addresses            -> keeps first letter + domain
 *   - Credit / debit cards (PCI) -> keeps last 4 digits
 *   - Social Security numbers    -> keeps last 4 digits
 *   - Phone numbers              -> keeps last 4 digits
 *   - IPv4 addresses             -> fully masked
 *
 * NOTE: This is a defense-in-depth helper, not a substitute for keeping
 * sensitive data out of logs in the first place.
 */
public with sharing class SensitiveDataMasker {
    // The categories of data this class can mask.
    public enum MaskType {
        SECRET,
        EMAIL,
        CREDIT_CARD,
        SSN,
        PHONE,
        IP
    }

    // Applied by mask(String) when the caller does not specify a subset.
    private static final Set<MaskType> ALL_TYPES = new Set<MaskType>{
        MaskType.SECRET,
        MaskType.EMAIL,
        MaskType.CREDIT_CARD,
        MaskType.SSN,
        MaskType.PHONE,
        MaskType.IP
    };

    // key : value  /  key = value   e.g.  password=hunter2 , Authorization: Bearer abc.def
    private static final Pattern SECRET_PATTERN = Pattern.compile(
        '(?i)(password|passwd|pwd|token|api[_-]?key|secret|authorization|bearer|access[_-]?token|client[_-]?secret)(\\s*[:=]\\s*)(\\S+)'
    );

    private static final Pattern EMAIL_PATTERN = Pattern.compile(
        '[A-Za-z0-9._%+\\-]+@[A-Za-z0-9.\\-]+\\.[A-Za-z]{2,}'
    );

    // 13-19 digits, optionally split into groups by spaces or hyphens.
    private static final Pattern CREDIT_CARD_PATTERN = Pattern.compile(
        '\\b(?:\\d[ \\-]?){13,19}\\b'
    );

    // 123-45-6789 / 123 45 6789 / 123456789
    private static final Pattern SSN_PATTERN = Pattern.compile(
        '\\b\\d{3}[ \\-]?\\d{2}[ \\-]?\\d{4}\\b'
    );

    // (555) 123-4567 / 555-123-4567 / +1 555 123 4567 / 5551234567
    private static final Pattern PHONE_PATTERN = Pattern.compile(
        '\\+?\\d{0,3}[ \\-.]?\\(?\\d{3}\\)?[ \\-.]?\\d{3}[ \\-.]?\\d{4}'
    );

    private static final Pattern IP_PATTERN = Pattern.compile(
        '\\b\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\.\\d{1,3}\\b'
    );

    /**
     * Masks every supported category of sensitive data in the given text.
     */
    public static String mask(String input) {
        return mask(input, ALL_TYPES);
    }

    /**
     * Masks only the requested categories. Order matters: secrets and cards
     * are handled before the broader phone pattern so digits are not
     * partially consumed by the wrong rule.
     */
    public static String mask(String input, Set<MaskType> types) {
        if (String.isBlank(input) || types == null || types.isEmpty()) {
            return input;
        }
        String result = input;

        if (types.contains(MaskType.SECRET)) {
            // Preserve the key, mask the value:  password=abc  ->  password=****
            result = SECRET_PATTERN.matcher(result).replaceAll('$1$2***REDACTED****');
        }
        if (types.contains(MaskType.EMAIL)) {
            result = maskEmails(result);
        }
        if (types.contains(MaskType.CREDIT_CARD)) {
            result = maskKeepingLast(result, CREDIT_CARD_PATTERN, 4);
        }
        if (types.contains(MaskType.SSN)) {
            result = maskKeepingLast(result, SSN_PATTERN, 4);
        }
        if (types.contains(MaskType.PHONE)) {
            result = maskKeepingLast(result, PHONE_PATTERN, 4);
        }
        if (types.contains(MaskType.IP)) {
            result = maskKeepingLast(result, IP_PATTERN, 0);
        }
        return result;
    }

    /**
     * Replaces every match of the pattern with a masked version that keeps the
     * final `keep` alphanumeric characters and preserves any separators.
     * Apex's Matcher has no appendReplacement, so we rebuild the string using
     * match start/end offsets.
     */
    private static String maskKeepingLast(String input, Pattern pat, Integer keep) {
        Matcher m = pat.matcher(input);
        String result = '';
        Integer lastEnd = 0;
        while (m.find()) { // 9876543210
            result += input.substring(lastEnd, m.start());
            result += maskToken(m.group(), keep);
            lastEnd = m.end();
        }
        result += input.substring(lastEnd);
        return result;
    }

    /**
     * Masks all but the last `keep` alphanumeric characters of a token,
     * leaving separators (spaces, hyphens, dots, parentheses) intact.
     */
    private static String maskToken(String token, Integer keep) {
        Integer alnumTotal = 0;
        for (Integer i = 0; i < token.length(); i++) {
            if (token.substring(i, i + 1).isAlphanumeric()) {
                alnumTotal++;
            }
        }
        Integer seen = 0;
        String result = '';
        for (Integer i = 0; i < token.length(); i++) {
            String c = token.substring(i, i + 1);
            if (c.isAlphanumeric()) {
                seen++;
                result += (seen > alnumTotal - keep) ? c : '*';
            } else {
                result += c;
            }
        }
        return result;
    }

    /**
     * Masks email local parts, keeping the first character and the full domain:
     *   john.doe@acme.com  ->  j****@acme.com
     */
    private static String maskEmails(String input) {
        Matcher m = EMAIL_PATTERN.matcher(input);
        String result = '';
        Integer lastEnd = 0;
        while (m.find()) {
            result += input.substring(lastEnd, m.start());
            String email = m.group();
            Integer at = email.indexOf('@');
            String local = email.substring(0, at);
            String domain = email.substring(at); // includes '@'
            // Keep the first character for multi-char locals; fully mask very
            // short locals so a 1-character name isn't left fully exposed.
            String maskedLocal = local.length() <= 1
                ? '****'
                : local.substring(0, 1) + '****';
            result += maskedLocal + domain;
            lastEnd = m.end();
        }
        result += input.substring(lastEnd);
        return result;
    }
}