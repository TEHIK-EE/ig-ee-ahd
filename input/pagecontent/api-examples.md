This page maps the endpoints a client application calls to their request and response examples and holds the examples that are not bound to one resource. `GET /metadata` and the version reads of the integrity validation have no example. It is a part of the [PET FHIR API](api.html) description.

### Endpoint-to-example map

| Endpoint | Request example | Success response | Important rule |
| --- | --- | --- | --- |
| `GET /QuestionnaireResponse/{id}` | [Read request](api-examples-pet.html#example-read) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Current version. |
| `GET /QuestionnaireResponse/{id}/_history/{versionId}` | [Version-read request](api-examples-pet.html#example-vread) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Both ids are required. |
| `POST /QuestionnaireResponse` | [Create PET](api-examples-pet.html#example-qr-write) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Creates only an `in-progress` PET. |
| `PUT /QuestionnaireResponse/{id}` | [Update PET](api-examples-pet.html#example-qr-write) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Path and body ids must match. |
| `DELETE /QuestionnaireResponse/{id}` | [Delete request](api-examples-pet.html#example-delete) | [No-content response](api-examples-pet.html#example-no-content) | Only a pre-filled PET. |
| `GET /QuestionnaireResponse` | [PET search](api-examples-pet.html#example-qr-search) | [Search Bundle](api-examples-pet.html#example-qr-search-result) | Requires `patient` or `_id`. |
| `POST /QuestionnaireResponse/$complete` | [Paper completion](api-examples-pet.html#example-paper-complete) | [Paper completion Parameters](api-examples-pet.html#example-qr-paper-complete-result) | New PET; exactly one `bundle` or `signedBinary`. |
| `POST /QuestionnaireResponse/{id}/$complete` | [Digital completion](api-examples-pet.html#example-digital-complete) | [Digital completion Parameters](api-examples-pet.html#example-qr-digital-complete-result) | Existing PET; exactly one `bundle` or `signedBinary`; the PET carries the `id` of the URL. |
| `GET /QuestionnaireResponse/$pdf` | [PDF request](api-examples-pet.html#example-pdf) | [PDF Binary](api-examples-pet.html#example-pdf-result) | Exactly one of `_id`, `patient` or `patient.identifier`. |
| `POST /QuestionnaireResponse/$pdf` | [PDF request with Parameters](api-examples-pet.html#example-pdf-post) | [PDF Binary](api-examples-pet.html#example-pdf-result) | Only this form takes `questionnaireResponse`. |
| `POST /QuestionnaireResponse/$validate` | [Validate PET](#example-validate) | [Validation result](#example-validate-result) | HTTP 200 also when a content check fails. |
| `POST /QuestionnaireResponse/{id}/$cancel` | [Cancel request](api-examples-pet.html#example-cancel) | [Empty success](api-examples-pet.html#example-empty-success) | No input parameters; any parameter `AHD-007`. |
| `POST /Observation` | [Create decision](api-examples-other.html#example-observation-write) | [Observation](api-examples-other.html#example-observation-resource) | Physician only. |
| `GET /Observation` | [Decision search](api-examples-other.html#example-observation-search) | [Observation Bundle](api-examples-other.html#example-observation-search-result) | `patient` and `_profile` are mandatory. |
| `POST /Observation/{id}/$cancel` | [Cancel request](api-examples-pet.html#example-cancel) | [Empty success](api-examples-pet.html#example-empty-success) | No input parameters; any parameter `AHD-007`. |
| `POST /Task` | [Create invitation](api-examples-other.html#example-task-write) | [Task](api-examples-other.html#example-task-resource) | Patient and the recipient's personal code are required. |
| `GET /Task` | [Invitation search](api-examples-other.html#example-task-search) | [Task Bundle](api-examples-other.html#example-task-search-result) | Required parameters depend on the caller. |
| `DELETE /Task/{id}` | [Delete request](api-examples-pet.html#example-delete) | [No-content response](api-examples-pet.html#example-no-content) | Only a `requested` invitation. |
| `POST /Task/{id}/$complete` | [Accept invitation](api-examples-other.html#example-task-complete) | [Acceptance Parameters](api-examples-other.html#example-task-complete-result) | Signer must be the recipient; the signed RelatedPerson names the PET of the invitation. |
| `POST /Task/{id}/$reject` | [Reject invitation](api-examples-other.html#example-task-reject) | [Rejection Parameters](api-examples-other.html#example-task-reject-result) | No input parameters; any parameter `AHD-007`. |
| `GET /RelatedPerson/{id}` | [Trusted-person read](api-examples-other.html#example-related-person-read) | [RelatedPerson](api-examples-other.html#example-related-person-resource) | Caller must be entitled to the patient. |
| `GET /RelatedPerson` | [Trusted-person search](api-examples-other.html#example-related-person-search) | [RelatedPerson Bundle](api-examples-other.html#example-related-person-search-result) | `_profile` is mandatory; the other required parameters depend on the caller. |
| `GET /RelatedPerson/{witness id}` | [Witness read](api-examples-other.html#example-witness-read) | [RelatedPerson](api-examples-other.html#example-witness-resource) | No version read. |
| `DELETE /RelatedPerson/{id}` | [Delete request](api-examples-pet.html#example-delete) | [No-content response](api-examples-pet.html#example-no-content) | PET and authorization rules apply. |
| `POST /RelatedPerson/$confirm` | [Paper confirmation](api-examples-other.html#example-related-person-confirm) | [Confirmation Parameters](api-examples-other.html#example-related-person-confirm-result) | Physician, dentist, nurse or midwife; exactly one `bundle`. |
| `GET /Patient?_id={id}`, `GET /Patient/{id}` | [Patient read](api-examples-other.html#example-patient-read) | [Patient](api-examples-other.html#example-patient-resource) | A PET must exist; caller must be entitled to the patient. The search requires `_id` and `_profile` and returns the same Patient as its one entry. |
| `GET /Provenance` | [Provenance search](api-examples-other.html#example-provenance-search) | [Provenance Bundle](api-examples-other.html#example-provenance-search-result) | Requires `target` or `_id`. |
| `GET /OperationDefinition` | [Operation definition search](#example-operation-definition-search) | [OperationDefinition Bundle](#example-operation-definition-search-result) | No token required. |
| `GET /OperationDefinition/{id}` | [Operation definition read](#example-operation-definition-read) | [OperationDefinition](#example-operation-definition-resource) | No token required; version 1 only. |
| Any failed request | – | [Error response](#example-operation-outcome) | Evaluate the HTTP status and `issue.details.coding`. |
| Any request over the request limit | – | [Request limit exceeded](#example-throttled) | HTTP 429; wait for `Retry-After`. |

### Request and response examples

The JSON examples are complete FHIR resources that satisfy the mandatory elements of the PET profiles. Answers (`item`) are omitted. Identifiers and headers are illustrative.

The example instances of this guide show the same resources with answers: a [digitally signed PET](QuestionnaireResponse-ahd-questionnaire-response-example.html), a [pre-filled PET with the signature deadline](QuestionnaireResponse-ahd-questionnaire-response-prefilled-example.html), a [paper confirmation request with a witness](Parameters-ahd-complete-paper-request-example.html), a [digital signature Provenance](Provenance-ahd-signature-provenance-example.html), the [counselling decisions](Observation-ahd-counseling-positive-result-example.html), an [invitation](Task-ahd-trustee-request-task-example.html), a [trusted person](RelatedPerson-ahd-trustee-example.html), a [trusted-person paper confirmation request](Parameters-ahd-trustee-confirm-request-example.html) and a [witness](RelatedPerson-witness-example.html).

<a id="example-operation-definition-search"></a>
#### Read operation definitions

Both requests are answered without a token.

```http
GET /ahd/fhir/OperationDefinition?_id=ahd-observation-cancel HTTP/1.1
Accept: application/fhir+json
```

<a id="example-operation-definition-search-result"></a>
Without `_id` the Bundle holds every definition; `description` is shortened here:

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "resource": {
      "resourceType": "OperationDefinition",
      "id": "ahd-observation-cancel",
      "url": "https://fhir.ee/ahd/OperationDefinition/ahd-observation-cancel",
      "version": "0.1.0",
      "name": "AHDObservationCancel",
      "title": "Counseling decision cancellation ($cancel)",
      "status": "active",
      "kind": "operation",
      "experimental": false,
      "publisher": "TEHIK",
      "description": "UC-AHD-069: cancels a mistakenly registered counseling decision.",
      "affectsState": true,
      "code": "cancel",
      "resource": ["Observation"],
      "system": false,
      "type": false,
      "instance": true
    },
    "search": { "mode": "match" }
  }]
}
```

<a id="example-operation-definition-read"></a>
```http
GET /ahd/fhir/OperationDefinition/ahd-observation-cancel HTTP/1.1
Accept: application/fhir+json
```

<a id="example-operation-definition-resource"></a>
HTTP 200 returns the definition (`description` shortened here):

```json
{
  "resourceType": "OperationDefinition",
  "id": "ahd-observation-cancel",
  "url": "https://fhir.ee/ahd/OperationDefinition/ahd-observation-cancel",
  "version": "0.1.0",
  "name": "AHDObservationCancel",
  "title": "Counseling decision cancellation ($cancel)",
  "status": "active",
  "kind": "operation",
  "experimental": false,
  "publisher": "TEHIK",
  "description": "UC-AHD-069: cancels a mistakenly registered counseling decision.",
  "affectsState": true,
  "code": "cancel",
  "resource": ["Observation"],
  "system": false,
  "type": false,
  "instance": true
}
```

<a id="example-validate"></a>
#### Validate a PET before signing

`POST /ahd/fhir/QuestionnaireResponse/$validate` with the PET as the request body. The PET carries the id of the stored PET it will confirm; without an id it is validated as a new PET.

```json
{
  "resourceType": "QuestionnaireResponse",
  "id": "ahd-123",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"] },
  "extension": [{
    "url": "https://fhir.ee/ahd/StructureDefinition/ahd-signed-digitally",
    "valueBoolean": true
  }],
  "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.0.0",
  "status": "completed",
  "subject": { "reference": "Patient/123" },
  "author": { "reference": "Patient/123" },
  "language": "et"
}
```

<a id="example-validate-result"></a>
A passing PET returns an information issue; a failed content check returns HTTP 200 with the error issue in the form of the [error response](#example-operation-outcome).

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "information",
    "code": "informational",
    "details": { "text": "All OK" }
  }]
}
```

<a id="example-operation-outcome"></a>
#### Error response

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "error",
    "code": "invalid",
    "details": {
      "coding": [{ "system": "https://ahd.tehik.ee/issue", "code": "AHD-035" }],
      "text": "Invalid 'status' parameter value, allowed values: in-progress, completed"
    }
  }]
}
```

<a id="example-throttled"></a>
#### Request limit exceeded

```http
HTTP/1.1 429 Too Many Requests
Retry-After: 1
```

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "error",
    "code": "throttled",
    "details": { "text": "Too many requests, try again later" }
  }]
}
```
