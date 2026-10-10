@IsTest
private class CallServiceTest {

    @IsTest
    static void startCallLinksCallerAndSetsDefaults() {
        Contact contact = new Contact(LastName = 'Verma', Phone = '9876543210');
        insert contact;
        // SOSL returns nothing in tests unless the results are fixed up front
        Test.setFixedSearchResults(new List<Id>{ contact.Id });

        Test.startTest();
        Call_Log__c callLog = CallService.startCall(
            new CallService.CallRequest(null, '+91 98765 43210', 'Inbound', null, null, null)
        );
        Test.stopTest();

        Call_Log__c saved = [
            SELECT Contact__c, Direction__c, Status__c, Agent__c, Start_Time__c
            FROM Call_Log__c
            WHERE Id = :callLog.Id
        ];
        Assert.areEqual(contact.Id, saved.Contact__c, 'Call should be linked to the caller');
        Assert.areEqual('Inbound', saved.Direction__c);
        Assert.areEqual('Ringing', saved.Status__c);
        Assert.areEqual(UserInfo.getUserId(), saved.Agent__c);
        Assert.isNotNull(saved.Start_Time__c);
    }

    @IsTest
    static void endCallSetsDurationAndStatus() {
        Call_Log__c callLog = new Call_Log__c(
            Phone_Number__c = '9876543210',
            Status__c = 'Connected',
            Start_Time__c = Datetime.now().addSeconds(-90)
        );
        insert callLog;

        Test.startTest();
        CallService.endCall(new CallService.CallRequest(callLog.Id, null, null, 'Completed', null, null));
        Test.stopTest();

        Call_Log__c saved = [
            SELECT Status__c, End_Time__c, Duration_Seconds__c
            FROM Call_Log__c
            WHERE Id = :callLog.Id
        ];
        Assert.areEqual('Completed', saved.Status__c);
        Assert.isNotNull(saved.End_Time__c);
        Assert.isTrue(saved.Duration_Seconds__c >= 90, 'Duration should be at least 90 seconds');
    }

    @IsTest
    static void saveDispositionStoresOutcomeAndNotes() {
        Call_Log__c callLog = new Call_Log__c(Phone_Number__c = '9876543210');
        insert callLog;

        Test.startTest();
        CallService.saveDisposition(
            new CallService.CallRequest(callLog.Id, null, null, null, 'Interested', 'Wants a demo next week')
        );
        Test.stopTest();

        Call_Log__c saved = [SELECT Disposition__c, Notes__c FROM Call_Log__c WHERE Id = :callLog.Id];
        Assert.areEqual('Interested', saved.Disposition__c);
        Assert.areEqual('Wants a demo next week', saved.Notes__c);
    }

    @IsTest
    static void startCallRequiresPhoneNumber() {
        try {
            CallService.startCall(new CallService.CallRequest(null, '', 'Outbound', null, null, null));
            Assert.fail('Expected a CallServiceException');
        } catch (CallService.CallServiceException e) {
            Assert.isTrue(e.getMessage().contains('Phone number'));
        }
    }

    @IsTest
    static void endCallRequiresCallLogId() {
        try {
            CallService.endCall(new CallService.CallRequest(null, null, null, 'Completed', null, null));
            Assert.fail('Expected a CallServiceException');
        } catch (CallService.CallServiceException e) {
            Assert.isTrue(e.getMessage().contains('Call log Id'));
        }
    }
}
