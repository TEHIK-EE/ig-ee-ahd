This page describes the public FHIR R5 API of the PET (patient's end-of-life directive) service. In a deployed environment, the `GET /ahd/fhir/metadata` response is authoritative.

### Pages of the description

- This page: base URL and headers, authorization, common rules and the published conformance resources.
- [Resources and interactions](api-resources.html): every supported resource and interaction with its rules.
- [Searches, language and signing](api-rules.html): searches, language and code displays, contact details, paper and digital signing.
- [Errors](api-errors.html): error responses, error codes and the request limit.
- [Examples](api-examples.html): the endpoint-to-example map and the general examples.
- [PET examples](api-examples-pet.html): requests and responses of the PET interactions.
- [Other examples](api-examples-other.html): counselling decision, invitation, trusted person, witness, patient and signature metadata.

### Base URL and headers

The FHIR endpoint is below the service context path:

```text
https://{environment-host}/ahd/fhir
```

Requests and responses use `application/fhir+json`. Bundle transactions and batches are not supported (`405` `AHD-087`).

Every call must carry the authorization and X-Road tracing headers that the environment requires.

| Header | Use |
| --- | --- |
| `Authorization: Bearer {token}` | Access token of the upTIS authorization service. Required on every route except `GET /metadata`, `GET /OperationDefinition` and `GET /OperationDefinition/{id}`. A machine-to-machine token is refused on all other routes, except the version reads of the Integrity service (see [Version reads](#version-reads)). An expired or unknown session gets HTTP 401. If the authorization service fails, the answer is HTTP 500 `AHD-003`. |
| `Accept-Language` | Language of displays and question texts: `et` (`et-EE`), `en` (`en-US`, `en-GB`) or `ru` (`ru-RU`). The first supported tag wins; the default is Estonian. See [Language and code displays](api-rules.html#language-and-code-displays). |
| `Prefer: return=OperationOutcome` | On a read by id, returns the response warnings instead of the resource. See [Response warnings](api-rules.html#response-warnings). |
| `Prefer: return=representation` | On create and update, returns the stored resource. Without it the body is empty. See [Create and update responses](#create-and-update-responses). |

#### Create and update responses

`POST` and `PUT` return a body only if the request asks for one with `Prefer`:

- Without `Prefer`, or with `return=minimal`, the body is empty. `Location` (create, HTTP 201) or `Content-Location` (update, HTTP 200) holds `{type}/{id}/_history/{version}`. `ETag` holds the version as `W/"{version}"`, and `Last-Modified` is also sent.
- `Prefer: return=representation` returns the stored resource with its `id` and `meta.versionId`.
- `Prefer: return=OperationOutcome` returns an OperationOutcome without issues.

`return` must be the only preference in the first `Prefer` header. If another preference follows after a comma (`return=representation, handling=strict`), the value is not recognised. The operations (`$complete`, `$confirm`, `$cancel`, `$reject`, `$validate`, `$pdf`) ignore `Prefer`; each returns HTTP 200 with its own output.

### Authorization

Every interaction is authorized by the caller's role; a refusal is HTTP 403 `AHD-037`. The service then applies its patient-scope and business rules, so a resource visible to one caller is not necessarily visible to another.

- **Patient**: the person themself, including the identities linked in MPI.
- **Representative**: a legal representative of the patient; read access only.
- **Healthcare worker**: physician, dentist, nurse or midwife.
- **Physician**: a healthcare worker with the physician qualification. Interactions marked *physician* refuse every other healthcare worker, including a dentist.
- **Trusted person** and **invitation recipient**: authenticate in the patient role. The service decides from its own data whether the caller is another patient's trusted person or invited person.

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

"Yes" for the patient and the representative means the data of the patient themself or of the represented patient. A request body cannot grant access to another patient (`AHD-037`). Operations other than `$pdf` are not available with `GET` (`405` `AHD-087`).

A route or interaction that is not in the table gets HTTP 405 `AHD-087` (`issue.code` `not-supported`), whatever the caller's permissions. Examples are a read by id that the API does not offer, the history of a Patient, an operation with `GET`, an unknown resource type and a Bundle `POST /`. Through the FIS gateway such a request does not reach the service: FIS itself answers HTTP 406 `FEST_020` for an interaction that the CapabilityStatement does not list.

#### Version reads

`GET /QuestionnaireResponse/{id}/_history/{versionId}` is available to the users in the table above. The version reads of Task, RelatedPerson (trusted person) and Observation (`GET /{type}/{id}/_history/{versionId}`) are available only to the Integrity service, which validates the registered versions. Every other caller gets `405` `AHD-087`. The Integrity service also reads PET versions. Its session must carry only the service role and the Integrity permission. A service session without the permission gets `405` `AHD-087`. A session with the service role and another role gets `403` `AHD-037`. The Integrity service gets the version as stored: without translations, warnings, the signature deadline or a patient-scope check. A trusted-person version has no MPI identifiers, name, contacts or relationship display. An unknown version gets the not-found code of the resource (`AHD-010`, `AHD-070`, `AHD-034`, `AHD-047`). `GET /Task/{id}` and `GET /Observation/{id}` are not offered (`405` `AHD-087`), although the CapabilityStatement declares `read` for them.

### Common rules

- Read, search, create, update, delete and operations are authorized separately.
- Query parameter names and values must be percent-encoded UTF-8; send a literal `%` as `%25`. If the query string cannot be decoded, the request gets `400` `AHD-035` naming the parameter. This is checked after the authorization, on every endpoint.
- Patient references are resolved against the caller's session and the MPI identities, including linked identities.
- A healthcare worker session with a patient context reads, searches, deletes and cancels only that patient's data, including the persons linked to the patient in MPI. This covers the PET, counselling decisions, invitations, trusted persons, witness and signature data. Another patient's data gets `403` `AHD-037`, except `RelatedPerson/$confirm`, which gets `AHD-071`. Without a patient context, no comparison is made.
- The person type, age and legal capacity of the PET patient, the witness and the invitation recipient come from the person's primary MPI record. If the person has linked identities and MPI names no unique primary record, the request gets `AHD-003` and nothing is stored. An empty legal-status answer counts as full legal capacity.
- A healthcare worker author is stored and returned with the PractitionerRole version: `QuestionnaireResponse.author`, `Observation.performer` and `Task.requester` are returned as `PractitionerRole/{id}/_history/{version}`. A version given in the request is stored unchanged; otherwise the role's current SPD version is stored. This applies to POST and PUT `QuestionnaireResponse`, `$complete`, `$validate`, POST `Observation` and POST `Task`:
  - a `_history` part that is not an integer, or a version outside 1–32767, gets `AHD-035`;
  - a patient reference must not have a `_history` part (`AHD-035`);
  - if SPD returns no numeric version for the role, the request gets `AHD-003`.
- Confirmation and cancellation create new versions. Signed versions are never rewritten.
- A successful create returns HTTP 201 with `Location`; update and read return HTTP 200. See [Create and update responses](#create-and-update-responses). Conditional create is not supported: an `If-None-Exist` header on `POST /QuestionnaireResponse`, `POST /Observation` or `POST /Task` gets `AHD-007`. A successful delete returns HTTP 204, and a successful `$cancel` HTTP 200, both without a body.
- If MPI cannot resolve the patient of the request to an Estonian or foreign personal code, the request gets `AHD-083`.
- A `string` or `text` answer must not be longer than the item's `maxLength` (`AHD-084`). This is checked on create, update, `$complete`, `$validate` and `$pdf` with `questionnaireResponse`. Every character counts, including spaces and line breaks. An item without `maxLength` has no upper limit. The minimum length (`AHD-032`, the `minLength` extension) counts letters only and is checked on `$complete` and `$validate`.
- Question-level PET errors (`AHD-032`, `AHD-048` to `AHD-054`, `AHD-082`, `AHD-084`) carry the FHIRPath of the question in `issue.expression`, for example `QuestionnaireResponse.repeat(item | answer.item).where(linkId='pet-indication')`. A single quote or backslash in a `linkId` is escaped with a backslash. For a missing mandatory answer (`AHD-054`), the item is not in the request, so use the `linkId` in the path.
- A question nested under an answer, whose `enableWhen` refers to the parent question, is evaluated against that answer only. A free-text "other" answer therefore belongs to the "other" choice: under another answer it gets `AHD-053`. If the nested question is mandatory, the "other" choice without it gets `AHD-054` on confirmation and on `$validate`.

### Contract synchronization

The PET service and this guide publish the same profiles, extensions and canonical definitions:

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

The service also serves the eight operation definitions through [`GET /OperationDefinition`](api-resources.html#operationdefinition-operation-contracts).
