/*Created and updates Call_Log__c records as a call moves through its lifecycle.
 * Called from other Apex classes only, so every method takes a CallRequest wrapper.
*/
public with sharing class CallService {

    public class CallServiceException extends Exception {}

    public class CallRequest {
        public Id callLogId;
        public String phoneNumber;
        public String direction;
        public String finalStatus;
        public String disposition;
        public String notes;

        public CallRequest(Id callLogId, String phoneNumber, String direction, String finalStatus, String disposition, String notes) {
            this.callLogId = callLogId;
            this.phoneNumber = phoneNumber;
            this.direction = direction;
            this.finalStatus = finalStatus;
            this.disposition = disposition;
            this.notes = notes;
        }
    }

    public static Call_Log__c startCall(CallRequest wrapperRequest) {
        if (wrapperRequest == null || String.isBlank(wrapperRequest.phoneNumber)) {  //Number khaali hai?  → Haan → ❌ Error throw karo, aage mat badho
            throw new CallServiceException('Phone number is required to start a call.');
        }

        Call_Log__c callLog = new Call_Log__c(           //Naya Call_Log__c taiyaar karo:
            Phone_Number__c = wrapperRequest.phoneNumber,
            Direction__c = wrapperRequest.direction,
            Status__c = 'Ringing',
            Start_Time__c = Datetime.now(),
            Agent__c = UserInfo.getUserId(),
            Provider__c = 'Mock'
        );
        linkCaller(callLog);  // number kiska hai, wo record jodo

        insert as user callLog;  //database mein save
        return callLog;         //bana hua record wapas bhejo
    }

    public static Call_Log__c endCall(CallRequest wrapperRequest) {
        requireCallLogId(wrapperRequest);

        Call_Log__c callLog = [
            SELECT Id, Start_Time__c
            FROM Call_Log__c
            WHERE Id = :wrapperRequest.callLogId
            WITH USER_MODE
        ];
        callLog.Status__c = wrapperRequest.finalStatus;
        callLog.End_Time__c = Datetime.now();
        if (callLog.Start_Time__c != null) {
            callLog.Duration_Seconds__c =
                (callLog.End_Time__c.getTime() - callLog.Start_Time__c.getTime()) / 1000;
        }

        update as user callLog;
        return callLog;
    }

    public static void saveDisposition(CallRequest wrapperRequest) {  //result aur notes save (line 65–73)
        requireCallLogId(wrapperRequest);

        update as user new Call_Log__c(
            Id = wrapperRequest.callLogId,
            Disposition__c = wrapperRequest.disposition,
            Notes__c = wrapperRequest.notes
        );
    }

    // Links the call to the first matching Contact, Lead and Account
    private static void linkCaller(Call_Log__c callLog) {  //linkCaller(): yahan aapki pehli class kaam aayi
        for (CallerLookupService.CallerMatch match : CallerLookupService.findByPhone(callLog.Phone_Number__c)) {
            if (match.objectType == 'Contact' && callLog.Contact__c == null) {
                callLog.Contact__c = match.recordId;
            } else if (match.objectType == 'Lead' && callLog.Lead__c == null) {
                callLog.Lead__c = match.recordId;
            } else if (match.objectType == 'Account' && callLog.Account__c == null) {
                callLog.Account__c = match.recordId;
            }
        }
    }

    private static void requireCallLogId(CallRequest wrapperRequest) {
        if (wrapperRequest == null || wrapperRequest.callLogId == null) {
            throw new CallServiceException('Call log Id is required.');
        }
    }
}
