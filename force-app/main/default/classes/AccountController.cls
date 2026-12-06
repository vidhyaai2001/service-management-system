public with sharing class AccountController {
   @AuraEnabled(cacheable=true)
    public static List<Account> getAccounts(Integer pageSize, Integer offsetValue) {

        return [
            SELECT Id, Name, Phone, Industry
            FROM Account
            LIMIT :pageSize
            OFFSET :offsetValue
        ];
    }

    @AuraEnabled(cacheable=true)
public static Integer getAccountCount() {
    return [SELECT COUNT() FROM Account];
}

@AuraEnabled
public static void updateAccount(Id accountId, String newName) {
    Account acc = [
        SELECT Id, Name
        FROM Account
        WHERE Id = :accountId
        LIMIT 1
    ];

    acc.Name = newName;
    update acc;
}

@AuraEnabled
public static void createAccount(String accountName, String phone) {

    Account acc = new Account();

    acc.Name = accountName;
    acc.Phone = phone;

    insert acc;
}

@AuraEnabled
public static void deleteAccount(Id accountId) {

    Account acc = [
        SELECT Id
        FROM Account
        WHERE Id = :accountId
        LIMIT 1
    ];

    delete acc;
}

@AuraEnabled
public static List<Account> getAccountsOnLoad() {
    return [
        SELECT Id, Name, Phone, Industry
        FROM Account
        LIMIT 10
    ];
}

@AuraEnabled
public static List<Account> searchAccounts(String searchKey) {
    return [
        SELECT Id, Name, Phone
        FROM Account
        WHERE Name LIKE :('%' + searchKey + '%')
        LIMIT 10
    ];
}
}