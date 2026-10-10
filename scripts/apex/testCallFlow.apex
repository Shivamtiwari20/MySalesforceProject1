// Runs a full call through CallService: start -> end -> disposition.
// Change the phone number to match a Contact, Lead or Account in your org.
String phoneNumber = '9876543210';

// 1. Start the call
Call_Log__c callLog = CallService.startCall(
    new CallService.CallRequest(null, phoneNumber, 'Outbound', null, null, null)
);
System.debug('Started call: ' + callLog.Id);
System.debug('Linked Contact: ' + callLog.Contact__c);
System.debug('Linked Lead: ' + callLog.Lead__c);
System.debug('Linked Account: ' + callLog.Account__c);

// 2. End the call
CallService.endCall(
    new CallService.CallRequest(callLog.Id, null, null, 'Completed', null, null)
);

// 3. Save the outcome
CallService.saveDisposition(
    new CallService.CallRequest(callLog.Id, null, null, null, 'Interested', 'Customer wants a demo next week')
);

Call_Log__c saved = [
    SELECT Name, Status__c, Duration_Seconds__c, Disposition__c, Notes__c
    FROM Call_Log__c
    WHERE Id = :callLog.Id
];
System.debug('Final call log: ' + saved);
