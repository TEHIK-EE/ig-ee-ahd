This page describes the public FHIR R5 contract of the PET (patient's end-of-life directive) service. The runtime `GET /ahd/fhir/metadata` response is authoritative for a deployed environment.

The page describes version 0.1.7 of the service. An environment that still runs 0.1.6 does not yet have the refusal `AHD-092` (a hidden counselling decision), the `PractitionerRole/spd-{number}` form of the practitioner role references, or the questionnaire version check behind `AHD-014`. The refusal `AHD-093` (a deceased patient) and the health record check of `$validate` (`AHD-086`) come with the release after 0.1.7.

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
| `Accept-Language` | Language of displays and question texts: `et` (`et-EE`), `en` (`en-US`, `en-GB`) or `ru` (`ru-RU`); the first supported tag wins, Estonian otherwise. See [Language and code displays](#language-and-code-displays). |
| `Prefer: return=OperationOutcome` | On a read by id, returns the response warnings instead of the resource. See [Response warnings](#response-warnings). |
| `Prefer: return=representation` | On create and update, returns the stored resource in the body; without it the body is empty. See [Create and update responses](#create-and-update-responses). |

#### Create and update responses

`POST` and `PUT` return a body only when the request asks for one with `Prefer`:

- Without `Prefer` (or with `return=minimal`) the body is empty. The id and the version are in the headers: `Location` (create, HTTP 201) or `Content-Location` (update, HTTP 200) holds `{type}/{id}/_history/{version}`, and `ETag` holds the version as `W/"{version}"`; `Last-Modified` is sent too.
- `Prefer: return=representation` returns the stored resource with its assigned `id` and `meta.versionId`.
- `Prefer: return=OperationOutcome` returns an OperationOutcome without issues.

As on a read, the `return` preference must be the first item of the header. The operations (`$complete`, `$confirm`, `$cancel`, `$reject`, `$validate`, `$pdf`) do not use `Prefer`; each answers HTTP 200 with the output described for it.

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

### Supported resources and interactions

#### QuestionnaireResponse (PET)

Profile: [AHD content](StructureDefinition-ahd-content.html)

A PET names the PET questionnaire with its business version in `questionnaire`, for example `https://fhir.ee/qre/Questionnaire-AHD|1.0.0`. The profile does not fix the version: the service accepts the version that is valid in QRE at the time of the request and rejects any other with `400` `AHD-014`, which names the valid one; `$validate` reports it as an `AHD-014` issue in its HTTP 200 answer. When a new questionnaire version becomes valid in QRE, clients send it from that moment; a pre-filled PET of the earlier version is sent again with the new version before it can be saved or confirmed. Stored PETs of earlier versions stay readable.

The questionnaire, the profiles and this guide are versioned independently. A new questionnaire version needs no profile change and no new release of the service; the questionnaire is published in the questionnaire registry (QRE), not in this guide. A changed profile comes with a new release of the service and at least a new minor version of the guide; a breaking change raises the major version.

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /QuestionnaireResponse/{id}` | Read the current PET version (UC-AHD-052). | Unknown id: `404` `AHD-010`. Another patient's PET: `403` `AHD-037`. A healthcare worker reading a cancelled (`entered-in-error`) PET gets `403` `AHD-037`. A healthcare worker reading a pre-filled PET of a patient whose health record is closed gets `403` `AHD-009`. |
| `GET /QuestionnaireResponse/{id}/_history/{versionId}` | Read a specific PET version (UC-AHD-052). | Both ids are mandatory. Unknown or deleted PET or version: `404` `AHD-010`. The Integrity service reads the stored version, see [Version reads](#version-reads). |
| `POST /QuestionnaireResponse` | Create a pre-filled PET (UC-AHD-050). | `status` must be `in-progress`. The body is validated against its declared profile (`400` with the validation issues), then the patient scope (`AHD-037`), status (`AHD-035`), profile (`AHD-004`, `AHD-005`), questionnaire (`AHD-014`, `AHD-015`), the health record of a healthcare worker's patient (`403` `AHD-086` when closed) and content are checked. Fails with `AHD-011` when the patient or a linked person already has a pre-filled or confirmed PET. A patient whom MPI records as deceased gets `AHD-093` (from the release after 0.1.7). |
| `PUT /QuestionnaireResponse/{id}` | Update a pre-filled PET (UC-AHD-050). | Path id and body `id` must match. Unknown or deleted id: `404` `AHD-010`. Another patient's PET: `403` `AHD-037`. Only a PET whose latest version is `in-progress` can be updated (`AHD-012`); the patient must stay the same person: another patient than the stored one or a person linked to it in MPI gives `AHD-019`. Other checks as on create. See [Patient of a PET](#patient-of-a-pet). A patient whom MPI records as deceased gets `AHD-093` (from the release after 0.1.7). |
| `DELETE /QuestionnaireResponse/{id}` | Delete a pre-filled PET (UC-AHD-051). | A healthcare worker cannot delete a PET of a patient whose health record is closed (`403` `AHD-086`). Only an `in-progress` PET can be deleted (`AHD-033`). HTTP 204. |
| `GET /QuestionnaireResponse` | Search PETs (UC-AHD-052). | `patient` or `_id` is required (`AHD-006`). |
| `POST /QuestionnaireResponse/$complete` | Confirm a new PET (UC-AHD-055). | See [PET confirmation](#pet-confirmation). |
| `POST /QuestionnaireResponse/{id}/$complete` | Confirm an existing PET, or modify a confirmed one (UC-AHD-055). | See [PET confirmation](#pet-confirmation). |
| `GET /QuestionnaireResponse/$pdf` | Render the latest pre-filled or confirmed PET as PDF (UC-AHD-052). | Exactly one of `_id`, `patient` or `patient.identifier`. Returns a `Binary` with `contentType` `application/pdf`, in the `Accept-Language` language. No selector: `AHD-006`; more than one: `AHD-008`; an `_id` not in the form `ahd-{number}`: `AHD-035`. No matching PET: `404` `AHD-010`. Unknown patient: `404` `AHD-036`. A healthcare worker asking for a pre-filled PET of a patient whose health record is closed gets `403` `AHD-009`. `forSigning` (`PAPER` or `DIGITAL`) asks for a printout to sign, see [PET printouts for signing](#pet-printouts-for-signing). |
| `POST /QuestionnaireResponse/$pdf` | The same with the parameters in a `Parameters` body. Only this form takes the unsaved changes of a PET (`questionnaireResponse`). | As `GET /QuestionnaireResponse/$pdf`, with the same roles. See [PET printouts for signing](#pet-printouts-for-signing). |
| `POST /QuestionnaireResponse/$validate` | Validate a PET for confirmation without storing it (UC-AHD-068). | See [PET validation](#pet-validation). |
| `POST /QuestionnaireResponse/{id}/$cancel` | Cancel a confirmed PET (UC-AHD-056). | Unknown id: `404` `AHD-010`. Only a `completed` PET (`AHD-043`). A representative gets `403` `AHD-037`. No input parameters: any parameter is rejected with `AHD-007` before the PET checks; an empty `Parameters` body is accepted. Creates an `entered-in-error` version and returns HTTP 200 with an empty body. In the same transaction a pending invitation linked to the PET is deleted together with its trusted-person record, and a valid trusted person of the PET gets a new version with the status `cancelled`. |

Operations: [PET confirmation](OperationDefinition-ahd-complete.html), [PET cancellation](OperationDefinition-ahd-cancel.html), [PET PDF request](OperationDefinition-ahd-pdf.html) and [PET validation](OperationDefinition-ahd-validate.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `0..1` | MPI id as `123` or `Patient/123`; chained `patient.identifier` is supported. Required when `_id` is absent. An unknown patient is rejected with `404` `AHD-036`. |
| `status` | `0..*` | Comma-separated. A healthcare worker may request `in-progress` and `completed`; the patient and representatives also `entered-in-error`; a trusted person only `completed`. Another value is rejected with `AHD-035`. Without `status`, all values allowed for the caller are searched. |
| `_id` | `0..1` | PET logical id, for example `ahd-123`. Required when `patient` is absent. |
| `_count` | `0..1` | Page size; default 10, maximum 200 (`AHD-035` above it). `_count=0` returns only the total. |
| `_page` | `0..1` | One-based page number. |
| `_summary` | `0..1` | `true` or `false`; `true` omits the answers and the extensions, `ahd-signed-digitally` and the witness reference included, and tags each entry `SUBSETTED`; only the [signature deadline](#signature-deadline) is added. |
| `_sort` | `0..1` | `_lastUpdated` (alias `date`) and `_id`; comma-separated keys; `-` selects descending order. |
| `_revinclude` | `0..1` | Only `Provenance:target`: adds the signature of each returned PET's latest signed version. |
| `_profile` | `0..1` | Optional. One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-content`, the profile of every returned PET. Rules as in the other searches (see [Searches](#searches)), except that a missing `_profile` is allowed. |

QuestionnaireResponse does not support filtering by `_lastUpdated`; it is a sort key only. The format parameters `_format` and `_pretty` are accepted. Any other parameter or modifier, `_include`, `_elements`, `_contained` and `_containedType` included, is rejected with `AHD-007`, except a search parameter that the CapabilityStatement does not declare for the resource, which the framework rejects first (`FEST_024` or `FEST_018`, see [Errors](#errors)); a `_revinclude` value other than `Provenance:target` with `AHD-035`; a second value of a single-value parameter with `AHD-008`. When a healthcare worker searches the PETs of a patient whose health record is closed, pre-filled PETs are left out and the Bundle carries the warning `AHD-009`.

##### PET printouts for signing

`GET /QuestionnaireResponse/$pdf` (or `POST` with a `Parameters` body) takes two more parameters, and the `POST` a third (UC-AHD-052 3.1, 3.2):

| Parameter | Value | PET status | Who | Result |
| --- | --- | --- | --- | --- |
| `forSigning=DIGITAL` | | `in-progress` | the patient | The PDF for the signature container: no pre-filled marker, the digital signing method and the patient as the signer. |
| `forSigning=PAPER` | | `in-progress` | healthcare worker | The PDF to sign by hand: no pre-filled marker, a signature section for the witness of the PET or, without one, the patient. |
| `forSigning=PAPER` and `trusteeIdentifier` | `system\|value` | `in-progress` | physician, dentist, nurse or midwife | As above, with the trusted person's details and signature. |
| `forSigning=PAPER` and `trusteeIdentifier` | `system\|value` | `completed` | physician, dentist, nurse or midwife | The confirmed PET with the patient as the signer, also when it was confirmed on paper; the signature section adds only the trusted person's details and signature. |
| `forSigning=PAPER` and `questionnaireResponse` (`POST` only) | the PET with unsaved changes | `in-progress`, `completed` | healthcare worker who may pre-fill a PET; for a `completed` PET a physician, dentist, nurse or midwife | The PDF to sign by hand made of the unsaved changes, also of a confirmed PET; see [Unsaved changes](#unsaved-changes). |
| `forSigning=DIGITAL` and `questionnaireResponse` (`POST` only) | the PET with unsaved changes | `in-progress`, `completed` | the patient | The PDF for the signature container made of the unsaved changes, also of a confirmed PET; see [Unsaved changes](#unsaved-changes). |

Errors:

- `forSigning` with another value, or a `trusteeIdentifier` not in the form `system|value`: `400` `AHD-035`.
- In a `POST` body, `_id`, `patient`, `patient.identifier`, `forSigning` or `trusteeIdentifier` given as anything but a primitive value (for example `valueIdentifier` or `valueReference`, a resource or parts): `400` `AHD-035`, so a parameter that was sent is never left out.
- `trusteeIdentifier` without `forSigning=PAPER`: `400` `AHD-007`.
- `forSigning=PAPER` from anyone but a healthcare worker: `403` `AHD-037`, before the patient or the PET is looked up.
- `trusteeIdentifier` from a healthcare worker who may not confirm a trusted person (only a physician, dentist, nurse or midwife may): `403` `AHD-037`, before the patient, the PET or the trusted person is looked up.
- `forSigning=DIGITAL` from anyone but the patient, for example a representative or a healthcare worker: `403` `AHD-037`, before the patient or the PET is looked up.
- `forSigning` must match the signing method in the [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html) extension of the printed PET (the stored PET, or the PET in `questionnaireResponse`), with the codes of the confirmation: `forSigning=DIGITAL` on a PET marked `false` gives `400` `AHD-039`, `forSigning=PAPER` on a PET marked `true` `400` `AHD-031`. Without the extension `forSigning` decides. The printout of a confirmed PET for adding a trusted person is not checked, as only the trusted person signs it.
- On a `completed` PET, `forSigning=DIGITAL` without `questionnaireResponse`: `400` `AHD-035`; `forSigning=PAPER` without `trusteeIdentifier`: `400` `AHD-006`.
- A trusted person who does not meet the conditions of UC-AHD-058 gets the same errors as in the trusted-person confirmation and no PDF: unknown `AHD-066`, the patient or a linked person `AHD-041`, death data or no legal capacity `AHD-065`, a minor or an unknown birth date `AHD-067`.

###### Unsaved changes

`questionnaireResponse` carries a pre-filled or confirmed PET that has been saved at least once, with the changes not yet saved and the `id` of the stored PET. The PDF is always the printout to sign, as a changed confirmed PET is signed again, and has no pre-filled marker. With `forSigning=PAPER` it has a signature section for the witness of the given PET or, without one, the patient, and with `trusteeIdentifier` also the trusted person's. With `forSigning=DIGITAL` it is the PDF for the signature container, with the digital signing method and the patient as the signer; the client puts the same unsaved QuestionnaireResponse into the container as JSON. It shows the answers, the patient and the witness of the given PET and the stored PET's id in the footer; the PET itself is not stored. The parameter names the PET, so `_id`, `patient` and `patient.identifier` are not given with it.

The body is validated against the declared profile before the operation (`400` with the validation issues, an unparseable body `FEST_021`). The stored PET is then found and authorized as by `_id`; with `forSigning=PAPER` the changes of a `completed` PET are printed only for a physician, dentist, nurse or midwife (`403` `AHD-037`). The changes are checked as the update of a pre-filled PET checks them, without requiring the mandatory answers: patient scope (`AHD-037`), `status` `in-progress` or `completed` (`AHD-035`), profile (`AHD-004`, `AHD-005`), questionnaire (`AHD-014`, `AHD-015`) and the content rules of the PET, including the witness (see [Witness reference](#witness-reference)); a patient whom MPI records as deceased gets `AHD-093` (from the release after 0.1.7).

Errors after the profile validation of the body and before the PET is looked up:

- `questionnaireResponse` without `forSigning`, or with `_id`, `patient` or `patient.identifier`: `400` `AHD-007`.
- A value that is not a QuestionnaireResponse: `400` `AHD-035`; a second one: `400` `AHD-008`; one without an `id`: `400` `AHD-006`.
- With `forSigning=PAPER` a healthcare worker who may not pre-fill a PET, with `forSigning=DIGITAL` a patient who may not pre-fill their PET: `403` `AHD-037`.

An unknown or deleted PET, a PET that is neither pre-filled nor confirmed, or an `id` that is not a PET id, gives `404` `AHD-010`.

##### PET confirmation

`$complete` takes exactly one of two input parameters (`AHD-075` otherwise; a repeated parameter `AHD-008`, any other parameter `AHD-007`):

- `bundle`: paper signing. A collection Bundle declaring [`ahd-signed-bundle`](StructureDefinition-ahd-signed-bundle.html), with the PET and its signature Provenance; see [Paper signing](#paper-signing).
- `signedBinary`: digital signing. An ASiC-E container declaring [`ahd-signed-binary`](StructureDefinition-ahd-signed-binary.html); see [Digital signing](#digital-signing).

The output is a `Parameters` resource with `questionnaireResponse` and `provenance` references and, for digital signing, `signedBinary`. The type-level call creates a new PET; the instance-level call creates the next version of an existing PET (`404` `AHD-010` for an unknown id). On the instance-level call the PET in the bundle or in the container must carry the `id` of the URL: another `id` or none gives `400` `AHD-091`, checked after the caller's role and, for digital signing, after the container's signature (`AHD-055`). A confirmed PET is modified by confirming it again at the instance level; every confirmation signs a new PET version.

The caller is the patient or a physician. A PET marked as digitally signed is rejected on the paper path, and one not marked so on the digital path, with `AHD-055`; a digitally signed PET that carries the computed signature deadline is rejected with `AHD-085` (see [Signature deadline](#signature-deadline)). Then the following are checked:

- questionnaire (`AHD-014`, `AHD-015`), `status` and `language` (`AHD-035`);
- a physician confirms only while the patient's health record is open (`403` `AHD-086`), also when a confirmed PET is modified;
- the stored PET's status (`AHD-012`);
- counselling decision of the patient and the linked persons: no valid positive decision gives `AHD-013`, a later negative decision `AHD-056`;
- digital signing: the signer must be the PET's patient (`AHD-078`); the signing time must not precede the counselling decision (`AHD-040`);
- paper signing: the signature Provenance (see [Paper signing](#paper-signing)); its signing time must not precede the counselling decision (`AHD-040`) and must not be in the future (`AHD-088`);
- the content rules of the PET, including the witness (see [Witness reference](#witness-reference)); a patient whom MPI records as deceased gets `AHD-093` (from the release after 0.1.7), on both signing paths; and finally the signing method in the [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html) extension (`AHD-030`): a patient author signs digitally (`AHD-039`), a healthcare worker author on paper (`AHD-031`).

The counselling decision is checked again inside the storing transaction, so a concurrent registration or cancellation of a decision gives the same codes.

##### PET validation

`POST /QuestionnaireResponse/$validate` takes the PET as the request body or as the `resource` parameter. A PET with an `id` is validated as the next version of that stored PET, one without an `id` as a new PET. The operation runs the confirmation checks in the same order, including the signing method, but without the signature checks. A healthcare worker author need not match the session's healthcare worker; a patient author must be the session patient.

The response is HTTP 200 with an `OperationOutcome`: one `information` issue when the PET passes, otherwise the error issue of the first failed check of the PET itself with the confirmation's code, for example `AHD-054`, `AHD-035` for an invalid `status` or `language`, `AHD-013`, or `AHD-093` for a patient whom MPI records as deceased (from the release after 0.1.7). A PET that breaks its profile is rejected with `400`. A malformed request (`AHD-006`, `AHD-007`, `AHD-008`, or `AHD-035` when `resource` is not a QuestionnaireResponse), the patient scope (`403` `AHD-037`), a health record closed to the healthcare worker (`403` `AHD-086`, from the release after 0.1.7), an unknown PET (`404` `AHD-010`), a missing questionnaire (`AHD-015`) and system errors keep their own HTTP status.

##### Signature deadline

A read (`GET /QuestionnaireResponse/{id}`) and a search, also with `_summary=true`, return a pre-filled (`in-progress`) PET with the extension [`ahd-signature-deadline`](StructureDefinition-ahd-signature-deadline.html) (`valueDate`) when the PET can still be signed until a known date (UC-AHD-052, UC-AHD-063 rule 1):

- the latest valid counselling decision of the patient or a linked identity is positive, and
- its date is the PET's creation date or later, both dates in Europe/Tallinn time.

The deadline is the decision date plus a configured number of days. The PET can be signed throughout the deadline date; the automatic cleanup deletes the unsigned PET after the Tallinn midnight that ends that date. When no such period is configured, no deadline is returned. A confirmed or cancelled PET, a version read (`_history/{versionId}`), the PDF and the `$validate` answer carry no deadline.

The deadline is computed for each response and never stored. A submitted `ahd-signature-deadline` in the request body (create, update, the `$complete` paper bundle, `$validate`, `$pdf`) is removed before the profile validation, so a PET read from the API can be sent back unchanged. A digitally signed PET must not carry it: the signed content must match the stored PET, so the client removes the extension before building the container, and a container whose PET carries it is rejected with `AHD-085` (see [Digital signing](#digital-signing)).

##### Witness reference

The [`ahd-witness-reference`](StructureDefinition-ahd-witness-reference.html) extension names the PET witness (UC-AHD-055, UC-AHD-068) in one of two forms:

- `identifier` with an Estonian personal code (system `urn:oid:1.3.6.1.4.1.28284.6.2.2.1`; an 11-digit value without a system is read as one). The person must be registered in MPI, otherwise `AHD-027`.
- `RelatedPerson/{witness id}`, a witness id of the same patient or a linked identity, for example `witness-123`. An unknown id gives `AHD-027`, a witness id of another patient `AHD-081`. A reference `RelatedPerson/{MPI Patient id}` is also accepted for the same patient or a linked identity.

The service stores the witness as `RelatedPerson/{witness id}`, one id per patient and witness, linked identities counting as the same patient. The personal code is not stored. The witness's age (`AHD-023`) and legal capacity (`AHD-024`) are read from the witness's primary MPI record. The witness must not be the author (`AHD-025`) or the patient (`AHD-026`), and a witness is allowed only with a healthcare worker author (`AHD-022`). On confirmation, a witness signer (`Provenance.agent.who`) must be the witness, either in the same form or as the same MPI person (`AHD-060`).

##### Patient of a PET

A PET belongs to the patient of its latest version. An update or a confirmation may name another MPI record of the same person, that is a patient linked to the stored patient in MPI; from then on the PET belongs to that patient. Before such a save the service asks MPI again whether the two are still linked (`AHD-019` otherwise) and whether the new patient or a linked person already has another pre-filled or confirmed PET (`AHD-011`). When the persons are later unlinked in MPI, the PET stays with the patient it was last saved for.

#### Observation (counselling decision)

Profile: [AHD counselling result](StructureDefinition-ahd-counseling-result.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `POST /Observation` | Register a counselling decision (UC-AHD-053). | Physician only. The body is validated against its declared profile first (`400` with the validation issues, for example for a missing `effectiveInstant`), then profile (`AHD-004`, `AHD-005`) and the rules below are checked. A session patient must be the decision's patient or linked to it (`AHD-037`). A physician who is the decision's patient, also through a person record linked in MPI, may not register it (`403` `AHD-037`). The decision time must not be in the future (`AHD-042`). The latest valid decision must not be positive (`AHD-044`), and a positive decision must not be earlier than a later negative one (`AHD-077`); when the patient's medical history is closed to the physician, either refusal is `AHD-092`, which names no decision. `status` must be `final` (`AHD-035`); `performer` is a `PractitionerRole` of the session physician in the session organisation (`AHD-037`); an `encounter` is not supported (`AHD-072`); the patient must be an adult (`AHD-016`, unknown age `AHD-017`) and must not be deceased according to MPI (`AHD-093`, from the release after 0.1.7). A negative decision needs a reason; a reason on any decision must have a configured minimum number of letters (`AHD-076`) and must not be longer than the configured free-text limit, by default 1000 characters, every character counted (`AHD-090`). |
| `GET /Observation` | Search counselling decisions (UC-AHD-054). | `patient` is mandatory. Only decisions whose latest version is `final` are returned, the latest decision first. A healthcare worker searching a patient whose health record is closed gets an empty Bundle with the warning `AHD-009`. |
| `POST /Observation/{id}/$cancel` | Cancel a counselling decision (UC-AHD-069). | Physician of the registering organisation only (`403` `AHD-059`). Unknown id: `404` `AHD-047`. A physician who is the decision's patient, also through a linked person record, may not cancel it (`403` `AHD-037`, before the status and link checks). The decision must be `final` (`AHD-057`) and not linked to any PET (`AHD-058`). No input parameters: any parameter is rejected with `AHD-007`, after the decision is found and before the own-decision check; an empty `Parameters` body is accepted. Creates an `entered-in-error` version and returns HTTP 200 with an empty body. |
| `GET /Observation/{id}/_history/{versionId}` | Read a counselling decision version for the Integrity validation. | Integrity service only, see [Version reads](#version-reads). A cancelled decision keeps its `final` version 1; the cancellation is version 2 (`entered-in-error`). Unknown decision or version: `404` `AHD-047`. |

Operation: [Counselling decision cancellation](OperationDefinition-ahd-observation-cancel.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `1..1` | MPI id or chained `patient.identifier`. An unknown patient is rejected with `404` `AHD-036`; `patient=Patient/` without an id with `AHD-035`. |
| `_lastUpdated` | `0..1` | Registration time with prefix `ge` or `gt`, for example `_lastUpdated=ge2026-05-01`. A date without a time starts at midnight Estonian time. |
| `last` | `0..1` | `last=true` returns only the latest valid decision. See [AHD counselling last](SearchParameter-ahd-counseling-last.html). |
| `_profile` | `1..1` | One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result`. Missing: `AHD-006`; any other profile or a comma-separated list: `AHD-035`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | One-based page number. |

The latest decision is the one with the latest `effectiveInstant`; of decisions with the same time, the later registered one. The same rule applies to registration, PET confirmation and search.

`_profile` is the standard FHIR search parameter on `Resource.meta.profile`. It is mandatory, also when the service is called directly; the rules are listed in [Searches](#searches). Through the FIS gateway it also selects the service: FIS serves Observation and RelatedPerson from more than one service and routes these two searches to PET by the profile.

```http
GET /ahd/fhir/Observation?patient=Patient/123&last=true&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result HTTP/1.1
Accept: application/fhir+json
```

#### Task (trusted-person invitation)

Profile: [Trusted-person request Task](StructureDefinition-trustee-request-task.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `POST /Task` | Create a trusted-person invitation (UC-AHD-057). | `status` must be `requested`. `for` names the patient, who must have a confirmed PET (`AHD-062`). The recipient is given by an Estonian personal code in `requestedPerformer.reference.identifier` or `focus.identifier` (`AHD-045` when missing or not in MPI); the profile requires both elements, and when both carry a personal code the codes must be the same (`AHD-035`). The service creates the trusted-person record and returns it in `focus` and `requestedPerformer` (in the response body with `Prefer: return=representation`). `requester` is the patient or a `PractitionerRole` of the session's healthcare worker and organisation (`AHD-037`); a healthcare worker requester must be a physician, dentist, nurse or midwife (`AHD-037`). The recipient must be an adult (`AHD-067`, also for an unknown birth date), must not be the patient (`AHD-041`), must have no death data and must not lack legal capacity (`AHD-065`). Contact details are not checked here but on acceptance. The patient must not already have a trusted person (`AHD-063`) or a pending invitation (`AHD-064`). |
| `GET /Task` | Search invitations (UC-AHD-059). | Required parameters depend on the caller; see below. |
| `DELETE /Task/{id}` | Delete an invitation (UC-AHD-072). | Unknown id: `404` `AHD-070`. Only a `requested` invitation can be deleted (`AHD-068`). HTTP 204. |
| `GET /Task/{id}/_history/{versionId}` | Read an invitation version for the Integrity validation. | Integrity service only, see [Version reads](#version-reads). Unknown or deleted invitation or version: `404` `AHD-070`. |
| `POST /Task/{id}/$complete` | Accept an invitation (UC-AHD-060). | One `signedBinary` parameter (`AHD-074` when missing, `AHD-008` when repeated; any other parameter `AHD-007`) declaring [`ahd-trustee-signed-binary`](StructureDefinition-ahd-trustee-signed-binary.html) (`AHD-004` when missing, `AHD-005` when another); see [Digital signing](#digital-signing). The signer must be the invited person (`AHD-079`). Unknown id, or an invitation that is not pending or not addressed to the caller: `404` `AHD-070`. The signed trusted person must name the invited person and the invitation's patient (`AHD-071`) and, in [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html), the PET the invitation is bound to, as `QuestionnaireResponse/{id}`, optionally with `/_history/{versionId}` (`AHD-089` when missing or another). The recipient must have a phone number or e-mail address in MPI (`AHD-069`), see [Trusted-person contact details](#trusted-person-contact-details). The acceptance sets the status of the trusted person to `completed` and `active` to `true`. |
| `POST /Task/{id}/$reject` | Reject an invitation (UC-AHD-060). | No input parameters: any parameter is rejected with `AHD-007`; an empty `Parameters` body is accepted. Unknown, not pending or addressed to another person: `404` `AHD-070`. |

Operations: [Invitation acceptance](OperationDefinition-ahd-task-complete.html) and [Invitation rejection](OperationDefinition-ahd-task-reject.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `0..1` | MPI id or chained `patient.identifier`. Required for a patient, representative or healthcare worker query when `ahd-questionnaire-response-id` is absent. |
| `status` | `0..*` | `requested`, `completed` or `rejected`; comma-separated. |
| `requestedperformer-reference` | `0..1` | Invitation recipient as `RelatedPerson/{id}` or chained `.identifier`; required when the recipient queries their invitations. |
| `ahd-questionnaire-response-id` | `0..1` | PET id. See [AHD QuestionnaireResponse id](SearchParameter-ahd-questionnaire-response-id.html). |
| `_lastUpdated` | `0..1` | Prefix `ge` or `gt`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | One-based page number. |

The entries are ordered by `meta.lastUpdated`, the oldest first, then by id. In the patient role, a `requestedperformer-reference` that names the session user's own trusted-person record (or that of a linked person), or a `requestedperformer-reference.identifier` with the user's own personal code, is the recipient's own query. Any other well-formed value is a plain filter when `patient` is present, and is refused with `403` `AHD-037` without `patient`; the answer does not reveal whether the referenced record exists. For representatives and healthcare workers the parameter is always a plain filter.

#### RelatedPerson (trusted person)

Profile: [AHD trusted person](StructureDefinition-ahd-trustee.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /RelatedPerson/{id}` | Read a trusted person (UC-AHD-061). | The caller must be entitled to the patient. Unknown id: `404` `AHD-034`. A healthcare worker reads only a valid trusted person (`403` `AHD-037` otherwise). |
| `GET /RelatedPerson/{id}/_history/{versionId}` | Read a trusted-person version for the Integrity validation. | Integrity service only, see [Version reads](#version-reads). The version carries only the data the service stores: no MPI identifiers, name or contacts and no relationship display. Unknown or deleted trusted person or version: `404` `AHD-034`. |
| `GET /RelatedPerson` | Search trusted persons (UC-AHD-061). | Required parameters depend on the caller; see below. |
| `DELETE /RelatedPerson/{id}` | Remove a trusted person (UC-AHD-062). | Only a valid (`completed`) trusted person can be removed; an unknown, deleted, pending or ended one gives `404` `AHD-034`. Allowed for the patient, the trusted person themself and a physician, dentist, nurse or midwife; a representative gets `403` `AHD-037`. When the trusted person was added through an invitation, the invitation is deleted with it. HTTP 204. |
| `POST /RelatedPerson/$confirm` | Confirm a paper-signed trusted person (UC-AHD-058). | Physician, dentist, nurse or midwife. One `bundle` parameter (`AHD-074` when missing, `AHD-008` when repeated; any other parameter `AHD-007`) declaring [`ahd-trustee-signed-bundle`](StructureDefinition-ahd-trustee-signed-bundle.html) (`AHD-004` when missing, `AHD-005` when another), with the RelatedPerson and its signature Provenance; see [Paper signing](#paper-signing). A session patient context that is neither the trusted person's patient nor linked to them gives `AHD-071`. The patient or a linked person must have a confirmed PET (`AHD-062`) and no trusted person or pending invitation (`AHD-063`, `AHD-064`). The trusted person must be known in MPI (`AHD-066`), must not be the patient (`AHD-041`), must be an adult (`AHD-067`, also for an unknown birth date), must have no death data and must not lack legal capacity (`AHD-065`), and must have a phone number or e-mail address in MPI (`AHD-069`), see [Trusted-person contact details](#trusted-person-contact-details). The RelatedPerson must carry the reference to the patient's valid confirmed PET in [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html), in the form `QuestionnaireResponse/ahd-{number}`, optionally with `/_history/{versionId}`; the trusted person is linked to that PET. The profile requires the extension, so a missing reference is a profile violation (HTTP 400); a reference that is an absolute URL or names another PET or resource is rejected with `AHD-089`; the check follows the confirmed PET check (`AHD-062`) and precedes the trusted person and invitation checks (`AHD-063`, `AHD-064`). The submitted [`ahd-trustee-status`](StructureDefinition-ahd-trustee-status.html) must be `completed` (`AHD-035`). The profile requires `active`; the service does not store the submitted value and returns `active` from the status of the trusted person. The service assigns the id of the stored trusted person: the request identifies the RelatedPerson by the `fullUrl` of its Bundle entry, and the Provenance `target` and `agent.who` refer to that `fullUrl`. |

Operation: [Trusted-person confirmation](OperationDefinition-ahd-trustee-confirm.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `0..1` | Patient MPI id or chained `patient.identifier`; required for a patient, representative or healthcare worker search when `ahd-questionnaire-response-id` is absent. |
| `identifier` | `0..1` | Personal code or `RelatedPerson/{id}`; required when a trusted person searches for themself. |
| `active` | `0..1` | `true` (valid, status `completed`) or `false` (any other status). A healthcare worker may query only `active=true` (`AHD-035` otherwise) and gets only valid trusted persons also without `active`. |
| `status` | `0..*` | Status of the trusted person: `requested`, `completed`, `rejected` or `cancelled`; comma-separated, for example `status=requested,completed`. See [AHD trustee status](SearchParameter-ahd-trustee-status.html). Another value: `AHD-035`. A healthcare worker may query only `completed` (`AHD-035` otherwise). Given with `active`, both conditions apply. |
| `ahd-questionnaire-response-id` | `0..1` | PET id. |
| `_revinclude` | `0..1` | Only `Provenance:target`. |
| `_profile` | `1..1` | One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-trustee`; the search returns trusted persons only. Missing: `AHD-006`; any other profile, the witness profile included, or a comma-separated list: `AHD-035`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | One-based page number. |

The entries are ordered by id. In the patient role, an `identifier` that names the session user's own trusted-person record (or that of a linked person) or the user's own personal code is the trusted person's own query. Any other well-formed value is a plain filter when `patient` is present, and is refused with `403` `AHD-037` without `patient`. For representatives and healthcare workers the parameter is always a plain filter.

`_profile` is mandatory, as in the Observation search; the rules are listed in [Searches](#searches). Through the FIS gateway a RelatedPerson search without `_profile` does not fail: another service answers it with an empty Bundle, which looks as if the patient had no trusted persons.

#### RelatedPerson (PET witness)

Profile: [AHD witness](StructureDefinition-ahd-witness.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /RelatedPerson/{witness id}` | Read a PET witness (UC-AHD-085); a witness id has the form `witness-123`. | A healthcare worker: a session patient, when present, must be the witness's patient or linked to it. The patient and representatives: only the witness of their own PET. A pending or valid trusted person: only the witness of their patient's PET. Otherwise `403` `AHD-037`. |

`patient` is the patient of the latest non-deleted PET that names the witness. The [`ahd-witness-identity`](StructureDefinition-ahd-witness-identity.html) extension names the witness's own MPI Patient. The identifiers, name and `active` come from MPI. An unknown witness id gives `404` `AHD-080` only to a healthcare worker without a session patient; every other caller gets `403` `AHD-037`. A version read is not supported.

#### Patient (PET patient)

Profile: [AHD patient for trustee](StructureDefinition-ahd-patient-for-trustee.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /Patient?_id={id}&_profile=…` | Search the patient of a PET by the MPI Patient id (UC-AHD-091). | The same roles, checks and errors as the read; a refusal is the read's error, not an empty Bundle. The searchset holds the read's Patient as its one entry (`total` 1). |
| `GET /Patient/{id}` | Read a PET patient (UC-AHD-091); `id` is the MPI Patient id. Available only when the service is called directly, see below. | A healthcare worker: a session patient, when present, must be the patient or linked to it. The patient and the representatives: only the patient or a linked person. A pending or valid trusted person: only the patient whose trusted person they are, linked persons included. Otherwise `403` `AHD-037`. Then the patient or a linked person must have a PET that is not deleted (pre-filled or confirmed), otherwise `404` `AHD-036`. Only then is the patient read from MPI. |

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `_id` | `1..1` | MPI Patient id. Missing or blank: `AHD-006`; several values: `AHD-008`; not a FHIR id: `AHD-035`. |
| `_profile` | `1..1` | One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee`. Missing: `AHD-006`; any other profile or a comma-separated list: `AHD-035`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | One-based page number. |

The response carries only the id, `meta.versionId` and `meta.lastUpdated` of the MPI Patient, the Estonian personal code and the foreign national identifiers (type `ni`) among the MPI identifiers and the first MPI name; no other MPI identifier (a foreign passport, citizenship card or driving licence included) or element (contacts, address, birth date, links) is returned.

The caller's relation is checked before the PET, so a caller without a relation gets `403` `AHD-037` also for a patient without a PET. An id MPI does not know gives `403` `AHD-037` to a caller without a relation and `404` `AHD-036` to a healthcare worker without a session patient. A patient with a PET whom MPI does not return, or who has neither an Estonian personal code nor a foreign national identifier in MPI, gives `400` `AHD-083`. A version read and history are not supported: `GET /Patient/{id}/_history` and `GET /Patient/{id}/_history/{vid}` are answered with `405` `AHD-087` like any other route that is not in the API, whatever the caller's permissions, before any MPI request. An id or `_id` that is not a FHIR id, such as `_history` in `GET /Patient/_history`, gives `400` `AHD-035` before any MPI request. A successful read is recorded in the patient's data tracker.

The service issues no Patient ids of its own; the Patient is the MPI Patient. The `identifier` search parameter of Patient in the CapabilityStatement exists only to resolve the chained `patient.identifier` searches of the other resources; the Patient search itself rejects it with `AHD-007`. There are no other Patient interactions.

Through the FIS gateway use the search and send `_profile`: FIS routes a Patient search to PET by the profile, while it routes a read by the id to MPI. `_profile` is mandatory in the Patient search also when the service is called directly; the rules are listed in [Searches](#searches).

```http
GET /ahd/fhir/Patient?_id=123&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee HTTP/1.1
Accept: application/fhir+json
```

#### Provenance (signature metadata)

Profiles: [Trusted-person signature Provenance](StructureDefinition-ahd-trustee-signature-provenance.html) and [PET signature Provenance](StructureDefinition-ahd-signature-provenance.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /Provenance` | Search PET or trusted-person signature metadata (UC-AHD-052 and UC-AHD-061). | `target` or `_id` is required (`AHD-006`). Another patient's PET signature: `403` `AHD-037`. |

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `target` | `0..1` | Signed `QuestionnaireResponse/{id}` or `RelatedPerson/{id}`. For trusted-person signatures the chained `target:RelatedPerson.identifier`, `target:RelatedPerson.patient` (also `.identifier`) and `target:RelatedPerson.active` are supported. |
| `_id` | `0..1` | Provenance logical id; required when `target` is absent. Returns the named signature, also one of an earlier PET version. |
| `_include` | `0..*` | `Provenance:entity:Binary` for both target types; `Provenance:target:RelatedPerson` for trusted-person signatures. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | One-based page number. |

Each PET confirmation, re-confirmation included, signs a new PET version with its own signature and signed Binary. A `target=QuestionnaireResponse/{id}` search returns only the signature of the PET's latest signed version, and `_include=Provenance:entity:Binary` only its Binary. When the PET was cancelled, its last signature is returned to the patient and representatives; a healthcare worker sees no signature of an `entered-in-error` PET. A PET signature search follows the PET access rules: another patient's PET is refused with `403` `AHD-037` like a read of it, an unknown PET id returns an empty result.

The entries are ordered by id. In the patient role, a person filter of a trusted-person signature search (`target=RelatedPerson/{id}` or `target:RelatedPerson.identifier`) that names the session user's own record or personal code is the trusted person's own query. Any other well-formed value is a plain filter when `target:RelatedPerson.patient` is present, and is refused with `403` `AHD-037` without it. An `_id` of a trusted-person signature the user may not see returns the same empty result as an unknown one; an `_id` of the signature of another patient's PET is refused with `403` `AHD-037`, as a `target` search of that PET.

#### OperationDefinition (operation contracts)

The service serves its own operation definitions: `ahd-complete`, `ahd-cancel`, `ahd-pdf`, `ahd-validate`, `ahd-task-complete`, `ahd-task-reject`, `ahd-trustee-confirm` and `ahd-observation-cancel`. Both interactions are public, like `GET /metadata`.

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /OperationDefinition` | List the operation definitions. | Optional `_id` (one or more ids); `_count` is not capped here. |
| `GET /OperationDefinition/{id}` | Read one operation definition, for example `ahd-complete`. | Served as version 1; there is no history. |

### Searches

The rules below apply to the Observation, Task, RelatedPerson, Provenance and Patient searches; the PET search has its own control parameters listed above.

- Only `_count`, `_page`, `_format` and `_pretty` are accepted as control parameters. `_sort`, `_summary`, `_elements`, `_contained`, `_containedType` and `_include`/`_revinclude` on a resource that does not list them are rejected with `AHD-007`, as is a paging parameter with a modifier (`_count:x`); an `_include` or `_revinclude` value not listed for the resource is rejected with `AHD-035`.
- A malformed or out-of-range `_count` or `_page` is rejected with `AHD-035`, a second value with `AHD-008`. A missing mandatory parameter gives `AHD-006`.
- In the Observation, RelatedPerson and Patient searches, `_profile` is mandatory, also when the service is called directly: a missing `_profile` is rejected with `AHD-006`. In the PET search it is optional; when given, the same rules apply. A blank or versioned (`url|version`) `_profile`, a comma-separated list (also one that contains the right profile), or another profile than the one the search returns, is rejected with `AHD-035`; a repeated `_profile` with `AHD-008`; a modifier such as `_profile:below` with `FEST_019`. The `_profile` value is checked after the authorization (a modifier is rejected before it), and the search data is queried only after the `_profile` check. The `Accept-Profile` header is not taken into account; use the `_profile` parameter.
- Check order: the parameters that name the searched patient or resource are checked before the authorization: a missing mandatory parameter (`AHD-006`), a disallowed parameter or modifier (`AHD-007`) and the values of `patient`, `patient.identifier` and `_id` (`AHD-008`, `AHD-035`, `AHD-036`). In the PET, Observation and Patient searches the other parameters (`_count`, `_page`, `status`, `_lastUpdated`, `last`, `_profile`, and in the PET search `_sort`, `_summary` and `_revinclude`) are checked after the authorization, so a caller without access to the patient gets the authorization error (`403` `AHD-037`, or `404` `AHD-036` where the authorization requires a known patient or a PET), not a parameter error. In the Task, RelatedPerson and Provenance searches the parameters also select the caller's view (the invitation recipient, the trusted person or the PET signature), so they are checked before the authorization, except the `_profile` of the RelatedPerson search.
- An id in a search reference has the form `ahd-{number}`, as in `_id`. In the Provenance `target`, the Task `requestedperformer-reference` and the `RelatedPerson/{id}` form of the RelatedPerson `identifier`, a reference to a resource of the service (`QuestionnaireResponse`, `RelatedPerson`, `Task`, `Observation`, `Provenance` or `Binary`) or a bare id of another form (for example `ahd123`, `xyz123` or `witness-1`) is rejected with `400` `AHD-035`. This is checked before the caller's view is chosen, so a malformed id is not answered as another person's record (`AHD-037`). A well-formed id that names no record returns an empty result. MPI ids, personal codes and other identifier tokens are not checked for this form.
- A `patient` MPI id that MPI does not know gives `404` `AHD-036`. In the Task, RelatedPerson and Provenance searches, a `patient.identifier` that resolves to no patient returns an empty result.
- `total` is the number of all matches; the searchset carries the `self`, `first`, `last` and, when such a page exists, `previous` and `next` links; with `_count=0` it carries no links. Included resources cover the entries of the returned page only.

### Language and code displays

PET read, search and `$pdf` answer in the `Accept-Language` language. `QuestionnaireResponse.language` is set to it, coded-answer displays are resolved in it, and each question text (`item.text`) is the TERM display of the questionnaire item's code. A question without a code or a TERM display gets the questionnaire text. When the questionnaire cannot be loaded, read and search return the stored texts. Versioned codings keep their stored displays, and `_summary=true` does not resolve displays.

RelatedPerson read and search, and the `_include=Provenance:target:RelatedPerson` entries, carry `relationship.coding.display` in the same language. The display comes from the value set `https://fhir.ee/ValueSet/isiku-seos-patsiendiga`; the stored coding is otherwise returned unchanged. The signer role of a Provenance (`agent.role`) is returned with system and code only.

A translation is missing when TERM has no designation of the code in the requested language; the default-language display TERM returns instead is not used. Then:

- the Estonian display is returned with the warning `AHD-038`. The same applies when the TERM lookup in English or Russian fails;
- `AHD-003` (HTTP 500) is returned when the Estonian display cannot be obtained either, or the Estonian lookup fails;
- for a PET answer with no display in any language, a read and `$pdf` keep an existing stored display, otherwise fail with `TERM-004`. A search leaves that PET out instead and reports `TERM-008` (see below). A relationship code with no Estonian display is returned without a display.

`$pdf` substitutes the Estonian display in the same way but cannot carry warnings.

#### Response warnings

`AHD-038` has severity `warning`, code `informational` and the text "Translation for code {code} is missing; the Estonian text is returned in {id}". `{code}` is `system|code`; `{id}` lists the resources that carry the code, for example `QuestionnaireResponse/{id}` or `RelatedPerson/{id}`. A code is reported once per response.

- Searches (`GET /QuestionnaireResponse`, `GET /RelatedPerson`, `GET /Provenance`, included entries too) return the warnings in the `issues` OperationOutcome of the search Bundle, together with other Bundle warnings such as `AHD-009`, which `GET /Observation` carries in the same way. See the [example](#example-search-warnings).
- Reads by id (`GET /QuestionnaireResponse/{id}`, `GET /QuestionnaireResponse/{id}/_history/{versionId}`, `GET /RelatedPerson/{id}`) return the resource without warnings. With `Prefer: return=OperationOutcome` (the `return` preference must be the first item of the header) the HTTP 200 body is an OperationOutcome instead: its `id` is the id of the read resource, and its issues are the `AHD-038` warnings or one `information` issue with the text `All OK`. That response has no `ETag`, `Last-Modified` or `Content-Location` and carries `Vary: Prefer, Accept-Language`. A client that needs both the resource and its warnings makes two requests. See the [example](#example-read-warnings).

A PET search also reports the error `TERM-008` for each answer code that TERM does not know in Estonian, in any request language. The PETs that carry such a code are left out of the entries, and `_revinclude=Provenance:target` returns no signatures for them. A page can therefore hold fewer entries than `_count`; `total` still counts every match. Any other TERM failure ends the search with `AHD-003`.

### Trusted-person contact details

On `RelatedPerson/$confirm` and on the invitation acceptance (`Task/{id}/$complete`), the service does not use a name, phone number or e-mail address sent in the RelatedPerson and does not store them as separate data; a signed container is stored unchanged, so such data inside it stays there. The name and contacts are read from MPI. When MPI has neither a phone number nor an e-mail address for the trusted person, the request is rejected with `AHD-069`, also when the request carried one. The client stores the contact details in MPI before it sends the request.

### Paper signing

The `bundle` parameter of `$complete` and `$confirm` is a collection Bundle with two entries: the signed resource and its signature Provenance.

- The Bundle declares [`ahd-signed-bundle`](StructureDefinition-ahd-signed-bundle.html) for a PET or [`ahd-trustee-signed-bundle`](StructureDefinition-ahd-trustee-signed-bundle.html) for a trusted person: `AHD-004` when missing, `AHD-005` when another, checked before the PET's existence and the caller's role. The declared profile requires `timestamp` and exactly the two entries below; a missing entry or one that does not conform to its slice is a profile violation (HTTP 400).
- The Provenance declares exactly one profile: `https://fhir.ee/ahd/StructureDefinition/ahd-signature-provenance` for a PET (`AHD-004` when missing) or `ahd-trustee-signature-provenance` for a trusted person.
- The body is validated against the declared profiles before the operation runs. Profile violations, including another declared Provenance profile, are answered with HTTP 400 and the validation issues. The profile requires one `target`, one `agent`, `patient` and `occurred[x]`; `agent.role` is required with one coding from [`ahd-signer-role-vs`](ValueSet-ahd-signer-role-vs.html) (`datasubject` or `legal`); elements excluded by the profile, for example `recorded`, `signature` and `agent.type`, must be absent.
- `target` must reference the signed resource (`AHD-020`). The Provenance patient must be the PET's patient (`AHD-021`) or the trusted person's patient (`AHD-046`).
- `agent.who` must be the permitted signer (`AHD-060`). For a PET without a witness only the patient signs, with the role `datasubject`. For a PET with a witness only the witness named on the PET signs, with `onBehalfOf` the patient (`AHD-061`) and the role `legal`; the patient's signature on such a PET gives `AHD-060`. For a trusted person the trusted person signs.
- `occurredDateTime` is the signing time, set by the client system. The profiles require it, so a missing time is a profile violation (HTTP 400). For a PET a date or a time without a zone offset, or a time before the counselling decision gives `AHD-040`. On both paths a time more than 10 seconds ahead of the server clock gives `AHD-088`, so the client system's clock must be synchronised. The time is checked after the signer. `Bundle.timestamp` is required by the profile but not otherwise used.
- A paper-signed PET carries `ahd-signed-digitally` = `false` and a healthcare worker author; see [PET confirmation](#pet-confirmation).

### Digital signing

Digital PET confirmation and invitation acceptance receive an ASiC-E container in `signedBinary`. The Binary declares [`ahd-signed-binary`](StructureDefinition-ahd-signed-binary.html) for a PET or [`ahd-trustee-signed-binary`](StructureDefinition-ahd-trustee-signed-binary.html) for a trusted person (`AHD-004` when missing, `AHD-005` when another; checked before the PET or invitation is looked up). `Binary.contentType` must be `application/vnd.etsi.asic-e+zip`; the value is fixed by the profile, so another value is a profile violation (HTTP 400). The service verifies the container's signatures through the upTIS signature validation service; an unreachable or failing validation service gives `AHD-003`.

The container is rejected with `AHD-055` when it has no signature, an invalid or unverifiable signature, cannot be read, is larger than 10 MiB, holds more than 100 zip entries, or does not hold exactly the expected resource plus at most one PDF. The data file that is not a PDF is the signed resource (the QuestionnaireResponse or the RelatedPerson). The optional PDF is the rendering the person signed; it is stored with the container and not interpreted.

Every signer must be the person themself: the PET's patient for a PET (`AHD-078`), the invited trusted person for an invitation (`AHD-079`). The signer is the Estonian personal code in the certificate subject `serialNumber` (`PNOEE-{code}`), compared over the person's MPI-linked identities. A co-signature by anyone else, or a certificate without an Estonian personal code, fails the rule. A signature whose certificate has no subject `serialNumber` (an e-seal) is not reported by the validation service and is not checked. A container whose only signatures are such e-seals gives `AHD-003`.

The signed resource must declare its profile (`ahd-content` or `ahd-trustee`; `AHD-004` when missing, `AHD-005` when another) and is validated against it (HTTP 400 with the validation issues). A signed PET must carry `ahd-signed-digitally` = `true` (`AHD-055` otherwise) and `status` `in-progress` or `completed` (`AHD-035` otherwise), and must not carry the computed [`ahd-signature-deadline`](#signature-deadline) (`AHD-085`); the container is not altered, so it is rejected rather than cleaned. A signed trusted person must carry the PET reference of the invitation (`AHD-089` otherwise); the acceptance sets its status to `completed` and `active` to `true`.

The signing time is taken from the signature (the trusted OCSP or timestamp time, otherwise the claimed time) and becomes `occurredDateTime` of the generated Provenance. For a PET it must not precede the counselling decision (`AHD-040`, also when the signature has no time). For an invitation, a signature without a time gets the server time. The verified container is stored in the same transaction as the confirmed resource; when storing it fails, the request fails with `AHD-003` and nothing is confirmed.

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
- Successful create returns HTTP 201 with `Location`; update and read return HTTP 200. Create and update return the stored resource only with `Prefer: return=representation`, see [Create and update responses](#create-and-update-responses). Conditional create is not supported: `POST /QuestionnaireResponse` and `POST /Observation` with an `If-None-Exist` header are rejected with `AHD-007`. Successful delete returns HTTP 204 without a body; successful `$cancel` returns HTTP 200 without a body.
- When the patient named in the request cannot be resolved to an Estonian or foreign personal code in MPI, the request fails with `AHD-083`.
- A `string` or `text` answer must not be longer than the questionnaire item's `maxLength` (`AHD-084`), on create, update, `$complete`, `$validate` and `$pdf` with `questionnaireResponse`. Every character counts, spaces and line breaks included; an item without `maxLength` has no upper limit. The minimum length (`AHD-032`, the `minLength` extension) counts letters only and is checked on `$complete` and `$validate`.
- Question-level PET errors (`AHD-032`, `AHD-048` to `AHD-054`, `AHD-082`, `AHD-084`) carry `issue.expression` with the FHIRPath of the question, for example `QuestionnaireResponse.repeat(item | answer.item).where(linkId='pet-indication')`. A single quote or backslash in a `linkId` is escaped with a backslash. For a missing mandatory answer (`AHD-054`) the item is not in the response, so the client uses the `linkId` in the path.
- A question nested under an answer whose `enableWhen` refers to the parent question is evaluated against that answer only, so a free-text "other" answer belongs to the "other" choice alone: under another answer it gives `AHD-053`, and the "other" choice without it gives `AHD-054` on confirmation and `$validate` when the nested question is mandatory.

### Errors

Invalid input and failed business rules return an `OperationOutcome`. `issue.details.coding.code` is the error code (system `https://ahd.tehik.ee/issue`); clients must evaluate the HTTP status and the code, not the text. Unexpected failures, including failures inside the FHIR framework, return HTTP 500 `AHD-001` without technical detail. A partner-service failure returns `AHD-003` naming the partner service and, when available, the partner's own error code and text; personal codes in identifier parameters of that text are replaced with `[REMOVED]` and the text is cut to 500 characters. `AHD-009` and `AHD-038` also occur as warnings of a successful response, see [Response warnings](#response-warnings).

| Code | HTTP | Meaning |
| --- | --- | --- |
| `AHD-001` | 500 | Internal server error. |
| `AHD-003` | 500 | Partner service request failed. |
| `AHD-004` | 400 | FHIR profile is missing on the resource. |
| `AHD-005` | 400 | FHIR profile is not supported for the resource. |
| `AHD-006` | 400 | Mandatory parameter is missing. |
| `AHD-007` | 400 | Parameter is not allowed. |
| `AHD-008` | 400 | Parameter allows only one value. |
| `AHD-009` | 403 / warning | Patient's health record is closed. In a search Bundle it is a warning. |
| `AHD-010` | 404 | PET not found. |
| `AHD-011` | 400 | A pre-filled or confirmed PET already exists for the patient. |
| `AHD-012` | 400 | PET status does not allow the change. |
| `AHD-013` | 400 | No positive counselling decision. |
| `AHD-014` | 400 | PET references the wrong questionnaire. |
| `AHD-015` | 400 | No valid PET questionnaire. |
| `AHD-016` | 400 | Patient must be an adult. |
| `AHD-017` | 400 | Patient's age is unknown. |
| `AHD-018` | 400 | Patient must have full legal capacity. |
| `AHD-019` | 400 | Patient must not change when the PET is modified; another MPI record of the same person (a linked patient) is allowed. |
| `AHD-020` | 400 | Provenance target reference is not valid. |
| `AHD-021` | 400 | Provenance patient differs from the PET patient. |
| `AHD-022` | 400 | A witness is allowed only with a healthcare worker author. |
| `AHD-023` | 400 | Witness must be an adult. |
| `AHD-024` | 400 | Witness must have full legal capacity. |
| `AHD-025` | 400 | Witness cannot be the PET author. |
| `AHD-026` | 400 | Witness cannot be the PET patient. |
| `AHD-027` | 400 | Witness not found. |
| `AHD-028` | 400 | Patient must have an Estonian personal code. |
| `AHD-029` | 400 | Patient cannot be an unknown person. |
| `AHD-030` | 400 | Signing method is missing on confirmation. |
| `AHD-031` | 400 | A healthcare worker author must not choose digital signing. |
| `AHD-032` | 400 | Answer is shorter than the questionnaire item's `minLength`. |
| `AHD-033` | 400 | PET status does not allow deletion. |
| `AHD-034` | 404 | Trusted person not found. |
| `AHD-035` | 400 | Invalid parameter or element value; the text lists the allowed values. |
| `AHD-036` | 404 | Patient not found in MPI. |
| `AHD-037` | 403 | Authorization error. |
| `AHD-038` | warning | Translation is missing; the Estonian text is returned. |
| `AHD-039` | 400 | A patient author must choose digital signing. |
| `AHD-040` | 400 | Signing time precedes the counselling decision. |
| `AHD-041` | 400 | Patient cannot be their own trusted person. |
| `AHD-042` | 400 | Counselling decision time is in the future. |
| `AHD-043` | 400 | PET status does not allow cancellation. |
| `AHD-044` | 400 | A positive counselling decision already exists. |
| `AHD-045` | 400 | Invitation recipient not found. |
| `AHD-046` | 400 | Signature patient differs from the trusted person's patient. |
| `AHD-047` | 404 | Counselling decision not found. |
| `AHD-048` | 400 | Answer does not match the questionnaire structure. |
| `AHD-049` | 400 | Question does not allow multiple answers. |
| `AHD-050` | 400 | Read-only answer cannot be changed or deleted. |
| `AHD-051` | 400 | Answer does not match the questionnaire value set. |
| `AHD-052` | 400 | Answer does not match the questionnaire value type. |
| `AHD-053` | 400 | `enableWhen` condition of the question is not fulfilled. |
| `AHD-054` | 400 | Mandatory answer is missing. |
| `AHD-055` | 400 | Signature is missing or invalid. |
| `AHD-056` | 400 | The latest counselling decision is not positive. |
| `AHD-057` | 400 | Counselling decision status does not allow cancellation. |
| `AHD-058` | 400 | Counselling decision is linked to a PET. |
| `AHD-059` | 403 | Counselling decision was registered by another organisation. |
| `AHD-060` | 400 | Signer is not a permitted person. |
| `AHD-061` | 400 | `onBehalfOf` reference is missing or invalid. |
| `AHD-062` | 400 | Patient has no confirmed PET. |
| `AHD-063` | 400 | Patient already has a trusted person. |
| `AHD-064` | 400 | A pending invitation already exists. |
| `AHD-065` | 400 | Trusted person does not meet the requirements. |
| `AHD-066` | 400 | Trusted person not found in MPI. |
| `AHD-067` | 400 | Trusted person must be an adult. |
| `AHD-068` | 400 | Invitation status does not allow deletion. |
| `AHD-069` | 400 | Trusted person has no phone number or e-mail address. |
| `AHD-070` | 404 | Invitation not found. |
| `AHD-071` | 400 | Trusted person differs between the invitation and the RelatedPerson. |
| `AHD-072` | 400 | Encounter not found. |
| `AHD-073` | 400 | Trusted-person signature data is missing. |
| `AHD-074` | 400 | Mandatory operation parameter is missing. |
| `AHD-075` | 400 | Exactly one of two operation parameters must be given. |
| `AHD-076` | 400 | Counselling decision reason is missing (negative decision) or too short. |
| `AHD-077` | 400 | A later negative counselling decision exists. |
| `AHD-078` | 400 | Digital signer is not the PET patient. |
| `AHD-079` | 400 | Digital signer is not the trusted person. |
| `AHD-080` | 404 | Witness not found. |
| `AHD-081` | 400 | Witness belongs to another patient. |
| `AHD-082` | 400 | Confirmation statement is not confirmed. |
| `AHD-083` | 400 | Patient cannot be resolved to a personal code in MPI. |
| `AHD-084` | 400 | Text answer is longer than the questionnaire item's `maxLength`. |
| `AHD-085` | 400 | Signed PET carries the computed signature deadline. |
| `AHD-086` | 403 | Patient's health record is closed: a healthcare worker cannot create, update, delete or confirm the PET. |
| `AHD-087` | 405 | The route or interaction is not supported by the API. |
| `AHD-088` | 400 | Paper signing time is in the future (more than 10 seconds ahead of the server clock). |
| `AHD-089` | 400 | The PET reference of the trusted person is missing or does not name the patient's valid confirmed PET (on acceptance, the PET of the invitation). |
| `AHD-090` | 400 | The counselling decision reason is longer than the configured free-text limit. |
| `AHD-091` | 400 | The PET id in the confirmation bundle or container is missing or differs from the id in the URL. |
| `AHD-092` | 400 | A valid counselling decision blocks the new one (`AHD-044` or `AHD-077`), but the caller may not read it: a healthcare worker when the patient's medical history is closed. The text names no decision. |
| `AHD-093` | 400 | Patient is deceased according to MPI (from the release after 0.1.7): a PET cannot be created, updated, confirmed or printed with unsaved changes (`$pdf`), nor a counselling decision registered. `$validate` reports it as an issue in its HTTP 200 answer. |
| `TERM-004` | 500 | A PET answer has no display in any language (read, `$pdf`). |
| `TERM-008` | error in a search Bundle | Answer code not found in TERM; the PET search leaves out the PETs that carry it. |

`TERM-004` and `TERM-008` are codes of the terminology client, not of the PET service catalogue. The service returns them in `issue.details.coding.code` with the same system `https://ahd.tehik.ee/issue`. `TERM-004` is returned in the error OperationOutcome (severity `error`, code `exception`). `TERM-008` is returned only by `GET /QuestionnaireResponse`, in the `issues` OperationOutcome of the HTTP 200 search Bundle (severity `error`, code `not-found`); see [Response warnings](#response-warnings).

The framework codes `FEST_019` (a modifier that the parameter does not support) and `FEST_021` (an unparseable body) are returned with HTTP 400. A search parameter that the CapabilityStatement does not declare for the resource is rejected by the framework before the service's own checks, also with HTTP 400: `FEST_024` when no search parameter of that name exists for the resource, `FEST_018` when it exists but is not declared.

#### Request limit

The requests of one authenticated user are limited in each instance of the service, by default to 100 per second on the protected routes, so with several instances the total limit is that many times higher; the public `metadata` and `OperationDefinition` routes are not limited. A request over the limit is not processed and returns HTTP 429 with `Retry-After` (whole seconds until the limit resets, at least 1) and an `OperationOutcome` with `issue.code` `throttled` and no AHD error code; see the [example](#example-throttled). The client waits for the `Retry-After` time before it repeats the request. FIS passes the 429 and its `Retry-After` header on to the client. Requests without a token are not counted.

### Endpoint-to-example map

| Endpoint | Request example | Success response | Important rule |
| --- | --- | --- | --- |
| `GET /QuestionnaireResponse/{id}` | [Read request](#example-read) | [QuestionnaireResponse](#example-qr-resource) | Current version. |
| `GET /QuestionnaireResponse/{id}/_history/{versionId}` | [Version-read request](#example-vread) | [QuestionnaireResponse](#example-qr-resource) | Both ids are required. |
| `POST /QuestionnaireResponse` | [Create PET](#example-qr-write) | [QuestionnaireResponse](#example-qr-resource) | Creates only an `in-progress` PET. |
| `PUT /QuestionnaireResponse/{id}` | [Update PET](#example-qr-write) | [QuestionnaireResponse](#example-qr-resource) | Path and body ids must match. |
| `DELETE /QuestionnaireResponse/{id}` | [Delete request](#example-delete) | [No-content response](#example-no-content) | Only a pre-filled PET. |
| `GET /QuestionnaireResponse` | [PET search](#example-qr-search) | [Search Bundle](#example-qr-search-result) | Requires `patient` or `_id`. |
| `POST /QuestionnaireResponse/$complete` | [Paper completion](#example-paper-complete) | [Paper completion Parameters](#example-qr-paper-complete-result) | New PET; exactly one `bundle` or `signedBinary`. |
| `POST /QuestionnaireResponse/{id}/$complete` | [Digital completion](#example-digital-complete) | [Digital completion Parameters](#example-qr-digital-complete-result) | Existing PET; exactly one `bundle` or `signedBinary`; the PET carries the `id` of the URL. |
| `GET /QuestionnaireResponse/$pdf` | [PDF request](#example-pdf) | [PDF Binary](#example-pdf-result) | Exactly one of `_id`, `patient` or `patient.identifier`. |
| `POST /QuestionnaireResponse/$pdf` | [PDF request with Parameters](#example-pdf-post) | [PDF Binary](#example-pdf-result) | Only this form takes `questionnaireResponse`. |
| `POST /QuestionnaireResponse/$validate` | [Validate PET](#example-validate) | [Validation result](#example-validate-result) | HTTP 200 also when a content check fails. |
| `POST /QuestionnaireResponse/{id}/$cancel` | [Cancel request](#example-cancel) | [Empty success](#example-empty-success) | No input parameters; any parameter `AHD-007`. |
| `POST /Observation` | [Create decision](#example-observation-write) | [Observation](#example-observation-resource) | Physician only. |
| `GET /Observation` | [Decision search](#example-observation-search) | [Observation Bundle](#example-observation-search-result) | `patient` and `_profile` are mandatory. |
| `POST /Observation/{id}/$cancel` | [Cancel request](#example-cancel) | [Empty success](#example-empty-success) | No input parameters; any parameter `AHD-007`. |
| `POST /Task` | [Create invitation](#example-task-write) | [Task](#example-task-resource) | Patient and the recipient's personal code are required. |
| `GET /Task` | [Invitation search](#example-task-search) | [Task Bundle](#example-task-search-result) | Required parameters depend on the caller. |
| `DELETE /Task/{id}` | [Delete request](#example-delete) | [No-content response](#example-no-content) | Only a `requested` invitation. |
| `POST /Task/{id}/$complete` | [Accept invitation](#example-task-complete) | [Acceptance Parameters](#example-task-complete-result) | Signer must be the recipient; the signed RelatedPerson names the PET of the invitation. |
| `POST /Task/{id}/$reject` | [Reject invitation](#example-task-reject) | [Rejection Parameters](#example-task-reject-result) | No input parameters; any parameter `AHD-007`. |
| `GET /RelatedPerson/{id}` | [Trusted-person read](#example-related-person-read) | [RelatedPerson](#example-related-person-resource) | Caller must be entitled to the patient. |
| `GET /RelatedPerson` | [Trusted-person search](#example-related-person-search) | [RelatedPerson Bundle](#example-related-person-search-result) | `_profile` is mandatory; the other required parameters depend on the caller. |
| `GET /RelatedPerson/{witness id}` | [Witness read](#example-witness-read) | [RelatedPerson](#example-witness-resource) | No version read. |
| `DELETE /RelatedPerson/{id}` | [Delete request](#example-delete) | [No-content response](#example-no-content) | PET and authorization rules apply. |
| `POST /RelatedPerson/$confirm` | [Paper confirmation](#example-related-person-confirm) | [Confirmation Parameters](#example-related-person-confirm-result) | Physician, dentist, nurse or midwife; exactly one `bundle`. |
| `GET /Patient?_id={id}`, `GET /Patient/{id}` | [Patient read](#example-patient-read) | [Patient](#example-patient-resource) | A PET must exist; caller must be entitled to the patient. The search requires `_id` and `_profile` and returns the same Patient as its one entry. |
| `GET /Provenance` | [Provenance search](#example-provenance-search) | [Provenance Bundle](#example-provenance-search-result) | Requires `target` or `_id`. |
| `GET /OperationDefinition` | [Operation definition search](#example-operation-definition-search) | [OperationDefinition Bundle](#example-operation-definition-search-result) | No token required. |
| `GET /OperationDefinition/{id}` | [Operation definition read](#example-operation-definition-read) | [OperationDefinition](#example-operation-definition-resource) | No token required; version 1 only. |
| Any failed request | – | [Error response](#example-operation-outcome) | Evaluate the HTTP status and `issue.details.coding`. |
| Any request over the request limit | – | [Request limit exceeded](#example-throttled) | HTTP 429; wait for `Retry-After`. |

### Request and response examples

The JSON examples are complete FHIR resources that satisfy the mandatory elements of the PET profiles. Answers (`item`) are omitted. Identifiers and headers are illustrative.

The example instances of this guide show the same resources with answers: a [digitally signed PET](QuestionnaireResponse-ahd-questionnaire-response-example.html), a [pre-filled PET with the signature deadline](QuestionnaireResponse-ahd-questionnaire-response-prefilled-example.html), a [paper confirmation request with a witness](Parameters-ahd-complete-paper-request-example.html), a [digital signature Provenance](Provenance-ahd-signature-provenance-example.html), the [counselling decisions](Observation-ahd-counseling-positive-result-example.html), an [invitation](Task-ahd-trustee-request-task-example.html), a [trusted person](RelatedPerson-ahd-trustee-example.html), a [trusted-person paper confirmation request](Parameters-ahd-trustee-confirm-request-example.html) and a [witness](RelatedPerson-witness-example.html).

<a id="example-read"></a>
#### Read and version-read requests

```http
GET /ahd/fhir/QuestionnaireResponse/ahd-123 HTTP/1.1
Accept: application/fhir+json
```

<a id="example-vread"></a>
```http
GET /ahd/fhir/QuestionnaireResponse/ahd-123/_history/2 HTTP/1.1
Accept: application/fhir+json
```

A read with `Prefer: return=OperationOutcome` returns the [response warnings](#response-warnings) instead of the resource:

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
#### Create or update a pre-filled PET

Use `POST /QuestionnaireResponse` without `id` to create. Use `PUT /QuestionnaireResponse/ahd-123` with the matching `id` to update.

```json
{
  "resourceType": "QuestionnaireResponse",
  "id": "ahd-123",
  "meta": {
    "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"]
  },
  "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.0.0",
  "status": "in-progress",
  "subject": { "reference": "Patient/123" },
  "author": { "reference": "Patient/123" },
  "language": "et"
}
```

<a id="example-qr-resource"></a>
Read and version-read return HTTP 200 with the stored resource. Create (HTTP 201) and update (HTTP 200) return it only with `Prefer: return=representation`; without it the body is empty, see [Create and update responses](#create-and-update-responses):

```json
{
  "resourceType": "QuestionnaireResponse",
  "id": "ahd-123",
  "meta": {
    "versionId": "2",
    "lastUpdated": "2026-08-31T10:01:00+03:00",
    "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"]
  },
  "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.0.0",
  "status": "in-progress",
  "subject": { "reference": "Patient/123" },
  "author": { "reference": "Patient/123" },
  "language": "et"
}
```

<a id="example-delete"></a>
#### Delete requests

```http
DELETE /ahd/fhir/QuestionnaireResponse/ahd-123 HTTP/1.1
```

The same request shape applies to `Task/{id}` and `RelatedPerson/{id}`.

<a id="example-no-content"></a>
```http
HTTP/1.1 204 No Content
```

<a id="example-qr-search"></a>
#### Search PETs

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
      "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.0.0",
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

A search with `Accept-Language: en` whose displays were partly returned in Estonian carries the [response warnings](#response-warnings) in `issues`:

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
      "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.0.0",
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
#### Render a PET as PDF

```http
GET /ahd/fhir/QuestionnaireResponse/$pdf?_id=ahd-123 HTTP/1.1
Accept: application/fhir+json
Accept-Language: en
```

<a id="example-pdf-post"></a>
The `POST` form takes the same parameters in a `Parameters` body; see [PET printouts for signing](#pet-printouts-for-signing) for `forSigning`, `trusteeIdentifier` and `questionnaireResponse`:

```json
{
  "resourceType": "Parameters",
  "parameter": [
    { "name": "_id", "valueString": "ahd-123" }
  ]
}
```

<a id="example-pdf-result"></a>
HTTP 200 returns a `Binary` with the PDF in `data` (shortened here):

```json
{
  "resourceType": "Binary",
  "contentType": "application/pdf",
  "data": "JVBERi0xLjcK"
}
```

<a id="example-paper-complete"></a>
#### Confirm a paper-signed PET

`POST /ahd/fhir/QuestionnaireResponse/$complete`. A physician confirms a PET written by a healthcare worker; the patient signs on paper.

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
            "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.0.0",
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
#### Confirm a digitally signed PET

`POST /ahd/fhir/QuestionnaireResponse/ahd-123/$complete`. The example container is structural only: an ASiC-E whose single data file is the digitally signed QuestionnaireResponse, without a verifiable signature, so posting it as-is returns `AHD-055`. A real request needs a container signed with an ID card (or, in a test environment, with a test ID).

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
Paper confirmation returns references to the confirmed PET and its signature Provenance. A type-level confirmation creates a new PET with its own id, version 1; an id in the submitted PET is not used:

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
Digital confirmation also returns the stored ASiC-E Binary reference. An instance-level confirmation creates the next PET version:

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
#### Cancel a PET or a counselling decision

`POST /ahd/fhir/QuestionnaireResponse/ahd-123/$cancel` or `POST /ahd/fhir/Observation/ahd-500/$cancel`.

Both `$cancel` operations take no input parameters and reject any parameter with `AHD-007`. The request may be sent without a body or with an empty `Parameters` resource:

```json
{
  "resourceType": "Parameters"
}
```

<a id="example-empty-success"></a>
The operation returns HTTP 200 with an empty body after creating an `entered-in-error` version of the PET or of the counselling decision.

```http
HTTP/1.1 200 OK
```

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

`POST /ahd/fhir/Task/ahd-321/$complete`. The request has the same form as [digital PET confirmation](#example-digital-complete), but the ASiC-E data file is the accepted RelatedPerson, which names the PET of the invitation in `ahd-questionnaire-response-reference`, and the Binary declares the trusted-person signed-binary profile. As there, the example container is not signed, so posting it as-is returns `AHD-055`:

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

The service serves the same eight operation definitions through [`GET /OperationDefinition`](#operationdefinition-operation-contracts).

Any change to the service `CapabilityStatement`, these conformance resources, endpoint rules or examples must be reflected in this page and republished in the IG.
