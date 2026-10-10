/*Find the contact, Lead Or Account that owns a given phone number
    *Used for screen pop when a call comes in.
    */
public with sharing class CallerLookupService {
    private static final Integer LOCAL_NUMBER_LENGTH = 10;
    public class CallerMatch{
        @AuraEnabled public Id recordId;
        @AuraEnabled public String name;
        @AuraEnabled public String objectType;
    }

    public static List<CallerMatch> findByPhone(String phoneNumber){
        List<CallerMatch> matches = new List<CallerMatch>();
        String searchTerm = normalize(phoneNumber); //normalize ka kaam hai: phone number ko ek standard shape mein laana, search karne se pehle
        if(String.isBlank(searchTerm)){
            return matches;
        }

        List<List<SObject>> results = [FIND :searchTerm IN PHONE FIELDS
                                        RETURNING
                                               Contact(Id, Name),
                                               Lead(Id, Name Where IsConverted = false),
                                               Account(Id, Name)
                                               LIMIT 10];

        for(List<SObject> objectResults : results){
            for(SObject record : objectResults){
                callerMatch match = new CallerMatch();
                match.recordId = record.Id;
                match.name = (String) record.get('Name');
                match.objectType = record.getSObjectType().getDescribe().getName();
                matches.add(match);
            }
        }
        return matches;
    }
    //keep digits only and drops the country code, e.g. "+91 98765-43210" -> "9876543210"
    private static String normalize(String phoneNumber){
        if(String.isBlank(phoneNumber)){
            return null;
        }
        String digits = phoneNumber.replaceAll('[^0-9]', '');
        return digits.length() > LOCAL_NUMBER_LENGTH ? digits.right(LOCAL_NUMBER_LENGTH) : digits;
    }
}