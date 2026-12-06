public class RecursionHandling {
    public static boolean isExceuted = false;
    public static void recursiveCallHandling(List<Contact> conList){
        system.debug('hello');
        List<Case> l= new List<Case>();
        for(Contact con : conList){
            if(con.Department == 'Testing')
            {
                Case cs= new Case();
                cs.Subject = 'Testing';
                cs.ContactId = con.id;
                l.add(cs);
            }
            insert l;
                if(isExceuted == false)
                {
                    isExceuted = true;
            Contact c = new Contact();
            c.FirstName = 'test';
            c.LastName = 'Record';
            c.Department = 'Testing';
            c.Email = 'test' + System.currentTimeMillis() + '@example.com';
            insert c;
            }
            
        }
    }
}