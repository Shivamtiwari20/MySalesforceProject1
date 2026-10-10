@IsTest
private  class CallerLookupServiceTest {
    @IsTest
    static void findsContactByPhone(){
        Contact contact = new Contact(LastName = 'Sharma',Phone = '9876543210');
        insert contact;
        //SOSL returns nothing in tests unless the results are fixed up front
        Test.setFixedSearchResults(new List<Id>{contact.Id});

        Test.startTest();
        List<CallerLookupService.CallerMatch> matches =
            CallerLookupService.findByPhone('+91 98765-43210');
        Test.stopTest();

        Assert.areEqual(1, matches.size(), 'Expected exactly one match');
        Assert.areEqual(contact.Id, matches[0].recordId);
        Assert.areEqual('Contact', matches[0].objectType);
    }
    @IsTest
    static void returnEmptyListBlankPhone(){
        Assert.isTrue(CallerLookupService.findByPhone('').isEmpty());
        Assert.isTrue(CallerLookupService.findByPhone(null).isEmpty());
    }
}