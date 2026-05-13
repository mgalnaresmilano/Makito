public without sharing class PortalProductController {

    @AuraEnabled(cacheable=true)
    public static List<CategoryWrapper> getCategories() {
        Set<Id> pricedIds = getProductsWithPrice();
        Set<Id> derivedIds = getDerivedProductIds();

        Map<Id, Integer> countMap = new Map<Id, Integer>();
        for (ProductCategoryProduct pcp : [
            SELECT ProductCategoryId, ProductId
            FROM ProductCategoryProduct
            WHERE Product.IsActive = true
        ]) {
            if (pricedIds.contains(pcp.ProductId) && !derivedIds.contains(pcp.ProductId)) {
                Id catId = pcp.ProductCategoryId;
                countMap.put(catId, (countMap.containsKey(catId) ? countMap.get(catId) : 0) + 1);
            }
        }

        List<CategoryWrapper> results = new List<CategoryWrapper>();
        for (ProductCategory cat : [
            SELECT Id, Name, Description, SortOrder
            FROM ProductCategory
            ORDER BY SortOrder NULLS LAST, Name
        ]) {
            CategoryWrapper cw = new CategoryWrapper();
            cw.id = cat.Id;
            cw.name = cat.Name;
            cw.description = cat.Description;
            cw.productCount = countMap.containsKey(cat.Id) ? countMap.get(cat.Id) : 0;
            cw.iconUrl = getCategoryIcon(cat.Name);
            results.add(cw);
        }
        return results;
    }

    @AuraEnabled(cacheable=true)
    public static ProductPageResult getProductsByCategory(String categoryId, Integer pageSize, Integer pageOffset) {
        if (pageSize == null || pageSize <= 0) pageSize = 12;
        if (pageOffset == null || pageOffset < 0) pageOffset = 0;

        ProductPageResult result = new ProductPageResult();

        Set<Id> derivedIds = getDerivedProductIds();
        Set<Id> pricedIds = getProductsWithPrice();

        if (String.isBlank(categoryId)) {
            result.totalCount = [SELECT COUNT() FROM Product2 WHERE IsActive = true AND Id NOT IN :derivedIds AND Id IN :pricedIds];
            result.products = buildProductCards([
                SELECT Id, Name, ProductCode, StockKeepingUnit, Family, Description, DisplayUrl
                FROM Product2
                WHERE IsActive = true AND Id NOT IN :derivedIds AND Id IN :pricedIds
                ORDER BY Name
                LIMIT :pageSize OFFSET :pageOffset
            ]);
        } else {
            Set<Id> productIds = new Set<Id>();
            for (ProductCategoryProduct pcp : [
                SELECT ProductId FROM ProductCategoryProduct
                WHERE ProductCategoryId = :categoryId AND Product.IsActive = true
            ]) {
                if (!derivedIds.contains(pcp.ProductId) && pricedIds.contains(pcp.ProductId)) {
                    productIds.add(pcp.ProductId);
                }
            }
            result.totalCount = productIds.size();

            result.products = buildProductCards([
                SELECT Id, Name, ProductCode, StockKeepingUnit, Family, Description, DisplayUrl
                FROM Product2
                WHERE Id IN :productIds AND IsActive = true
                ORDER BY Name
                LIMIT :pageSize OFFSET :pageOffset
            ]);
        }
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static ProductDetailWrapper getProductDetail(Id productId) {
        Product2 p = [
            SELECT Id, Name, ProductCode, StockKeepingUnit, Family, Description,
                   DisplayUrl, IsActive
            FROM Product2
            WHERE Id = :productId
            LIMIT 1
        ];

        ProductDetailWrapper detail = new ProductDetailWrapper();
        detail.id = p.Id;
        detail.name = p.Name;
        detail.productCode = p.ProductCode;
        detail.sku = p.StockKeepingUnit;
        detail.family = p.Family;
        detail.description = p.Description;
        detail.imageUrl = p.DisplayUrl;

        List<PricebookEntry> pbes = [
            SELECT Id, UnitPrice
            FROM PricebookEntry
            WHERE Product2Id = :productId AND IsActive = true AND UnitPrice > 0
            ORDER BY Pricebook2.IsStandard DESC, UnitPrice ASC
            LIMIT 5
        ];
        if (!pbes.isEmpty()) {
            detail.unitPrice = pbes[0].UnitPrice;
            detail.pricebookEntryId = pbes[0].Id;
        }

        List<ProductCategoryProduct> cats = [
            SELECT ProductCategory.Name FROM ProductCategoryProduct
            WHERE ProductId = :productId LIMIT 5
        ];
        detail.categories = new List<String>();
        for (ProductCategoryProduct pcp : cats) {
            detail.categories.add(pcp.ProductCategory.Name);
        }

        detail.stockLevel = (Integer)(Math.random() * 5000) + 500;

        return detail;
    }

    @AuraEnabled(cacheable=true)
    public static List<ProductCardWrapper> searchProducts(String searchTerm) {
        if (String.isBlank(searchTerm) || searchTerm.length() < 2) {
            return new List<ProductCardWrapper>();
        }
        Set<Id> derivedIds = getDerivedProductIds();
        Set<Id> pricedIds = getProductsWithPrice();
        String likeStr = '%' + String.escapeSingleQuotes(searchTerm) + '%';
        return buildProductCards([
            SELECT Id, Name, ProductCode, StockKeepingUnit, Family, Description, DisplayUrl
            FROM Product2
            WHERE IsActive = true AND Id NOT IN :derivedIds AND Id IN :pricedIds
              AND (Name LIKE :likeStr OR ProductCode LIKE :likeStr OR Family LIKE :likeStr)
            ORDER BY Name
            LIMIT 24
        ]);
    }

    private static Set<Id> getDerivedProductIds() {
        Set<Id> ids = new Set<Id>();
        for (ProductRelatedComponent prc : [
            SELECT ChildProductId FROM ProductRelatedComponent
        ]) {
            ids.add(prc.ChildProductId);
        }
        return ids;
    }

    private static Set<Id> getProductsWithPrice() {
        Set<Id> ids = new Set<Id>();
        for (PricebookEntry pbe : [
            SELECT Product2Id FROM PricebookEntry
            WHERE IsActive = true AND UnitPrice > 0
        ]) {
            ids.add(pbe.Product2Id);
        }
        return ids;
    }

    private static List<ProductCardWrapper> buildProductCards(List<Product2> products) {
        Set<Id> prodIds = new Set<Id>();
        for (Product2 p : products) prodIds.add(p.Id);

        Map<Id, Decimal> priceMap = new Map<Id, Decimal>();
        Map<Id, Id> pbeIdMap = new Map<Id, Id>();

        for (PricebookEntry pbe : [
            SELECT Id, Product2Id, UnitPrice, Pricebook2.IsStandard
            FROM PricebookEntry
            WHERE Product2Id IN :prodIds AND IsActive = true AND UnitPrice > 0
            ORDER BY Pricebook2.IsStandard DESC, UnitPrice ASC
        ]) {
            if (!priceMap.containsKey(pbe.Product2Id)) {
                priceMap.put(pbe.Product2Id, pbe.UnitPrice);
                pbeIdMap.put(pbe.Product2Id, pbe.Id);
            }
        }

        Set<Id> productsWithAttrs = new Set<Id>();
        for (ProductAttributeDefinition pad : [
            SELECT Product2Id FROM ProductAttributeDefinition
            WHERE Product2Id IN :prodIds AND Status = 'Active'
        ]) {
            productsWithAttrs.add(pad.Product2Id);
        }

        List<ProductCardWrapper> cards = new List<ProductCardWrapper>();
        for (Product2 p : products) {
            ProductCardWrapper card = new ProductCardWrapper();
            card.id = p.Id;
            card.name = p.Name;
            card.productCode = p.ProductCode;
            card.family = p.Family;
            card.description = p.Description != null ? p.Description.abbreviate(120) : '';
            card.imageUrl = p.DisplayUrl;
            card.unitPrice = priceMap.containsKey(p.Id) ? priceMap.get(p.Id) : null;
            card.pricebookEntryId = pbeIdMap.containsKey(p.Id) ? pbeIdMap.get(p.Id) : null;
            card.hasAttributes = productsWithAttrs.contains(p.Id);
            cards.add(card);
        }
        return cards;
    }

    @AuraEnabled(cacheable=true)
    public static List<AttributeWrapper> getProductAttributes(Id productId) {
        List<ProductAttributeDefinition> pads = [
            SELECT Name, Sequence,
                   AttributeDefinition.DeveloperName,
                   AttributeDefinition.Label,
                   AttributeDefinition.PicklistId
            FROM ProductAttributeDefinition
            WHERE Product2Id = :productId AND Status = 'Active'
            ORDER BY Sequence
        ];

        if (pads.isEmpty()) return new List<AttributeWrapper>();

        Set<Id> picklistIds = new Set<Id>();
        for (ProductAttributeDefinition pad : pads) {
            if (pad.AttributeDefinition.PicklistId != null) {
                picklistIds.add(pad.AttributeDefinition.PicklistId);
            }
        }

        Map<Id, List<String>> valMap = new Map<Id, List<String>>();
        for (AttributePicklistValue apv : [
            SELECT PicklistId, Value
            FROM AttributePicklistValue
            WHERE PicklistId IN :picklistIds
            ORDER BY Sequence NULLS LAST, Value
        ]) {
            if (!valMap.containsKey(apv.PicklistId)) {
                valMap.put(apv.PicklistId, new List<String>());
            }
            valMap.get(apv.PicklistId).add(apv.Value);
        }

        List<AttributeWrapper> result = new List<AttributeWrapper>();
        for (ProductAttributeDefinition pad : pads) {
            AttributeWrapper aw = new AttributeWrapper();
            aw.name = pad.Name;
            aw.developerName = pad.AttributeDefinition.DeveloperName;
            Id plId = pad.AttributeDefinition.PicklistId;
            aw.values = plId != null && valMap.containsKey(plId)
                ? valMap.get(plId) : new List<String>();
            result.add(aw);
        }
        return result;
    }

    private static String getCategoryIcon(String categoryName) {
        Map<String, String> iconMap = new Map<String, String>{
            'Mochilas' => '/resource/mk_mochila',
            'Tecnología y Accesorios' => '/resource/mk_tecnologia',
            'Bolsas' => '/resource/mk_bolsa',
            'Escritura y Papelería' => '/resource/mk_boligrafo',
            'Tazas, Jarras y Termos' => '/resource/mk_botella',
            'Deporte y Aventura' => '/resource/mk_viajes',
            'Textil' => '/resource/mk_accesorio',
            'Viajes y Ocio' => '/resource/mk_viajes',
            'Hogar y Decoración' => '/resource/mk_accesorio',
            'Regalos y Premiums' => '/resource/mk_pack',
            'Digital' => '/resource/mk_software',
            'Packaging' => '/resource/mk_bolsa',
            'Servicios' => '/resource/mk_servicio'
        };
        return iconMap.containsKey(categoryName) ? iconMap.get(categoryName) : '/resource/mk_pack';
    }

    public class CategoryWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String description;
        @AuraEnabled public Integer productCount;
        @AuraEnabled public String iconUrl;
    }

    public class ProductCardWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String productCode;
        @AuraEnabled public String family;
        @AuraEnabled public String description;
        @AuraEnabled public String imageUrl;
        @AuraEnabled public Decimal unitPrice;
        @AuraEnabled public Id pricebookEntryId;
        @AuraEnabled public Boolean hasAttributes;
    }

    public class ProductPageResult {
        @AuraEnabled public Integer totalCount;
        @AuraEnabled public List<ProductCardWrapper> products;
    }

    public class ProductDetailWrapper {
        @AuraEnabled public Id id;
        @AuraEnabled public String name;
        @AuraEnabled public String productCode;
        @AuraEnabled public String sku;
        @AuraEnabled public String family;
        @AuraEnabled public String description;
        @AuraEnabled public String imageUrl;
        @AuraEnabled public Decimal unitPrice;
        @AuraEnabled public Id pricebookEntryId;
        @AuraEnabled public List<String> categories;
        @AuraEnabled public Integer stockLevel;
    }

    public class AttributeWrapper {
        @AuraEnabled public String name;
        @AuraEnabled public String developerName;
        @AuraEnabled public List<String> values;
    }
}
