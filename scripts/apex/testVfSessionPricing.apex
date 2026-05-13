// Test the VF session approach
String vfSession = Page.SessionIdProvider.getContent().toString().trim();
String directSession = UserInfo.getSessionId();
System.debug('VF session length: ' + (vfSession != null ? vfSession.length() : 0));
System.debug('VF session blank? ' + String.isBlank(vfSession));
System.debug('Direct session length: ' + (directSession != null ? directSession.length() : 0));
System.debug('Sessions match? ' + (vfSession == directSession));

// Now test the full flow
Quote q = [SELECT Id FROM Quote WHERE Name LIKE '%IA Recommendation%' ORDER BY CreatedDate DESC LIMIT 1];
System.debug('Testing with quote: ' + q.Id);

NextBestActionController.refreshQuotePricing(q.Id);
System.debug('refreshQuotePricing completed without exception');
