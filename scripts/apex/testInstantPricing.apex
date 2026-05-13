Quote q = [SELECT Id, Name FROM Quote WHERE Name LIKE '%IA Recommendation%' ORDER BY CreatedDate DESC LIMIT 1];
System.debug('Quote: ' + q.Name + ' (' + q.Id + ')');

List<QuoteLineItem> qlis = [SELECT Id FROM QuoteLineItem WHERE QuoteId = :q.Id];
System.debug('QLIs: ' + qlis.size());

List<Map<String, Object>> records = new List<Map<String, Object>>();
records.add(new Map<String, Object>{
    'referenceId' => String.valueOf(q.Id),
    'record' => new Map<String, Object>{
        'attributes' => new Map<String, Object>{
            'type' => 'Quote',
            'method' => 'PUT'
        }
    }
});
for (QuoteLineItem qli : qlis) {
    records.add(new Map<String, Object>{
        'referenceId' => String.valueOf(qli.Id),
        'record' => new Map<String, Object>{
            'attributes' => new Map<String, Object>{
                'type' => 'QuoteLineItem',
                'method' => 'PUT'
            }
        }
    });
}

Map<String, Object> body = new Map<String, Object>{
    'correlationId' => '',
    'contextId' => '',
    'records' => records
};

String endpoint = URL.getOrgDomainUrl().toExternalForm()
    + '/services/data/v66.0/industries/cpq/quotes/actions/get-instant-price';

HttpRequest req = new HttpRequest();
req.setEndpoint(endpoint);
req.setMethod('POST');
req.setHeader('Content-Type', 'application/json');
req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
req.setBody(JSON.serialize(body));
req.setTimeout(30000);

System.debug('Request body: ' + JSON.serialize(body));

Http http = new Http();
HttpResponse res = http.send(req);
System.debug('Response status: ' + res.getStatusCode());
System.debug('Response body: ' + res.getBody().left(3000));
