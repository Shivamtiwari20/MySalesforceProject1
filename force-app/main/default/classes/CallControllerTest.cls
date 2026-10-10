@IsTest
private class CallControllerTest {
    @isTest
    static void startCallCreatesCallLog(){
        String requestJson = JSON.serialize(new Map<String,Object>{
            'phoneNumber' => '9876543210',
            'direction' => 'Outbound'
        });
        Test.startTest();
        Call_Log__c callLog = CallController.startCall(requestJson);
        Test.stopTest();

        Assert.isNotNull(callLog.Id, 'Call log should be saved');
        Assert.areEqual('Ringing', callLog.Status__c);
        Assert.areEqual('Outbound', callLog.Direction__c);
    }

    @IsTest
    static void endCallMarksCallCompleted(){
        Call_Log__c callLog = new Call_Log__c(
            Phone_Number__c = '9876543210',
            Start_Time__c = Datetime.now().addSeconds(-30)
        );
        insert callLog;
        String requestJson = JSON.serialize(new Map<String, Object>{
            'callLogId' => callLog.Id,
            'finalStatus' => 'Completed'
        });
        Test.startTest();
        Call_Log__c ended = CallController.endCall(requestJson);
        Test.stopTest();

        Assert.areEqual('Completed', ended.Status__c);
        Assert.isNotNull(ended.End_Time__c);
    }
    
    @IsTest
    static void saveDispositionStoresOutcome() {
        Call_Log__c callLog = new Call_Log__c(Phone_Number__c = '9876543210');
        insert callLog;
        String requestJson = JSON.serialize(new Map<String, Object>{
            'callLogId' => callLog.Id,
            'disposition' => 'Callback',
            'notes' => 'Call back after 5 PM'
        });

        Test.startTest();
        CallController.saveDisposition(requestJson);
        Test.stopTest();

        Call_Log__c saved = [SELECT Disposition__c, Notes__c FROM Call_Log__c WHERE Id = :callLog.Id];
        Assert.areEqual('Callback', saved.Disposition__c);
        Assert.areEqual('Call back after 5 PM', saved.Notes__c);
    }

    @IsTest
    static void emptyRequestReturnsReadableError() {
        try {
            CallController.startCall('');
            Assert.fail('Expected an AuraHandledException');
        } catch (AuraHandledException e) {
            Assert.areEqual('Request is empty.', e.getMessage());
        }
    }

    @IsTest
    static void missingCallLogIdReturnsReadableError() {
        String requestJson = JSON.serialize(new Map<String, Object>{
            'callLogId' => '',
            'finalStatus' => 'Completed'
        });
        try {
            CallController.endCall(requestJson);
            Assert.fail('Expected an AuraHandledException');
        } catch (AuraHandledException e) {
            Assert.areEqual('Call log Id is required.', e.getMessage());
        }
    }

    @IsTest
    static void saveDispositionWithoutIdReturnsReadableError() {
        try {
            CallController.saveDisposition('{"disposition":"Resolved"}');
            Assert.fail('Expected an AuraHandledException');
        } catch (AuraHandledException e) {
            Assert.areEqual('Call log Id is required.', e.getMessage());
        }
    }
}