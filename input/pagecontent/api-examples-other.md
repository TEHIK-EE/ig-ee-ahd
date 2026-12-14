This page holds the request and response examples of the counselling decision, the trusted-person invitation, the trusted person, the PET witness, the PET patient and the signature metadata. It is a part of the [PET FHIR API](api.html) description; the [endpoint-to-example map](api-examples.html#endpoint-to-example-map) lists all examples.

<a id="example-observation-write"></a>
#### Register a counselling decision

```json
{
  "resourceType": "Observation",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result"] },
  "status": "final",
  "code": { "text": "Luba kinnitada PET" },
  "subject": { "reference": "Patient/123" },
  "effectiveInstant": "2026-08-31T10:00:00+03:00",
  "performer": [{ "reference": "PractitionerRole/spd-77" }],
  "valueBoolean": true
}
```

<a id="example-observation-resource"></a>
With `Prefer: return=representation`, HTTP 201 returns the stored Observation with its assigned `id` and the versioned `PractitionerRole` reference; without it the body is empty and the id is in `Location`:

```json
{
  "resourceType": "Observation",
  "id": "ahd-500",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result"] },
  "status": "final",
  "code": { "text": "Luba kinnitada PET" },
  "subject": { "reference": "Patient/123" },
  "effectiveInstant": "2026-08-31T10:00:00+03:00",
  "performer": [{ "reference": "PractitionerRole/spd-77/_history/3" }],
  "valueBoolean": true
}
```

<a id="example-observation-search"></a>
#### Search counselling decisions

```http
GET /ahd/fhir/Observation?patient=Patient/123&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result&_lastUpdated=ge2026-08-01&last=true HTTP/1.1
Accept: application/fhir+json
```

<a id="example-observation-search-result"></a>
```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "resource": {
      "resourceType": "Observation",
      "id": "ahd-500",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result"] },
      "status": "final",
      "code": { "text": "Luba kinnitada PET" },
      "subject": { "reference": "Patient/123" },
      "effectiveInstant": "2026-08-31T10:00:00+03:00",
      "performer": [{ "reference": "PractitionerRole/spd-77/_history/3" }],
      "valueBoolean": true
    },
    "search": { "mode": "match" }
  }]
}
```

<a id="example-task-write"></a>
#### Create a trusted-person invitation

The recipient is given by the Estonian personal code. The service creates the trusted-person record and returns it as `focus` and `requestedPerformer`.

```json
{
  "resourceType": "Task",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/trustee-request-task"] },
  "status": "requested",
  "intent": "proposal",
  "code": { "text": "Usaldusisikuks olemise kinnitamine" },
  "focus": { "identifier": { "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" } },
  "for": { "reference": "Patient/123" },
  "requester": { "reference": "Patient/123" },
  "requestedPerformer": [{ "reference": { "identifier": { "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" } } }]
}
```

<a id="example-task-resource"></a>
With `Prefer: return=representation`, HTTP 201 returns the stored Task; without it the body is empty and the id is in `Location`:

```json
{
  "resourceType": "Task",
  "id": "ahd-321",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/trustee-request-task"] },
  "status": "requested",
  "intent": "proposal",
  "code": { "text": "Usaldusisikuks olemise kinnitamine" },
  "focus": { "reference": "RelatedPerson/ahd-900" },
  "for": { "reference": "Patient/123" },
  "requester": { "reference": "Patient/123" },
  "requestedPerformer": [{ "reference": { "reference": "RelatedPerson/ahd-900" } }]
}
```

<a id="example-task-search"></a>
#### Search invitations

```http
GET /ahd/fhir/Task?requestedperformer-reference=RelatedPerson/ahd-900&status=requested HTTP/1.1
Accept: application/fhir+json
```

<a id="example-task-search-result"></a>
```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "resource": {
      "resourceType": "Task",
      "id": "ahd-321",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/trustee-request-task"] },
      "status": "requested",
      "intent": "proposal",
      "code": { "text": "Usaldusisikuks olemise kinnitamine" },
      "focus": { "reference": "RelatedPerson/ahd-900" },
      "for": { "reference": "Patient/123" },
      "requester": { "reference": "Patient/123" },
      "requestedPerformer": [{ "reference": { "reference": "RelatedPerson/ahd-900" } }]
    },
    "search": { "mode": "match" }
  }]
}
```

<a id="example-task-complete"></a>
#### Accept an invitation

`POST /ahd/fhir/Task/ahd-321/$complete`. The request has the same form as [digital PET confirmation](api-examples-pet.html#example-digital-complete), but the ASiC-E data file is the accepted RelatedPerson, which names the PET of the invitation in `ahd-questionnaire-response-reference`, and the Binary declares the trusted-person signed-binary profile. As there, the example container is not signed, so posting it as-is returns `AHD-055`:

```json
{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "signedBinary",
    "resource": {
      "resourceType": "Binary",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signed-binary"] },
      "contentType": "application/vnd.etsi.asic-e+zip",
      "data": "UEsDBBQAAAAAAKtiIV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIAKtiIV3crxXqKwEAAF4CAAASAAAAcmVsYXRlZHBlcnNvbi5qc29unZHNTsMwEITfZc8JTsuPVF/LGUrLrcrBiidkpcQO9rqiivLuKGkLCCEkuHlnteNvdgcKiD6FCs/HHqRpi9YI7AYhekcZsSVNprH5qigoow5iSA/UB19zC9J7akT6qJWqGw5XgDKNVTsJqZIUcI+aHQt7N+m5hBQFoHLMCG8CF9k70vuBUmhJ/8nrNSFOhTMckAfE3rs4PWoEuAqU0cG0CdsPQQ/02dX09NVge56frRfLaxrH7D9U54R5FCMpXhjW3k4/Vr7rWwgsjWVGphI+gLSEhIx6Iwwn3yE3J1nNSNM54IRrRpi3Fo9R0P2AGNmqnq1CFOX4gkGablZFsSwWxerudoYI073Zu9hwP1tW3rJ7+d19irObm8q36DiP8FPW6hRz/fhAYzmW4ztQSwECFAAUAAAAAACrYiFdiiH5RR8AAAAfAAAACAAAAAAAAAAAAAAAgAEAAAAAbWltZXR5cGVQSwECFAAUAAAACACrYiFd3K8V6isBAABeAgAAEgAAAAAAAAAAAAAAgAFFAAAAcmVsYXRlZHBlcnNvbi5qc29uUEsFBgAAAAACAAIAdgAAAKABAAAAAA=="
    }
  }]
}
```

<a id="example-task-complete-result"></a>
```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "task", "valueReference": { "reference": "Task/ahd-321/_history/2" } },
    { "name": "relatedPerson", "valueReference": { "reference": "RelatedPerson/ahd-900/_history/2" } },
    { "name": "provenance", "valueReference": { "reference": "Provenance/ahd-901/_history/1" } },
    { "name": "signedBinary", "valueReference": { "reference": "Binary/ahd-902/_history/1" } }
  ]
}
```

<a id="example-task-reject"></a>
#### Reject an invitation

`POST /ahd/fhir/Task/ahd-321/$reject` with no input parameters (any parameter gives `AHD-007`); as for `$cancel`, without a body or with an empty `Parameters` resource:

```json
{
  "resourceType": "Parameters"
}
```

<a id="example-task-reject-result"></a>
```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "task", "valueReference": { "reference": "Task/ahd-321/_history/2" } },
    { "name": "trustedPerson", "valueReference": { "reference": "RelatedPerson/ahd-900/_history/2" } }
  ]
}
```

<a id="example-related-person-read"></a>
#### Read a trusted person

```http
GET /ahd/fhir/RelatedPerson/ahd-900 HTTP/1.1
Accept: application/fhir+json
```

<a id="example-related-person-resource"></a>
The example is shortened: the response also carries `meta.versionId`, all MPI identifiers, the name and contact details of the trusted person from MPI and the relationship display in the request language.

```json
{
  "resourceType": "RelatedPerson",
  "id": "ahd-900",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee"] },
  "extension": [
    {
      "url": "https://fhir.ee/ahd/StructureDefinition/ahd-questionnaire-response-reference",
      "valueReference": { "reference": "QuestionnaireResponse/ahd-123" }
    },
    {
      "url": "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-status",
      "valueCode": "completed"
    }
  ],
  "active": true,
  "patient": { "reference": "Patient/123" },
  "identifier": [{ "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" }],
  "relationship": [{ "coding": [{ "system": "https://fhir.ee/CodeSystem/olemi-seos", "code": "CON" }] }]
}
```

<a id="example-witness-read"></a>
#### Read a PET witness

```http
GET /ahd/fhir/RelatedPerson/witness-123 HTTP/1.1
Accept: application/fhir+json
```

<a id="example-witness-resource"></a>
`meta.versionId`, `meta.lastUpdated`, `identifier`, `name` and `active` come from the witness's MPI record:

```json
{
  "resourceType": "RelatedPerson",
  "id": "witness-123",
  "meta": {
    "versionId": "2",
    "lastUpdated": "2026-10-01T10:00:00.000+03:00",
    "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-witness"]
  },
  "extension": [{
    "url": "https://fhir.ee/ahd/StructureDefinition/ahd-witness-identity",
    "valueReference": { "reference": "Patient/456" }
  }],
  "identifier": [{ "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" }],
  "active": true,
  "patient": { "reference": "Patient/123" },
  "name": [{ "family": "Kask", "given": ["Jaan"] }]
}
```

<a id="example-patient-read"></a>
#### Read a PET patient

```http
GET /ahd/fhir/Patient/123 HTTP/1.1
Accept: application/fhir+json
```

Through the FIS gateway use `GET /ahd/fhir/Patient?_id=123&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee`; the searchset Bundle holds the same Patient as its one entry.

<a id="example-patient-resource"></a>
```json
{
  "resourceType": "Patient",
  "id": "123",
  "meta": {
    "versionId": "2",
    "lastUpdated": "2026-10-01T10:00:00.000+03:00",
    "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee"]
  },
  "identifier": [{ "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" }],
  "name": [{ "family": "Tamm", "given": ["Mari"] }]
}
```

<a id="example-related-person-search"></a>
#### Search trusted persons

```http
GET /ahd/fhir/RelatedPerson?patient=Patient/123&active=true&_revinclude=Provenance:target&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-trustee HTTP/1.1
Accept: application/fhir+json
```

<a id="example-related-person-search-result"></a>
```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "resource": {
      "resourceType": "RelatedPerson",
      "id": "ahd-900",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee"] },
      "extension": [
        {
          "url": "https://fhir.ee/ahd/StructureDefinition/ahd-questionnaire-response-reference",
          "valueReference": { "reference": "QuestionnaireResponse/ahd-123" }
        },
        {
          "url": "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-status",
          "valueCode": "completed"
        }
      ],
      "active": true,
      "patient": { "reference": "Patient/123" },
      "identifier": [{ "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" }],
      "relationship": [{ "coding": [{ "system": "https://fhir.ee/CodeSystem/olemi-seos", "code": "CON" }] }]
    },
    "search": { "mode": "match" }
  }, {
    "resource": {
      "resourceType": "Provenance",
      "id": "ahd-901",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signature-provenance"] },
      "target": [{ "reference": "RelatedPerson/ahd-900/_history/2" }],
      "occurredDateTime": "2026-08-31T10:05:00Z",
      "patient": { "reference": "Patient/123" },
      "agent": [{
        "role": [{ "coding": [{
          "system": "http://terminology.hl7.org/CodeSystem/extra-security-role-type",
          "code": "datasubject"
        }] }],
        "who": { "reference": "RelatedPerson/ahd-900" }
      }],
      "entity": [{ "role": "source", "what": { "reference": "Binary/ahd-902" } }]
    },
    "search": { "mode": "include" }
  }]
}
```

<a id="example-related-person-confirm"></a>
#### Confirm a paper-signed trusted person

`POST /ahd/fhir/RelatedPerson/$confirm`. A paper confirmation stores the trusted person directly as version 1, with its own signature Provenance. The RelatedPerson has no `id`; the Provenance refers to it by the `fullUrl` of its entry, and the response returns the id that the service assigned. The RelatedPerson carries the reference to the patient's valid confirmed PET, the status `completed` and `active`:

```json
{
  "resourceType": "Parameters",
  "parameter": [{
    "name": "bundle",
    "resource": {
      "resourceType": "Bundle",
      "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signed-bundle"] },
      "type": "collection",
      "timestamp": "2026-08-31T10:05:00Z",
      "entry": [
        {
          "fullUrl": "urn:uuid:22222222-2222-4222-8222-222222222222",
          "resource": {
            "resourceType": "RelatedPerson",
            "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee"] },
            "extension": [
              {
                "url": "https://fhir.ee/ahd/StructureDefinition/ahd-questionnaire-response-reference",
                "valueReference": { "reference": "QuestionnaireResponse/ahd-123" }
              },
              {
                "url": "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-status",
                "valueCode": "completed"
              }
            ],
            "active": true,
            "patient": { "reference": "Patient/123" },
            "identifier": [{ "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" }],
            "relationship": [{ "coding": [{ "system": "https://fhir.ee/CodeSystem/olemi-seos", "code": "CON" }] }]
          }
        },
        {
          "fullUrl": "urn:uuid:33333333-3333-4333-8333-333333333333",
          "resource": {
            "resourceType": "Provenance",
            "id": "trustee-signature",
            "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signature-provenance"] },
            "target": [{ "reference": "urn:uuid:22222222-2222-4222-8222-222222222222" }],
            "occurredDateTime": "2026-08-31T10:05:00Z",
            "patient": { "reference": "Patient/123" },
            "agent": [{
              "role": [{ "coding": [{
                "system": "http://terminology.hl7.org/CodeSystem/extra-security-role-type",
                "code": "datasubject"
              }] }],
              "who": { "reference": "urn:uuid:22222222-2222-4222-8222-222222222222" }
            }]
          }
        }
      ]
    }
  }]
}
```

<a id="example-related-person-confirm-result"></a>
```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "relatedPerson", "valueReference": { "reference": "RelatedPerson/ahd-900/_history/1" } },
    { "name": "provenance", "valueReference": { "reference": "Provenance/ahd-903/_history/1" } }
  ]
}
```

<a id="example-provenance-search"></a>
#### Search signature metadata

A PET signature search by target returns the signature of the PET's latest signed version and can include its signed Binary:

```http
GET /ahd/fhir/Provenance?target=QuestionnaireResponse/ahd-123&_include=Provenance:entity:Binary HTTP/1.1
Accept: application/fhir+json
```

A search by the signature's own id, for example the `provenance` reference returned by `$complete`, returns that signature also when it belongs to an earlier PET version:

```http
GET /ahd/fhir/Provenance?_id=ahd-456&_include=Provenance:entity:Binary HTTP/1.1
Accept: application/fhir+json
```

A trusted-person signature search can also include the target RelatedPerson:

```http
GET /ahd/fhir/Provenance?target=RelatedPerson/ahd-900&_include=Provenance:entity:Binary&_include=Provenance:target:RelatedPerson HTTP/1.1
Accept: application/fhir+json
```

<a id="example-provenance-search-result"></a>
Result of the trusted-person signature search above, with both includes:

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [
    {
      "resource": {
        "resourceType": "Provenance",
        "id": "ahd-901",
        "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signature-provenance"] },
        "target": [{ "reference": "RelatedPerson/ahd-900/_history/2" }],
        "occurredDateTime": "2026-08-31T10:05:00Z",
        "patient": { "reference": "Patient/123" },
        "agent": [{
          "role": [{ "coding": [{
            "system": "http://terminology.hl7.org/CodeSystem/extra-security-role-type",
            "code": "datasubject"
          }] }],
          "who": { "reference": "RelatedPerson/ahd-900" }
        }],
        "entity": [{ "role": "source", "what": { "reference": "Binary/ahd-902" } }]
      },
      "search": { "mode": "match" }
    },
    {
      "resource": {
        "resourceType": "Binary",
        "id": "ahd-902",
        "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signed-binary"] },
        "contentType": "application/vnd.etsi.asic-e+zip",
        "data": "UEsDBBQAAAAAAKtiIV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIAKtiIV3crxXqKwEAAF4CAAASAAAAcmVsYXRlZHBlcnNvbi5qc29unZHNTsMwEITfZc8JTsuPVF/LGUrLrcrBiidkpcQO9rqiivLuKGkLCCEkuHlnteNvdgcKiD6FCs/HHqRpi9YI7AYhekcZsSVNprH5qigoow5iSA/UB19zC9J7akT6qJWqGw5XgDKNVTsJqZIUcI+aHQt7N+m5hBQFoHLMCG8CF9k70vuBUmhJ/8nrNSFOhTMckAfE3rs4PWoEuAqU0cG0CdsPQQ/02dX09NVge56frRfLaxrH7D9U54R5FCMpXhjW3k4/Vr7rWwgsjWVGphI+gLSEhIx6Iwwn3yE3J1nNSNM54IRrRpi3Fo9R0P2AGNmqnq1CFOX4gkGablZFsSwWxerudoYI073Zu9hwP1tW3rJ7+d19irObm8q36DiP8FPW6hRz/fhAYzmW4ztQSwECFAAUAAAAAACrYiFdiiH5RR8AAAAfAAAACAAAAAAAAAAAAAAAgAEAAAAAbWltZXR5cGVQSwECFAAUAAAACACrYiFd3K8V6isBAABeAgAAEgAAAAAAAAAAAAAAgAFFAAAAcmVsYXRlZHBlcnNvbi5qc29uUEsFBgAAAAACAAIAdgAAAKABAAAAAA=="
      },
      "search": { "mode": "include" }
    },
    {
      "resource": {
        "resourceType": "RelatedPerson",
        "id": "ahd-900",
        "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-trustee"] },
        "extension": [
          {
            "url": "https://fhir.ee/ahd/StructureDefinition/ahd-questionnaire-response-reference",
            "valueReference": { "reference": "QuestionnaireResponse/ahd-123" }
          },
          {
            "url": "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-status",
            "valueCode": "completed"
          }
        ],
        "active": true,
        "patient": { "reference": "Patient/123" },
        "identifier": [{ "system": "https://fhir.ee/sid/pid/est/ni", "value": "49002010965" }],
        "relationship": [{ "coding": [{ "system": "https://fhir.ee/CodeSystem/olemi-seos", "code": "CON" }] }]
      },
      "search": { "mode": "include" }
    }
  ]
}
```
