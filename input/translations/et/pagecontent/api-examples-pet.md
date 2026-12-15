Sellel lehel on PETi (QuestionnaireResponse) interaktsioonide päringu- ja vastusenäited. Leht on osa [PET FHIR API](api.html) kirjeldusest; [otspunktide ja näidete vastavus](api-examples.html#endpoint-to-example-map) loetleb kõik näited.

<a id="example-read"></a>
#### Lugemise ja versiooni lugemise päringud

```http
GET /ahd/fhir/QuestionnaireResponse/ahd-123 HTTP/1.1
Accept: application/fhir+json
```

<a id="example-vread"></a>
```http
GET /ahd/fhir/QuestionnaireResponse/ahd-123/_history/2 HTTP/1.1
Accept: application/fhir+json
```

Lugemisel päisega `Prefer: return=OperationOutcome` antakse ressursi asemel [vastuse hoiatused](api-rules.html#response-warnings):

```http
GET /ahd/fhir/QuestionnaireResponse/ahd-123 HTTP/1.1
Accept: application/fhir+json
Accept-Language: en
Prefer: return=OperationOutcome
```

<a id="example-read-warnings"></a>
```json
{
  "resourceType": "OperationOutcome",
  "id": "ahd-123",
  "text": {
    "status": "generated",
    "div": "<div xmlns=\"http://www.w3.org/1999/xhtml\">AHD-038: Translation for code https://fhir.ee/CodeSystem/eelistatud-suremispaik|kodu is missing; the Estonian text is returned in QuestionnaireResponse/ahd-123</div>"
  },
  "issue": [{
    "severity": "warning",
    "code": "informational",
    "details": {
      "coding": [{ "system": "https://ahd.tehik.ee/issue", "code": "AHD-038" }],
      "text": "Translation for code https://fhir.ee/CodeSystem/eelistatud-suremispaik|kodu is missing; the Estonian text is returned in QuestionnaireResponse/ahd-123"
    }
  }]
}
```

<a id="example-qr-write"></a>
#### Eeltäidetud PETi loomine või muutmine

Loomiseks kasutage päringut `POST /QuestionnaireResponse` ilma väljata `id`. Muutmiseks kasutage päringut `PUT /QuestionnaireResponse/ahd-123` kattuva `id`-ga.

```json
{
  "resourceType": "QuestionnaireResponse",
  "id": "ahd-123",
  "meta": {
    "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"]
  },
  "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.1.0",
  "status": "in-progress",
  "subject": { "reference": "Patient/123" },
  "author": { "reference": "Patient/123" },
  "language": "et"
}
```

<a id="example-qr-resource"></a>
Lugemisele ja versiooni lugemisele vastatakse koodiga HTTP 200 ja salvestatud ressursiga. Loomise (HTTP 201) ja muutmise (HTTP 200) vastuses on ressurss ainult päisega `Prefer: return=representation`; ilma selleta on keha tühi, vt [Loomise ja muutmise vastused](api.html#create-and-update-responses):

```json
{
  "resourceType": "QuestionnaireResponse",
  "id": "ahd-123",
  "meta": {
    "versionId": "2",
    "lastUpdated": "2026-08-31T10:01:00+03:00",
    "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"]
  },
  "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.1.0",
  "status": "in-progress",
  "subject": { "reference": "Patient/123" },
  "author": { "reference": "Patient/123" },
  "language": "et"
}
```

<a id="example-delete"></a>
#### Kustutamise päringud

```http
DELETE /ahd/fhir/QuestionnaireResponse/ahd-123 HTTP/1.1
```

Sama päringu kuju kehtib ressurssidele `Task/{id}` ja `RelatedPerson/{id}`.

<a id="example-no-content"></a>
```http
HTTP/1.1 204 No Content
```

<a id="example-qr-search"></a>
#### PETide otsing

```http
GET /ahd/fhir/QuestionnaireResponse?patient=Patient/123&status=completed&_count=10&_sort=-_lastUpdated&_revinclude=Provenance:target HTTP/1.1
Accept: application/fhir+json
```

<a id="example-qr-search-result"></a>
```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "fullUrl": "https://example.test/ahd/fhir/QuestionnaireResponse/ahd-123",
    "resource": {
      "resourceType": "QuestionnaireResponse",
      "id": "ahd-123",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"] },
      "extension": [{
        "url": "https://fhir.ee/ahd/StructureDefinition/ahd-signed-digitally",
        "valueBoolean": true
      }],
      "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.1.0",
      "status": "completed",
      "subject": { "reference": "Patient/123" },
      "author": { "reference": "Patient/123" },
      "language": "et"
    },
    "search": { "mode": "match" }
  }, {
    "fullUrl": "https://example.test/ahd/fhir/Provenance/ahd-456",
    "resource": {
      "resourceType": "Provenance",
      "id": "ahd-456",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-signature-provenance"] },
      "target": [{ "reference": "QuestionnaireResponse/ahd-123/_history/2" }],
      "occurredDateTime": "2026-08-31T10:05:00Z",
      "patient": { "reference": "Patient/123" },
      "agent": [{
        "role": [{ "coding": [{
          "system": "http://terminology.hl7.org/CodeSystem/extra-security-role-type",
          "code": "datasubject"
        }] }],
        "who": { "reference": "Patient/123" }
      }],
      "entity": [{ "role": "source", "what": { "reference": "Binary/ahd-789" } }]
    },
    "search": { "mode": "include" }
  }]
}
```

Kui otsingus päisega `Accept-Language: en` tagastati kuvatekstid osaliselt eesti keeles, on [vastuse hoiatused](api-rules.html#response-warnings) OperationOutcome'is `issues`:

<a id="example-search-warnings"></a>
```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "fullUrl": "https://example.test/ahd/fhir/QuestionnaireResponse/ahd-123",
    "resource": {
      "resourceType": "QuestionnaireResponse",
      "id": "ahd-123",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"] },
      "extension": [{
        "url": "https://fhir.ee/ahd/StructureDefinition/ahd-signed-digitally",
        "valueBoolean": true
      }],
      "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.1.0",
      "status": "completed",
      "subject": { "reference": "Patient/123" },
      "author": { "reference": "Patient/123" },
      "language": "en"
    },
    "search": { "mode": "match" }
  }],
  "issues": {
    "resourceType": "OperationOutcome",
    "text": {
      "status": "generated",
      "div": "<div xmlns=\"http://www.w3.org/1999/xhtml\">AHD-038: Translation for code https://fhir.ee/CodeSystem/eelistatud-suremispaik|kodu is missing; the Estonian text is returned in QuestionnaireResponse/ahd-123</div>"
    },
    "issue": [{
      "severity": "warning",
      "code": "informational",
      "details": {
        "coding": [{ "system": "https://ahd.tehik.ee/issue", "code": "AHD-038" }],
        "text": "Translation for code https://fhir.ee/CodeSystem/eelistatud-suremispaik|kodu is missing; the Estonian text is returned in QuestionnaireResponse/ahd-123"
      }
    }]
  }
}
```

<a id="example-pdf"></a>
#### PETi esitamine PDF-ina

```http
GET /ahd/fhir/QuestionnaireResponse/$pdf?_id=ahd-123 HTTP/1.1
Accept: application/fhir+json
Accept-Language: en
```

<a id="example-pdf-post"></a>
`POST`-kuju võtab samad parameetrid `Parameters`-kehas; parameetrid `forSigning`, `trusteeIdentifier` ja `questionnaireResponse` on kirjeldatud jaotises [PETi väljatrükid allkirjastamiseks](api-resources.html#pet-printouts-for-signing):

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "_id", "valueString": "ahd-123" }
  ]
}
```

<a id="example-pdf-result"></a>
Vastuses HTTP 200 on `Binary`, mille väljal `data` on PDF (siin lühendatud):

```json
{
  "resourceType": "Binary",
  "contentType": "application/pdf",
  "data": "JVBERi0xLjcK"
}
```

<a id="example-paper-complete"></a>
#### Paberil allkirjastatud PETi kinnitamine

`POST /ahd/fhir/QuestionnaireResponse/$complete`. Arst kinnitab tervishoiutöötaja kirjutatud PETi; patsient allkirjastab paberil.

```json
{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "bundle",
    "resource": {
      "resourceType": "Bundle",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-signed-bundle"] },
      "type": "collection",
      "timestamp": "2026-08-31T10:05:00Z",
      "entry": [
        {
          "fullUrl": "urn:uuid:11111111-1111-4111-8111-111111111111",
          "resource": {
            "resourceType": "QuestionnaireResponse",
            "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"] },
            "extension": [{
              "url": "https://fhir.ee/ahd/StructureDefinition/ahd-signed-digitally",
              "valueBoolean": false
            }],
            "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.1.0",
            "status": "completed",
            "subject": { "reference": "Patient/123" },
            "author": { "reference": "PractitionerRole/spd-77" },
            "language": "et"
          }
        },
        {
          "fullUrl": "urn:uuid:33333333-3333-4333-8333-333333333333",
          "resource": {
            "resourceType": "Provenance",
            "id": "pet-signature",
            "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-signature-provenance"] },
            "target": [{ "reference": "urn:uuid:11111111-1111-4111-8111-111111111111" }],
            "occurredDateTime": "2026-08-31T10:05:00Z",
            "patient": { "reference": "Patient/123" },
            "agent": [{
              "role": [{ "coding": [{
                "system": "http://terminology.hl7.org/CodeSystem/extra-security-role-type",
                "code": "datasubject"
              }] }],
              "who": { "reference": "Patient/123" }
            }]
          }
        }
      ]
    }
  }]
}
```

<a id="example-digital-complete"></a>
#### Digitaalselt allkirjastatud PETi kinnitamine

`POST /ahd/fhir/QuestionnaireResponse/ahd-123/$complete`. Näidiskonteiner on ainult struktuurinäide: ASiC-E, mille ainus andmefail on digitaalselt allkirjastatud QuestionnaireResponse, ilma kontrollitava allkirjata. Kui see saata muutmata kujul, vastatakse veaga `AHD-055`. Päris päringus on vaja ID-kaardiga (või testkeskkonnas test-ID-ga) allkirjastatud konteinerit.

```json
{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "signedBinary",
    "resource": {
      "resourceType": "Binary",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-signed-binary"] },
      "contentType": "application/vnd.etsi.asic-e+zip",
      "data": "UEsDBBQAAAAAALR8IV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIALR8IV1RiXM/5gAAAJkBAAAaAAAAcXVlc3Rpb25uYWlyZXJlc3BvbnNlLmpzb26VkDFPwzAUhP/LzU7SwuYN1IGRAlvVwSSXxMh9Tu1nRFXy35E3kJAQ693pO91dkZhjST1fLgthsS/M6qOI84lPzEuUTBj4ARZuHprtzS0MTlQHe8WS4ugDYQ+YVZdsu26cfWrJzs1D96yp9FoSdxy9+AquetNHUYriuBrwQynZR4E9XFFSgP0XK/tJODSDn7y6EC4weHeh8D7GQCewmgrXo8H5+7RfSs6J3Y/5zd3D7nPbbtoNDLI6LRkWfTwtgcqhiuX1jb3WJxJHJkpfyY9OPUW7+tVq4IrOMf0RCk6m4qbqULF+AVBLAQIUABQAAAAAALR8IV2KIflFHwAAAB8AAAAIAAAAAAAAAAAAAACAAQAAAABtaW1ldHlwZVBLAQIUABQAAAAIALR8IV1RiXM/5gAAAJkBAAAaAAAAAAAAAAAAAACAAUUAAABxdWVzdGlvbm5haXJlcmVzcG9uc2UuanNvblBLBQYAAAAAAgACAH4AAABjAQAAAAA="
    }
  }]
}
```

<a id="example-qr-paper-complete-result"></a>
Paberkinnituse vastuses on viited kinnitatud PETile ja selle allkirja Provenance'ile. Tüübi tasandi kinnitamine loob uue PETi oma id-ga, versiooniga 1; saadetud PETis olevat id-d ei kasutata:

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "questionnaireResponse", "valueReference": { "reference": "QuestionnaireResponse/ahd-124/_history/1" } },
    { "name": "provenance", "valueReference": { "reference": "Provenance/ahd-455/_history/1" } }
  ]
}
```

