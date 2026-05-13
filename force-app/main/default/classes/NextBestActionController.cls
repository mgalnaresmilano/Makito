public with sharing class NextBestActionController {

    @AuraEnabled
    public static Id createOpportunityForNBA(Id accountId, String nbaKey) {
        Account acc = [SELECT Id, Name, OwnerId FROM Account WHERE Id = :accountId LIMIT 1];
        Id stdPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;

        Map<String, NBAConfig> configs = getNBAConfigs();
        NBAConfig cfg = configs.get(nbaKey);
        if (cfg == null) {
            throw new AuraHandledException('Recomendación no válida: ' + nbaKey);
        }

        Opportunity opp = new Opportunity(
            Name = acc.Name + ' - ' + cfg.oppName,
            AccountId = accountId,
            StageName = 'Proposal/Price Quote',
            CloseDate = Date.today().addDays(30),
            Amount = cfg.estimatedAmount,
            Pricebook2Id = stdPB,
            NextStep = cfg.nextStep,
            OwnerId = acc.OwnerId
        );
        insert opp;
        return opp.Id;
    }

    @AuraEnabled
    public static Id placeQuoteForNBA(Id opportunityId, Id accountId, String nbaKey) {
        Id stdPB = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1].Id;
        Contact primaryContact = [SELECT Id FROM Contact WHERE AccountId = :accountId ORDER BY CreatedDate LIMIT 1];

        Map<String, NBAConfig> configs = getNBAConfigs();
        NBAConfig cfg = configs.get(nbaKey);
        if (cfg == null) {
            throw new AuraHandledException('Recomendación no válida: ' + nbaKey);
        }

        Map<String, Product2> prodMap = new Map<String, Product2>();
        for (Product2 p : [SELECT Id, Name FROM Product2 WHERE Name IN :cfg.productNames AND IsActive = true]) {
            prodMap.put(p.Name, p);
        }

        Map<Id, PricebookEntry> pbeMap = new Map<Id, PricebookEntry>();
        for (PricebookEntry pbe : [SELECT Id, Product2Id, UnitPrice, ProductSellingModelId,
                ProductSellingModel.SellingModelType
                FROM PricebookEntry WHERE Pricebook2Id = :stdPB
                AND Product2Id IN :prodMap.values() AND IsActive = true
                ORDER BY Product2Id]) {
            if (pbeMap.containsKey(pbe.Product2Id)) continue;
            Boolean isOneTime = (pbe.ProductSellingModelId == null)
                || (pbe.ProductSellingModel.SellingModelType == 'OneTime');
            if (isOneTime) {
                pbeMap.put(pbe.Product2Id, pbe);
            }
        }

        PlaceQuote.RecordResource quoteRecord = new
            PlaceQuote.RecordResource(Quote.getSObjectType(), 'POST');
        quoteRecord.fieldValues = new Map<String, Object>{
            'Name' => cfg.quoteName,
            'OpportunityId' => opportunityId,
            'Pricebook2Id' => stdPB,
            'Status' => 'Draft',
            'ExpirationDate' => String.valueOf(Date.today().addDays(30)),
            'Description' => cfg.quoteDescription,
            'ContactId' => primaryContact.Id,
            'QuoteAccountId' => accountId
        };

        List<PlaceQuote.RecordWithReferenceRequest> allRecords =
            new List<PlaceQuote.RecordWithReferenceRequest>();
        allRecords.add(new PlaceQuote.RecordWithReferenceRequest('refQuote', quoteRecord));

        Map<String, Integer> stockMap = getProductStockMap();

        Integer lineIdx = 0;
        for (Integer i = 0; i < cfg.productNames.size(); i++) {
            String pName = cfg.productNames[i];
            Integer qty = (i < cfg.quantities.size()) ? cfg.quantities[i] : 100;
            Product2 prod = prodMap.get(pName);
            if (prod == null) continue;
            PricebookEntry pbe = pbeMap.get(prod.Id);
            if (pbe == null) continue;

            Decimal discount = cfg.discount != null ? cfg.discount : 0;
            Integer stock = stockMap.containsKey(pName) ? stockMap.get(pName) : 0;

            PlaceQuote.RecordResource qliRecord = new
                PlaceQuote.RecordResource(QuoteLineItem.getSObjectType(), 'POST');
            qliRecord.fieldValues = new Map<String, Object>{
                'QuoteId' => '@{refQuote.id}',
                'Product2Id' => prod.Id,
                'PricebookEntryId' => pbe.Id,
                'Quantity' => String.valueOf(qty) + '.0',
                'UnitPrice' => String.valueOf(pbe.UnitPrice)
            };

            lineIdx++;
            String qliRef = 'refQLI' + lineIdx;
            allRecords.add(new PlaceQuote.RecordWithReferenceRequest(qliRef, qliRecord));

            if (discount > 0) {
                PlaceQuote.RecordResource adjRecord = new
                    PlaceQuote.RecordResource(QuoteLinePriceAdjustment.getSObjectType(), 'POST');
                adjRecord.fieldValues = new Map<String, Object>{
                    'QuoteLineItemId' => '@{' + qliRef + '.id}',
                    'AdjustmentType' => 'AdjustmentPercentage',
                    'AdjustmentValue' => String.valueOf(-discount),
                    'AdjustmentSource' => 'Discretionary',
                    'AdjustmentAmountScope' => 'Unit',
                    'Description' => 'Dto. Makito IA ' + (Integer)discount + '%',
                    'Priority' => '1'
                };
                allRecords.add(new PlaceQuote.RecordWithReferenceRequest(
                    'refAdj' + lineIdx, adjRecord));
            }
        }

        PlaceQuote.GraphRequest graph = new PlaceQuote.GraphRequest('nba', allRecords);

        PlaceQuote.PricingPreferenceEnum pricingPref =
            PlaceQuote.PricingPreferenceEnum.System;
        PlaceQuote.ConfigurationInputEnum configPref =
            PlaceQuote.ConfigurationInputEnum.Skip;
        PlaceQuote.ConfigurationOptionsInput configOpts =
            new PlaceQuote.ConfigurationOptionsInput();

        PlaceQuote.PlaceQuoteResponse resp =
            PlaceQuote.PlaceQuoteRLMApexProcessor.execute(
                pricingPref, graph, configPref, configOpts);

        if (!resp.success) {
            String errMsg = 'Place Quote failed';
            if (resp.responseError != null && !resp.responseError.isEmpty()) {
                errMsg += ': ' + JSON.serialize(resp.responseError);
            }
            throw new AuraHandledException(errMsg);
        }

        return Id.valueOf(resp.quoteId);
    }

    private static Map<String, NBAConfig> getNBAConfigs() {
        Map<String, NBAConfig> configs = new Map<String, NBAConfig>();

        NBAConfig nba1 = new NBAConfig();
        nba1.oppName = 'Cross-sell Gadgets Tech MWC';
        nba1.quoteName = 'Cross-sell Tech MWC - IA Recommendation';
        nba1.quoteDescription = 'Presupuesto generado por Makito AI. Cross-sell de accesorios tech individuales para stand MWC Barcelona. Selección basada en el engagement 3.2x superior de gadgets tech en ferias del sector.';
        nba1.estimatedAmount = 11300;
        nba1.nextStep = 'Confirmar cantidades con el equipo de eventos de IGO Promo para MWC';
        nba1.productNames = new List<String>{
            'Cargador Inalámbrico Vardar', 'Auriculares Bluetooth Kasyus',
            'Cordón Portamóvil Fery', 'Lanyard Coller'
        };
        nba1.quantities = new List<Integer>{300, 200, 500, 400};
        nba1.discount = 5;
        configs.put('tech_premium', nba1);

        NBAConfig nba2 = new NBAConfig();
        nba2.oppName = 'Cross-sell Textil Verano';
        nba2.quoteName = 'Cross-sell Textil Verano - IA Recommendation';
        nba2.quoteDescription = 'Presupuesto generado por Makito AI. Cross-sell de prendas individuales para campaña verano. Basado en el pedido previo de 120 polos y la previsión de 80 nuevas incorporaciones en Q2.';
        nba2.estimatedAmount = 5200;
        nba2.nextStep = 'Solicitar manual de marca a IGO Promo para definir colores y bordados';
        nba2.productNames = new List<String>{
            'Polo Cerler', 'Camiseta Tecnic Markus',
            'Gorra Holger', 'Sudadera Capucha Marvin'
        };
        nba2.quantities = new List<Integer>{500, 600, 500, 200};
        configs.put('textil_corp', nba2);

        NBAConfig nba3 = new NBAConfig();
        nba3.oppName = 'Cross-sell Hidratación y Eco';
        nba3.quoteName = 'Cross-sell Eco Hidratación - IA Recommendation';
        nba3.quoteDescription = 'Presupuesto generado por Makito AI. Cross-sell de productos sostenibles individuales para fidelización Q2. Basado en NPS 72 del Q1 y la valoración 4.8/5 de productos eco por el cliente.';
        nba3.estimatedAmount = 8600;
        nba3.nextStep = 'Enviar muestras de Botella Xharly y Mochila Sammie para aprobación';
        nba3.productNames = new List<String>{
            'Botella Isotérmica Xharly', 'Vaso Isotérmico Transil',
            'Mochila Sammie', 'Bolígrafo Negin'
        };
        nba3.quantities = new List<Integer>{400, 300, 200, 500};
        configs.put('eco_q2', nba3);

        return configs;
    }

    private static Map<String, Integer> getProductStockMap() {
        return new Map<String, Integer>{
            'Cargador Inalámbrico Vardar' => 8200,
            'Auriculares Bluetooth Kasyus' => 3400,
            'Cordón Portamóvil Fery' => 12500,
            'Lanyard Coller' => 9800,
            'Polo Cerler' => 4600,
            'Camiseta Tecnic Markus' => 7300,
            'Gorra Holger' => 1200,
            'Sudadera Capucha Marvin' => 850,
            'Botella Isotérmica Xharly' => 5100,
            'Vaso Isotérmico Transil' => 6800,
            'Mochila Sammie' => 2900,
            'Bolígrafo Negin' => 14200
        };
    }

    private class NBAConfig {
        public String oppName;
        public String quoteName;
        public String quoteDescription;
        public Decimal estimatedAmount;
        public String nextStep;
        public List<String> productNames;
        public List<Integer> quantities;
        public Decimal discount;
    }
}
