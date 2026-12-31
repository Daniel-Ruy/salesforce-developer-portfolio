public with sharing class DummyAPIQueue implements Queueable, Database.AllowsCallouts {

    private static final Integer MAX_CALLOUTS_PER_QUEUE = 80;
    private static final Integer PAGE_LIMIT = 10;
    private Integer skip;

    public DummyAPIQueue(Integer skip) {
        this.skip = (skip != null) ? skip : 0;
    }

    public void execute(QueueableContext context) {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setMethod('GET');

        List<ExternalProduct__c> recordsToInsert = new List<ExternalProduct__c>();
        Boolean hasMoreRecords = false;

        for (Integer i = 0; i < MAX_CALLOUTS_PER_QUEUE; i++) {
            String endpoint = 'callout:DummyAPI?limit=' + PAGE_LIMIT + '&skip=' + this.skip;
            req.setEndpoint(endpoint);

            HttpResponse res = http.send(req);

            if (res.getStatusCode() == 200) {
                Dummy_WrapperClass wrapper = Dummy_WrapperClass.parse(res.getBody());

                for (Dummy_WrapperClass.products prod : wrapper.products) {
                    ExternalProduct__c record = new ExternalProduct__c();
                    record.Name = prod.title;
                    record.Price__c = prod.price;
                    record.ExternalId__c = prod.id != null ? String.valueOf(prod.id) : null;
                    recordsToInsert.add(record);
                }

                this.skip += PAGE_LIMIT;

                if (this.skip < wrapper.total) {
                    hasMoreRecords = true;
                } else {
                    hasMoreRecords = false;
                    break;
                }
            } else {
                throw new CalloutException(
                    'Falha na API - Status: ' + res.getStatusCode() + ' (' + res.getStatus() + ') | Body: ' + res.getBody()
                );
            }
        }

        if (!recordsToInsert.isEmpty()) {
            insert recordsToInsert;
        }

        if (hasMoreRecords && !Test.isRunningTest()) {
            System.enqueueJob(new DummyAPIQueue(this.skip));
        }
    }
}
