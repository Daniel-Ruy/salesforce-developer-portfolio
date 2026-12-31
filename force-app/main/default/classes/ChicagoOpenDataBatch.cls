public with sharing class ChicagoOpenDataBatch implements Database.Batchable<Integer>, Database.AllowsCallouts {

    private static final Integer PAGE_SIZE = 10;

    public Iterable<Integer> start(Database.BatchableContext context) {

        Integer totalValueRecords = getTotalInspectionCount();

        if(totalValueRecords == null || totalValueRecords <= 0 ){
            return new List<Integer>();
        }
        else{
            List<Integer> offsets = new List<Integer>();

            for(Integer i = 0; i < totalValueRecords; i += PAGE_SIZE){
                offsets.add(i);
            }
            return offsets;
        }
    }

    public void execute(Database.BatchableContext context, List<Integer> offset) {

        List<Food_Inspection__c> recordsToInsert = new List<Food_Inspection__c>();

        for (Integer actualOffset : offset) {

            List<ChicagoOpenDataWrapper> wrappers = ChicagoOpenDataWrapper.parse(fetchInspections(actualOffset).getBody());
            
            for (ChicagoOpenDataWrapper wrapper : wrappers) {
                Food_Inspection__c record = new Food_Inspection__c();
                record.ExternalId__c = wrapper.inspection_id != null ? wrapper.inspection_id : null;
                record.Name = wrapper.dba_name != null ? wrapper.dba_name : null;
                record.FacilityType__c = wrapper.facility_type != null ? wrapper.facility_type : null;
                record.InspectionDate__c = wrapper.inspection_date != null ? Date.valueOf(wrapper.inspection_date) : null;
                record.Result__c = wrapper.results != null ? wrapper.results : null;

                recordsToInsert.add(record);
            }
        }
        upsert recordsToInsert ExternalId__c;
    }

    public void finish(Database.BatchableContext context) {
        System.debug('Finilized with sucess');
    }

    public static Integer getTotalInspectionCount(){
        String relativePath = 'resource/4ijn-s7e5.json?$select=count(*)';

        List<ChicagoOpenDataWrapper> wrappers = ChicagoOpenDataWrapper.parse(calloutInspection(relativePath).getBody());
        return Integer.valueOf(wrappers[0].count);
    }

    public static HttpResponse fetchInspections(Integer offset){
        String relativePath = 'resource/4ijn-s7e5.json?$limit=' +
            String.valueOf(PAGE_SIZE) +
            '&$offset=' +
            String.valueOf(offset) +
            '&$order=inspection_id';

        return calloutInspection(relativePath);
    }

    public static HttpResponse calloutInspection(String relativePath){

        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:ChicagoOpenData/' + relativePath);
        req.setMethod('GET');

        HttpResponse res = http.send(req);
        Integer statusCode = res.getStatusCode();
        if (statusCode >= 200 && statusCode < 300) {
            return res;
        } else {
            throw new CalloutException(
                'Falha na API - Status: ' + res.getStatusCode() + ' (' + res.getStatus() + ') | Body: ' + res.getBody()
            );
        }
    }
}
