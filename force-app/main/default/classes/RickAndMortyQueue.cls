public with sharing class RickAndMortyQueue implements Queueable, Database.AllowsCallouts {

    private static final Integer MAX_CALLOUTS_PER_QUEUE = 50;
    private String nextURL;

    public RickAndMortyQueue(String nextURL) {
        this.nextURL = nextURL != null ? nextURL : null;
    }

    public void execute(QueueableContext context) {
        String endpoint;
        Boolean hasMoreRecords = false;
        List<ExternalCharacter__c> recordsToInsert = new List<ExternalCharacter__c>();

        for(Integer i = 0; i < MAX_CALLOUTS_PER_QUEUE; i++){

            if(String.isBlank(this.nextURL)){
                endpoint = 'callout:RickMortyAPI/api/character';
            }else{
                Url parsedUrl = new Url(this.nextURL);
                String relativePath = parsedUrl.getPath();
                if(String.isNotBlank(parsedUrl.getQuery())){
                    relativePath += '?' + parsedUrl.getQuery();
                }
                endpoint = 'callout:RickMortyAPI' + relativePath;
            }


            RickAndMortyWrapper wrapper = RickAndMortyWrapper.parse(getCharacters(endpoint));
            for(RickAndMortyWrapper.results results : wrapper.results){
                ExternalCharacter__c record = new ExternalCharacter__c();
                record.Name = results.name != null ? results.name : null;
                record.Status__c = results.status != null ? results.status : null;
                record.Species__c = results.species != null ? results.species : null;
                record.Gender__c = results.gender != null? results.gender : null;
                record.Origin__c = results.origin != null? results.origin.name : null;
                record.ExternalId__c = results.id != null ? String.valueOf(results.id) : null;

                recordsToInsert.add(record);



            }
            if(wrapper.info.next != null){
                hasMoreRecords = true;
                this.nextURL = wrapper.info.next;
            }else{
                hasMoreRecords = false;
                this.nextURL = null;
                break;
            }

        }
        upsert recordsToInsert  ExternalId__c;
        if(hasMoreRecords == true){
            System.enqueueJob(new RickAndMortyQueue(this.nextURL));
        }
    }


    public  String getCharacters(String endPoint){
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        //req.setEndpoint('callout:RickMortyAPI//api/character');
        req.setMethod('GET');
        req.setHeader('Accept', 'application/json');

        HttpResponse res = http.send(req);
        Integer statusCode = res.getStatusCode();
        if (statusCode >= 200 && statusCode < 300) {
            return res.getBody();
        } else {
            throw new CalloutException(
                'Falha na API - Status: ' + res.getStatusCode() + ' (' + res.getStatus() + ') | Body: ' + res.getBody()
            );
        }

    }
}