<a id="example-qr-digital-complete-result"></a>
Digitaalse kinnituse vastuses on ka viide salvestatud ASiC-E Binary'le. Instantsi tasandi kinnitamine loob PETi järgmise versiooni:

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "questionnaireResponse", "valueReference": { "reference": "QuestionnaireResponse/ahd-123/_history/2" } },
    { "name": "provenance", "valueReference": { "reference": "Provenance/ahd-456/_history/1" } },
    { "name": "signedBinary", "valueReference": { "reference": "Binary/ahd-789/_history/1" } }
  ]
}
```

<a id="example-cancel"></a>
#### PETi või nõustamise otsuse tühistamine

`POST /ahd/fhir/QuestionnaireResponse/ahd-123/$cancel` või `POST /ahd/fhir/Observation/ahd-500/$cancel`.

Kummalgi `$cancel` operatsioonil ei ole sisendparameetreid; igale parameetrile vastatakse veaga `AHD-007`. Päringu võib saata ilma kehata või tühja `Parameters`-ressursiga:

```json
{
  "resourceType": "Parameters"
}
```

<a id="example-empty-success"></a>
Pärast PETi või nõustamise otsuse `entered-in-error` versiooni loomist vastatakse koodiga HTTP 200 ja tühja kehaga.

```http
HTTP/1.1 200 OK
```
