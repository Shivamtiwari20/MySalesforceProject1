/**
 * Entry point for LWC components. Receives a JSON string from the UI,
 * turns it into a CallService.CallRequest and delegates to CallService.
 */

public with sharing class CallController {
    @AuraEnabled
    public static Call_Log__c startCall(String requestJson){
        try{
            Map<String, Object> data = parse(requestJson);
            return CallService.startCall(new CallService.CallRequest(
                null,
                (String) data.get('phoneNumber'),
                (String) data.get('direction'),
                null,
                null,
                null
            ));
        }catch(Exception e){
            throw toAuraException(e);
        }
    } 
    @AuraEnabled
    public static Call_Log__c endCall(String requestJson) {
        try {
            Map<String, Object> data = parse(requestJson);
            return CallService.endCall(new CallService.CallRequest(
                toId(data.get('callLogId')),
                null,
                null,
                (String) data.get('finalStatus'),
                null,
                null
            ));
        } catch (Exception e) {
            throw toAuraException(e);
        }
    }

    @AuraEnabled
    public static void saveDisposition(String requestJson) {
        try {
            Map<String, Object> data = parse(requestJson);
            CallService.saveDisposition(new CallService.CallRequest(
                toId(data.get('callLogId')),
                null,
                null,
                null,
                (String) data.get('disposition'),
                (String) data.get('notes')
            ));
        } catch (Exception e) {
            throw toAuraException(e);
        }
    } 
    private static Map<String, Object> parse(String requestJson){
        if(String.isBlank(requestJson)){
            throw new CallService.CallServiceException('Request is empty.');
        }
        return (Map<String, Object>) JSON.deserializeUntyped(requestJson);
    }

    private static Id toId(Object value){
        String text = (String) value;
        return String.isBlank(text) ? null : Id.valueOf(text);
    }
     // Keeps the real message visible in the LWC and in tests
     private static AuraHandledException toAuraException(Exception e){
        AuraHandledException error = new AuraHandledException(e.getMessage());
        error.setMessage(e.getMessage());
        return error;
     }
}