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
      // Retrieve Custom Metadata for DocuSign JWT Configuration
      DocuSign_Configuration__mdt config = DocuSign_Configuration__mdt.getInstance(
        'My_Config'
      );
      if (config == null) {
        throw new CalloutException(
          'DocuSign Configuration My_Config not found.'
        );
      }

      // Generate JWT Token using Salesforce Auth.JWT
      String accessToken = getAccessToken(config);

      // Get Contractors, relying on the portal user who created it for their Email and Name
      List<Contractor__c> contractors = [
        SELECT Id, Name, CreatedBy.Email, CreatedBy.Name, CreatedBy.CompanyName
        FROM Contractor__c
        WHERE Id IN :contractorIds
      ];

      // Send an Envelope for each contractor
      for (Contractor__c con : contractors) {
        if (String.isNotBlank(con.CreatedBy.Email)) {
          sendEnvelope(config, accessToken, con);
        } else {
          ErrorLoggingUtility.logError(
            'DocuSignIntegrationService',
            'generateAndSendEnvelopes',
            new CalloutException(
              'Contractor ' + con.Id + ' has no creator email.'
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
    Auth.JWT jwt = new Auth.JWT();
    jwt.setSub(config.User_ID__c);
    jwt.setAud(config.Auth_Server__c);
    jwt.setIss(config.Integration_Key__c);

    Map<String, Object> claims = new Map<String, Object>();
    claims.put('scope', 'signature impersonation');
    jwt.setAdditionalClaims(claims);

    // Sign the JWT using the Certificate stored in Salesforce Certificate and Key Management
    Auth.JWS jws = new Auth.JWS(jwt, config.Certificate_Name__c);
    String token = jws.getCompactSerialization();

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

  private static void sendEnvelope(
    DocuSign_Configuration__mdt config,
    String accessToken,
    Contractor__c contractor
  ) {
    String company = String.isNotBlank(contractor.CreatedBy.CompanyName)
      ? contractor.CreatedBy.CompanyName
      : contractor.CreatedBy.Name;

    // Build a dynamic HTML standard agreement Document
    String documentContent =
      '<h1>Standard City Infrastructure Service Agreement</h1>' +
      '<p>This agreement is entered into between the City and <b>' +
      company +
      '</b> (Contractor ID: ' +
      contractor.Name +
      ').</p>' +
      '<p>The Contractor agrees to comply with all safety, insurance, and performance requirements as outlined in the Public Works master specifications.</p>' +
      '<p>Please sign below to formally agree to these terms:</p><br/><br/>';

    String base64Doc = EncodingUtil.base64Encode(Blob.valueOf(documentContent));

    // Construct DocuSign Envelope JSON Payload
    String jsonPayload =
      '{' +
      '  "emailSubject": "Please sign your Contractor Service Agreement",' +
      '  "documents": [' +
      '    {' +
      '      "documentBase64": "' +
      base64Doc +
      '",' +
      '      "name": "Service Agreement",' +
      '      "fileExtension": "html",' +
      '      "documentId": "1"' +
      '    }' +
      '  ],' +
      '  "recipients": {' +
      '    "signers": [' +
      '      {' +
      '        "email": "' +
      contractor.CreatedBy.Email +
      '",' +
      '        "name": "' +
      contractor.CreatedBy.Name +
      '",' +
      '        "recipientId": "1",' +
      '        "routingOrder": "1",' +
      '        "tabs": {' +
      '          "signHereTabs": [' +
      '            {' +
      '              "anchorString": "sign below:",' +
      '              "anchorYOffset": "20",' +
      '              "anchorUnits": "pixels",' +
      '              "anchorXOffset": "0"' +
      '            }' +
      '          ]' +
      '        }' +
      '      }' +
      '    ]' +
      '  },' +
      '  "status": "sent"' +
      '}';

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
