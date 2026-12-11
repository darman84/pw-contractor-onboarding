public with sharing class DocuSignIntegrationService {
  @InvocableMethod(
    label='Send DocuSign Envelope'
    description='Generates and sends a DocuSign envelope to the contractor based on Contractor__c IDs'
  )
  public static void sendEnvelopeFromFlow(List<Id> contractorIds) {
    if (contractorIds != null && !contractorIds.isEmpty()) {
      generateAndSendEnvelopes(contractorIds);
    }
  }

  @future(callout=true)
  public static void generateAndSendEnvelopes(List<Id> contractorIds) {
    try {
      // Retrieve Custom Metadata for DocuSign JWT Configuration using SOQL to avoid 255 char limit on Long Text Area
      DocuSign_Configuration__mdt config;
      List<DocuSign_Configuration__mdt> configs = [
        SELECT
          DeveloperName,
          Integration_Key__c,
          User_ID__c,
          Auth_Server__c,
          Account_ID__c,
          RSA_Private_Key__c
        FROM DocuSign_Configuration__mdt
        WHERE DeveloperName = 'My_Config'
        LIMIT 1
      ];
      if (!configs.isEmpty()) {
        config = configs[0];
      }

      if (config == null) {
        throw new CalloutException(
          'DocuSign Configuration My_Config not found.'
        );
      }

      // Generate JWT Token using Salesforce Auth.JWT
      String accessToken = getAccessToken(config);

      // Get Contractors, preferring applicant contact fields and falling back to creator fields
      List<Contractor__c> contractors = [
        SELECT
          Id,
          Name,
          Business_Name__c,
          Contact_Name__c,
          Contact_Email__c,
          CreatedBy.Email,
          CreatedBy.Name,
          CreatedBy.CompanyName
        FROM Contractor__c
        WHERE Id IN :contractorIds
      ];

      // Send an Envelope for each contractor
      for (Contractor__c con : contractors) {
        String recipientEmail = String.isNotBlank(con.Contact_Email__c)
          ? con.Contact_Email__c
          : con.CreatedBy.Email;
        if (String.isNotBlank(recipientEmail)) {
          sendEnvelope(config, accessToken, con);
        } else {
          ErrorLoggingUtility.logError(
            'DocuSignIntegrationService',
            'generateAndSendEnvelopes',
            new CalloutException(
              'Contractor ' + con.Id + ' has no contact or creator email.'
            )
          );
        }
      }
    } catch (Exception e) {
      ErrorLoggingUtility.logError(
        'DocuSignIntegrationService',
        'generateAndSendEnvelopes',
        e
      );
    }
  }

  private static String getAccessToken(DocuSign_Configuration__mdt config) {
    if (String.isBlank(config.RSA_Private_Key__c) && !Test.isRunningTest()) {
      throw new CalloutException(
        'RSA Private Key is missing from Custom Metadata.'
      );
    }

    // 1. Construct JWT Header
    String header = '{"alg":"RS256","typ":"JWT"}';
    String headerEncoded = base64UrlSafe(Blob.valueOf(header));

    // 2. Construct JWT Claims
    Long currentTime = DateTime.now().getTime() / 1000;
    Long expTime = currentTime + 3600; // 1 hour expiration

    String claims =
      '{' +
      '"iss":"' +
      config.Integration_Key__c +
      '",' +
      '"sub":"' +
      config.User_ID__c +
      '",' +
      '"aud":"' +
      config.Auth_Server__c +
      '",' +
      '"iat":' +
      currentTime +
      ',' +
      '"exp":' +
      expTime +
      ',' +
      '"scope":"signature impersonation"' +
      '}';
    String claimsEncoded = base64UrlSafe(Blob.valueOf(claims));

    // 3. Create Signature
    String jwtRequest = headerEncoded + '.' + claimsEncoded;

    String token;
    if (Test.isRunningTest() && String.isBlank(config.RSA_Private_Key__c)) {
      token = 'mock_jwt_token';
    } else {
      // Clean the private key of any headers, footers, or line breaks
      String privateKey = config.RSA_Private_Key__c
        .replaceAll('-----BEGIN RSA PRIVATE KEY-----', '')
        .replaceAll('-----END RSA PRIVATE KEY-----', '')
        .replaceAll('-----BEGIN PRIVATE KEY-----', '')
        .replaceAll('-----END PRIVATE KEY-----', '')
        .replaceAll('\n', '')
        .replaceAll('\r', '')
        .replaceAll(' ', '');

      Blob privateKeyBlob = EncodingUtil.base64Decode(privateKey);
      Blob signatureBlob = Crypto.sign(
        'RSA-SHA256',
        Blob.valueOf(jwtRequest),
        privateKeyBlob
      );
      String signatureEncoded = base64UrlSafe(signatureBlob);

      token = jwtRequest + '.' + signatureEncoded;
    }

    // 4. Request Access Token
    String tokenEndpoint = 'https://' + config.Auth_Server__c + '/oauth/token';

    HttpRequest req = new HttpRequest();
    req.setEndpoint(tokenEndpoint);
    req.setMethod('POST');
    req.setHeader('Content-Type', 'application/x-www-form-urlencoded');
    req.setBody(
      'grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer&assertion=' +
      token
    );

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() == 200) {
      Map<String, Object> responseMap = (Map<String, Object>) JSON.deserializeUntyped(
        res.getBody()
      );
      return (String) responseMap.get('access_token');
    } else {
      throw new CalloutException(
        'Failed to authenticate with DocuSign: ' + res.getBody()
      );
    }
  }

  private static String base64UrlSafe(Blob b) {
    return EncodingUtil.base64Encode(b)
      .replace('+', '-')
      .replace('/', '_')
      .replace('=', '');
  }

  private static void sendEnvelope(
    DocuSign_Configuration__mdt config,
    String accessToken,
    Contractor__c contractor
  ) {
    String company = String.isNotBlank(contractor.Business_Name__c)
      ? contractor.Business_Name__c
      : (String.isNotBlank(contractor.CreatedBy.CompanyName)
          ? contractor.CreatedBy.CompanyName
          : contractor.CreatedBy.Name);
    String recipientEmail = String.isNotBlank(contractor.Contact_Email__c)
      ? contractor.Contact_Email__c
      : contractor.CreatedBy.Email;
    String recipientName = String.isNotBlank(contractor.Contact_Name__c)
      ? contractor.Contact_Name__c
      : (String.isNotBlank(contractor.Business_Name__c)
          ? contractor.Business_Name__c
          : contractor.CreatedBy.Name);

    // Build a dynamic HTML standard agreement Document
    String documentContent =
      '<h1>Standard City Infrastructure Service Agreement</h1>' +
      '<p>This agreement is entered into between the City and <b>' +
      company.escapeHtml4() +
      '</b> (Contractor ID: ' +
      contractor.Name +
      ').</p>' +
      '<p>The Contractor agrees to comply with all safety, insurance, and performance requirements as outlined in the Public Works master specifications.</p>' +
      '<p>Please sign below to formally agree to these terms:</p><br/><br/>';

    String base64Doc = EncodingUtil.base64Encode(Blob.valueOf(documentContent));

    // Construct DocuSign Envelope JSON Payload safely via structured Maps
    Map<String, Object> signHereTab = new Map<String, Object>{
      'anchorString' => 'sign below',
      'anchorYOffset' => '20',
      'anchorUnits' => 'pixels',
      'anchorXOffset' => '0'
    };
    Map<String, Object> signer = new Map<String, Object>{
      'email' => recipientEmail,
      'name' => recipientName,
      'recipientId' => '1',
      'routingOrder' => '1',
      'tabs' => new Map<String, Object>{
        'signHereTabs' => new List<Object>{ signHereTab }
      }
    };
    Map<String, Object> document = new Map<String, Object>{
      'documentBase64' => base64Doc,
      'name' => 'Service Agreement',
      'fileExtension' => 'html',
      'documentId' => '1'
    };
    Map<String, Object> payload = new Map<String, Object>{
      'emailSubject' => 'Please sign your Contractor Service Agreement',
      'documents' => new List<Object>{ document },
      'recipients' => new Map<String, Object>{
        'signers' => new List<Object>{ signer }
      },
      'status' => 'sent'
    };
    String jsonPayload = JSON.serialize(payload);

    // Assuming Demo Environment for now as this is a Sandbox implementation
    String endpoint =
      'https://demo.docusign.net/restapi/v2.1/accounts/' +
      config.Account_ID__c +
      '/envelopes';

    HttpRequest req = new HttpRequest();
    req.setEndpoint(endpoint);
    req.setMethod('POST');
    req.setHeader('Authorization', 'Bearer ' + accessToken);
    req.setHeader('Content-Type', 'application/json');
    req.setBody(jsonPayload);

    Http http = new Http();
    HttpResponse res = http.send(req);

    if (res.getStatusCode() != 201) {
      throw new CalloutException(
        'Failed to create envelope for ' + contractor.Id + ': ' + res.getBody()
      );
    }
  }
}
