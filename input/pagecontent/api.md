This page describes the public FHIR R5 contract of the PET (patient's end-of-life directive) service. The runtime `GET /ahd/fhir/metadata` response is authoritative for a deployed environment.

The page describes version 0.1.7 of the service. An environment that still runs 0.1.6 does not yet have the refusal `AHD-092` (a hidden counselling decision), the `PractitionerRole/spd-{number}` form of the practitioner role references, or the questionnaire version check behind `AHD-014`. The refusal `AHD-093` (a deceased patient) and the health record check of `$validate` (`AHD-086`) come with a release after 1.0.0.

### Pages of the description

- This page: base URL and headers, authorization, common rules and the contract synchronization.
- [Resources and interactions](api-resources.html): every supported resource and interaction with its rules.
- [Searches, language and signing](api-rules.html): searches, language and code displays, contact details, paper and digital signing.
- [Errors](api-errors.html): error responses, error codes and the request limit.
- [Examples](api-examples.html): the endpoint-to-example map and the general examples.
- [PET examples](api-examples-pet.html): requests and responses of the PET interactions.
- [Other examples](api-examples-other.html): counselling decision, invitation, trusted person, witness, patient and signature metadata.

### Base URL and headers

The FHIR endpoint is available below the service context path:

```text
https://{environment-host}/ahd/fhir
```

Requests and responses use `application/fhir+json`. Bundle transaction and batch interactions are not supported (`405` `AHD-087`).

Calls are protected by the upTIS security layer and must carry the authorization and X-Road tracing headers required by the environment.

| Header | Use |
| --- | --- |
| `Authorization: Bearer {token}` | Access token of the upTIS authorization service. Required on every route except `GET /metadata`, `GET /OperationDefinition` and `GET /OperationDefinition/{id}`. A machine-to-machine (service) token is refused on all other routes, except the version reads of the Integrity service (see [Version reads](#version-reads)). An expired or unknown session is answered with HTTP 401; when the authorization service does not answer or fails, the answer is HTTP 500 `AHD-003`. |
| `Accept-Language` | Language of displays and question texts: `et` (`et-EE`), `en` (`en-US`, `en-GB`) or `ru` (`ru-RU`); the first supported tag wins, Estonian otherwise. See [Language and code displays](api-rules.html#language-and-code-displays). |
| `Prefer: return=OperationOutcome` | On a read by id, returns the response warnings instead of the resource. See [Response warnings](api-rules.html#response-warnings). |
| `Prefer: return=representation` | On create and update, returns the stored resource in the body; without it the body is empty. See [Create and update responses](#create-and-update-responses). |

#### Create and update responses

`POST` and `PUT` return a body only when the request asks for one with `Prefer`:

- Without `Prefer` (or with `return=minimal`) the body is empty. The id and the version are in the headers: `Location` (create, HTTP 201) or `Content-Location` (update, HTTP 200) holds `{type}/{id}/_history/{version}`, and `ETag` holds the version as `W/"{version}"`; `Last-Modified` is sent too.
- `Prefer: return=representation` returns the stored resource with its assigned `id` and `meta.versionId`.
- `Prefer: return=OperationOutcome` returns an OperationOutcome without issues.

As on a read, `return` must be the only preference of the first `Prefer` header: with another preference after a comma (`return=representation, handling=strict`) the value is not recognized. The operations (`$complete`, `$confirm`, `$cancel`, `$reject`, `$validate`, `$pdf`) do not use `Prefer`; each answers HTTP 200 with the output described for it.

### Authorization

Every interaction is authorized for the caller's role; a refusal is HTTP 403 `AHD-037`. The service then applies its own patient-scope and business rules to every call, so a resource visible to one caller is not automatically visible to another.

- **Patient**: the person themself, over the identities linked in MPI.
- **Representative**: a legal representative of the patient; read access only.
- **Healthcare worker**: physician, dentist, nurse or midwife.
- **Physician**: a healthcare worker with the physician qualification. Interactions marked *physician* refuse every other healthcare worker, a dentist included.
- **Trusted person** and **invitation recipient**: authenticate in the patient role; the service decides from its own trusted-person data whether the caller is the trusted person or the invited person of another patient.

| Interaction | Patient | Representative | Healthcare worker | Trusted person, invitation recipient |
| --- | --- | --- | --- | --- |
| `GET /QuestionnaireResponse/{id}`, `GET /QuestionnaireResponse/{id}/_history/{versionId}`, `GET /QuestionnaireResponse` | yes | yes | yes | the confirmed PET of their patient |
| `GET /QuestionnaireResponse/$pdf`, `POST /QuestionnaireResponse/$pdf` | yes | yes | yes | the confirmed PET of their patient |
| `POST /QuestionnaireResponse`, `PUT /QuestionnaireResponse/{id}`, `POST /QuestionnaireResponse/$validate` | yes | – | yes | – |
| `DELETE /QuestionnaireResponse/{id}` | yes | – | yes | – |
| `POST /QuestionnaireResponse/$complete`, `POST /QuestionnaireResponse/{id}/$complete` | yes | – | *physician* | – |
| `POST /QuestionnaireResponse/{id}/$cancel` | yes | – | *physician* | – |
| `POST /Observation` | – | – | *physician* | – |
| `GET /Observation` | yes | yes | yes | – |
| `POST /Observation/{id}/$cancel` | – | – | *physician* of the registering organisation | – |
| `POST /Task`, `DELETE /Task/{id}` | yes | – | physician, dentist, nurse or midwife | – |
| `GET /Task` | yes | yes | yes | their own invitations |
| `POST /Task/{id}/$complete`, `POST /Task/{id}/$reject` | – | – | – | the invited person |
| `GET /RelatedPerson`, `GET /RelatedPerson/{id}` (trusted person) | yes | yes | yes | their own record |
| `DELETE /RelatedPerson/{id}` | yes | – | physician, dentist, nurse or midwife | themself |
| `POST /RelatedPerson/$confirm` | – | – | physician, dentist, nurse or midwife | – |
| `GET /RelatedPerson/{witness id}` | yes | yes | yes | the witness of their patient's PET |
| `GET /Patient/{id}`, `GET /Patient` | yes | yes | yes | their patient |
| `GET /Provenance` | yes | yes | yes | their own trusted-person signature; the signature of their patient's confirmed PET |
| `GET /metadata`, `GET /OperationDefinition`, `GET /OperationDefinition/{id}` | no token required | | | |

"Yes" in the patient and representative columns means the data of the patient themself or of the represented patient; a request body cannot grant access to another patient (`AHD-037`). Operations other than `$pdf` are not available with `GET` (`405` `AHD-087`).

A route or interaction that is not in the table, for example a read by id that the API does not offer, the history of a Patient, an operation with `GET`, a write on a resource that has none, an unknown resource type or a Bundle `POST /`, is answered with HTTP 405 `AHD-087` (`issue.code` `not-supported`) whatever the caller's permissions. Such a request is not processed and is not logged. The history of a QuestionnaireResponse is not offered either, but its paths fall under the read permission of the resource: a caller without it gets `403` `AHD-037`, a caller with it a not-supported answer without the `AHD-087` code. The history of a RelatedPerson (`GET /RelatedPerson/{id}/_history`) gets `405` `AHD-087`. Through the FIS gateway such a request does not reach the service: FIS answers an interaction that the service's CapabilityStatement does not list with HTTP 406 `FEST_020` itself. Without a token the answer is HTTP 401; a machine-to-machine token gets `403` `AHD-037` on every route but the public ones and the version reads of the Integrity service.

#### Version reads

`GET /QuestionnaireResponse/{id}/_history/{versionId}` is offered to the users in the table above. The version reads `GET /Task/{id}/_history/{versionId}`, `GET /RelatedPerson/{id}/_history/{versionId}` (trusted person) and `GET /Observation/{id}/_history/{versionId}` are offered only to the Integrity service, which validates the registered versions; every other caller, a user with any permissions included, gets `405` `AHD-087`. The Integrity service also reads PET versions. Its session must carry only the service role and the Integrity permission: a service session without the permission gets `405` `AHD-087`, a session that carries the service role together with another role `403` `AHD-037`. The Integrity service gets the version as it was stored, without translations, warnings or the signature deadline and without a patient-scope check; a trusted-person version carries no MPI identifiers, name, contacts or relationship display. An unknown version gives the not-found code of the resource (`AHD-010`, `AHD-070`, `AHD-034`, `AHD-047`). `GET /Task/{id}` and `GET /Observation/{id}` are not offered (`405` `AHD-087`), although the CapabilityStatement declares `read` for these types.

### Common rules

- Read, search, create, update, delete and operations are authorized independently. A resource visible to one caller is not automatically visible to another.
- Query parameter names and values must be correctly percent-encoded UTF-8; a literal `%` is sent as `%25`. A query string that cannot be decoded (`%` not followed by two hexadecimal digits, or bytes that are not UTF-8) is rejected on every endpoint with `400` `AHD-035` naming the parameter, after the authorization; such a parameter is never ignored.
- Patient references are resolved against the caller's session and MPI identities, linked identities included. A request body cannot grant access to another patient (`AHD-037`).
- A healthcare worker session with a patient context (the patient opened in the session) reads, searches, deletes and cancels only that patient's PET, counselling decisions, invitations, trusted persons, witness and signature data, over the persons linked to the patient in MPI; another patient's data answers `403` `AHD-037`, as on the writes, except `RelatedPerson/$confirm`, which answers `AHD-071`. A healthcare worker session without a patient context is not compared.
- The person type, age and legal capacity of the PET patient, the witness and the invitation recipient are read from the person's primary MPI record. When the person has linked identities and MPI names no unique primary record, the request fails with `AHD-003` and nothing is stored. An empty legal-status answer counts as full legal capacity.
- A healthcare worker author is stored and returned with the version of the PractitionerRole: `QuestionnaireResponse.author`, `Observation.performer` and `Task.requester` come back as `PractitionerRole/{id}/_history/{version}`, also when the request sent no version. A version named in the request is stored unchanged; otherwise the role's current SPD version is stored. A stored reference without a version is returned as stored. This applies to POST and PUT `QuestionnaireResponse`, `$complete`, `$validate`, POST `Observation` and POST `Task`:
  - a `_history` part that is not an integer, or a version outside 1–32767, is rejected with `AHD-035`;
  - a patient reference must not have a `_history` part (`AHD-035`);
  - when SPD returns no numeric version for the role, the request fails with `AHD-003`.
- Confirmation and cancellation create new versions; signed versions are never rewritten.
- Successful create returns HTTP 201 with `Location`; update and read return HTTP 200. Create and update return the stored resource only with `Prefer: return=representation`, see [Create and update responses](#create-and-update-responses). Conditional create is not supported: `POST /QuestionnaireResponse`, `POST /Observation` and `POST /Task` with an `If-None-Exist` header are rejected with `AHD-007`. Successful delete returns HTTP 204 without a body; successful `$cancel` returns HTTP 200 without a body.
- When the patient named in the request cannot be resolved to an Estonian or foreign personal code in MPI, the request fails with `AHD-083`.
- A `string` or `text` answer must not be longer than the questionnaire item's `maxLength` (`AHD-084`), on create, update, `$complete`, `$validate` and `$pdf` with `questionnaireResponse`. Every character counts, spaces and line breaks included; an item without `maxLength` has no upper limit. The minimum length (`AHD-032`, the `minLength` extension) counts letters only and is checked on `$complete` and `$validate`.
- Question-level PET errors (`AHD-032`, `AHD-048` to `AHD-054`, `AHD-082`, `AHD-084`) carry `issue.expression` with the FHIRPath of the question, for example `QuestionnaireResponse.repeat(item | answer.item).where(linkId='pet-indication')`. A single quote or backslash in a `linkId` is escaped with a backslash. For a missing mandatory answer (`AHD-054`) the item is not in the response, so the client uses the `linkId` in the path.
- A question nested under an answer whose `enableWhen` refers to the parent question is evaluated against that answer only, so a free-text "other" answer belongs to the "other" choice alone: under another answer it gives `AHD-053`, and the "other" choice without it gives `AHD-054` on confirmation and `$validate` when the nested question is mandatory.

### Contract synchronization

The PET service and this implementation guide publish the same profiles, extensions and canonical definitions. Resources:

- PET: [AHD content](StructureDefinition-ahd-content.html), with the extensions [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html), [`ahd-signature-deadline`](StructureDefinition-ahd-signature-deadline.html) and [`ahd-witness-reference`](StructureDefinition-ahd-witness-reference.html)
- Counselling decision: [AHD counselling result](StructureDefinition-ahd-counseling-result.html)
- Trusted-person invitation: [Trusted-person request Task](StructureDefinition-trustee-request-task.html)
- Trusted person: [AHD trusted person](StructureDefinition-ahd-trustee.html), with the extensions [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html) and [`ahd-trustee-status`](StructureDefinition-ahd-trustee-status.html)
- PET witness: [AHD witness](StructureDefinition-ahd-witness.html), with the extension [`ahd-witness-identity`](StructureDefinition-ahd-witness-identity.html)
- PET patient: [AHD patient for trustee](StructureDefinition-ahd-patient-for-trustee.html)
- Signatures: [PET signature Provenance](StructureDefinition-ahd-signature-provenance.html), [Trusted-person signature Provenance](StructureDefinition-ahd-trustee-signature-provenance.html), [PET signed Bundle](StructureDefinition-ahd-signed-bundle.html), [Trusted-person signed Bundle](StructureDefinition-ahd-trustee-signed-bundle.html), [PET signed Binary](StructureDefinition-ahd-signed-binary.html), [Trusted-person signed Binary](StructureDefinition-ahd-trustee-signed-binary.html) and the signer role value set [`ahd-signer-role-vs`](ValueSet-ahd-signer-role-vs.html)

Operations and custom search parameters:

- [PET confirmation](OperationDefinition-ahd-complete.html)
- [PET cancellation](OperationDefinition-ahd-cancel.html)
- [PET PDF request](OperationDefinition-ahd-pdf.html)
- [PET validation](OperationDefinition-ahd-validate.html)
- [Counselling decision cancellation](OperationDefinition-ahd-observation-cancel.html)
- [Trusted-person invitation acceptance](OperationDefinition-ahd-task-complete.html)
- [Trusted-person invitation rejection](OperationDefinition-ahd-task-reject.html)
- [Trusted-person confirmation](OperationDefinition-ahd-trustee-confirm.html)
- [Latest counselling decision](SearchParameter-ahd-counseling-last.html)
- [Search by PET id](SearchParameter-ahd-questionnaire-response-id.html)
- [Trusted persons by status](SearchParameter-ahd-trustee-status.html)

The service serves the same eight operation definitions through [`GET /OperationDefinition`](api-resources.html#operationdefinition-operation-contracts).

Any change to the service `CapabilityStatement`, these conformance resources, endpoint rules or examples must be reflected in these pages and republished in the IG.
