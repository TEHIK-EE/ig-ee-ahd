This page lists the resources and interactions of the PET service with their rules. It is part of the [PET FHIR API](api.html) description.

### Supported resources and interactions

#### QuestionnaireResponse (PET)

Profile: [AHD content](StructureDefinition-ahd-content.html)

A PET names the PET questionnaire with its business version in `questionnaire`, for example `https://fhir.ee/qre/Questionnaire-AHD|1.1.0`. The service accepts only the version that is valid in QRE at the time of the request. Any other version gets `400` `AHD-014`, which names the valid version; `$validate` reports it as an `AHD-014` issue in its HTTP 200 answer. When a new questionnaire version becomes valid in QRE, clients must send it from then on. A pre-filled PET of the earlier version must be sent again with the new version before it can be saved or confirmed. Stored PETs of earlier versions stay readable.

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /QuestionnaireResponse/{id}` | Read the current PET version (UC-AHD-052). | Unknown id: `404` `AHD-010`. Another patient's PET: `403` `AHD-037`. A healthcare worker reading a cancelled (`entered-in-error`) PET gets `403` `AHD-037`. A healthcare worker reading a pre-filled PET of a patient with a closed health record gets `403` `AHD-009`. |
| `GET /QuestionnaireResponse/{id}/_history/{versionId}` | Read a specific PET version (UC-AHD-052). | Both ids are mandatory. Unknown or deleted PET or version: `404` `AHD-010`. For the Integrity service, see [Version reads](api.html#version-reads). |
| `POST /QuestionnaireResponse` | Create a pre-filled PET (UC-AHD-050). | `status` must be `in-progress`. The body is first validated against its declared profile (`400` with the validation issues). Then the service checks the patient scope (`AHD-037`), status (`AHD-035`), profile (`AHD-004`, `AHD-005`), questionnaire (`AHD-014`, `AHD-015`), the health record of a healthcare worker's patient (`403` `AHD-086` if closed) and the content. If the patient or a linked person already has a pre-filled or confirmed PET, the request gets `AHD-011`. |
| `PUT /QuestionnaireResponse/{id}` | Update a pre-filled PET (UC-AHD-050). | The path id and the body `id` must match. Unknown or deleted id: `404` `AHD-010`. Another patient's PET: `403` `AHD-037`. Only a PET whose latest version is `in-progress` can be updated (`AHD-012`). The patient must stay the same person: a patient who is neither the stored one nor linked to it in MPI gets `AHD-019`. The other checks are as on create. See [Patient of a PET](#patient-of-a-pet). |
| `DELETE /QuestionnaireResponse/{id}` | Delete a pre-filled PET (UC-AHD-051). | A healthcare worker cannot delete a PET of a patient with a closed health record (`403` `AHD-086`). Only an `in-progress` PET can be deleted (`AHD-033`). HTTP 204. |
| `GET /QuestionnaireResponse` | Search PETs (UC-AHD-052). | `patient` or `_id` is required (`AHD-006`). |
| `POST /QuestionnaireResponse/$complete` | Confirm a new PET (UC-AHD-055). | See [PET confirmation](#pet-confirmation). |
| `POST /QuestionnaireResponse/{id}/$complete` | Confirm an existing PET or modify a confirmed one (UC-AHD-055). | See [PET confirmation](#pet-confirmation). |
| `GET /QuestionnaireResponse/$pdf` | Render the latest pre-filled or confirmed PET as PDF (UC-AHD-052). | Exactly one of `_id`, `patient` or `patient.identifier`. Returns a `Binary` with `contentType` `application/pdf` in the `Accept-Language` language. No selector: `AHD-006`. More than one: `AHD-008`. An `_id` not in the form `ahd-{number}`: `AHD-035`. No matching PET: `404` `AHD-010`. Unknown patient: `404` `AHD-036`. A healthcare worker asking for a pre-filled PET of a patient with a closed health record gets `403` `AHD-009`. `forSigning` (`PAPER` or `DIGITAL`) asks for a printout to sign, see [PET printouts for signing](#pet-printouts-for-signing). |
| `POST /QuestionnaireResponse/$pdf` | The same with the parameters in a `Parameters` body. Only this form accepts the unsaved changes of a PET (`questionnaireResponse`). | As `GET /QuestionnaireResponse/$pdf`, with the same roles. See [PET printouts for signing](#pet-printouts-for-signing). |
| `POST /QuestionnaireResponse/$validate` | Validate a PET for confirmation without storing it (UC-AHD-068). | See [PET validation](#pet-validation). |
| `POST /QuestionnaireResponse/{id}/$cancel` | Cancel a confirmed PET (UC-AHD-056). | Unknown id: `404` `AHD-010`. Only a `completed` PET can be cancelled (`AHD-043`). A representative gets `403` `AHD-037`. The operation has no input parameters: any parameter gets `AHD-007` before the PET checks. An empty `Parameters` body is accepted. The service creates an `entered-in-error` version and returns HTTP 200 without a body. In the same transaction, a pending invitation linked to the PET is deleted with its trusted-person record, and a valid trusted person of the PET gets a new version with the status `cancelled`. |

Operations: [PET confirmation](OperationDefinition-ahd-complete.html), [PET cancellation](OperationDefinition-ahd-cancel.html), [PET PDF request](OperationDefinition-ahd-pdf.html) and [PET validation](OperationDefinition-ahd-validate.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `0..1` | MPI id as `123` or `Patient/123`; chained `patient.identifier` is supported. Required if `_id` is absent. An unknown patient gets `404` `AHD-036`. |
| `status` | `0..*` | Comma-separated. A healthcare worker may request `in-progress` and `completed`, the patient and representatives also `entered-in-error`, and a trusted person only `completed`. Another value gets `AHD-035`. Without `status`, all values allowed for the caller are searched. |
| `_id` | `0..1` | PET logical id, for example `ahd-123`. Required if `patient` is absent. |
| `_count` | `0..1` | Page size; default 10, maximum 200 (`AHD-035` above it). `_count=0` returns only the total. |
| `_page` | `0..1` | Page number, starting from 1. |
| `_summary` | `0..1` | `true` or `false`. `true` omits the answers and the extensions, including `ahd-signed-digitally` and the witness reference, and tags each entry `SUBSETTED`. Only the [signature deadline](#signature-deadline) is added. |
| `_sort` | `0..1` | `_lastUpdated` (alias `date`) and `_id`; comma-separated keys; `-` for descending order. |
| `_revinclude` | `0..1` | Only `Provenance:target`: adds the signature of each returned PET's latest signed version. |
| `_profile` | `0..1` | Optional. One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-content`. The rules are as in the other searches (see [Searches](api-rules.html#searches)), except that `_profile` may be omitted. |

`_lastUpdated` is a sort key only; QuestionnaireResponse cannot be filtered by it. The format parameters `_format` and `_pretty` are accepted. Any other parameter or modifier gets `AHD-007`, including `_include`, `_elements`, `_contained` and `_containedType`. A search parameter that the CapabilityStatement does not declare for the resource is rejected first by the framework (`FEST_024` or `FEST_018`, see [Errors](api-errors.html#errors)). A `_revinclude` value other than `Provenance:target` gets `AHD-035`. A second value of a single-value parameter gets `AHD-008`. If a healthcare worker searches the PETs of a patient with a closed health record, pre-filled PETs are left out and the Bundle carries the warning `AHD-009`.

##### PET printouts for signing

`GET /QuestionnaireResponse/$pdf` (or `POST` with a `Parameters` body) takes two more parameters, and the `POST` form a third (UC-AHD-052 3.1, 3.2):

| Parameter | Value | PET status | Who | Result |
| --- | --- | --- | --- | --- |
| `forSigning=DIGITAL` | | `in-progress` | the patient | The PDF for the signature container: no pre-filled marker, the digital signing method and the patient as the signer. |
| `forSigning=PAPER` | | `in-progress` | healthcare worker | The PDF to sign by hand: no pre-filled marker, a signature section for the PET's witness or, without one, the patient. |
| `forSigning=PAPER` and `trusteeIdentifier` | `system\|value` | `in-progress` | physician, dentist, nurse or midwife | As above, plus the trusted person's details and signature. |
| `forSigning=PAPER` and `trusteeIdentifier` | `system\|value` | `completed` | physician, dentist, nurse or midwife | The confirmed PET with the patient as the signer, also if it was confirmed on paper. The signature section adds only the trusted person's details and signature. |
| `forSigning=PAPER` and `questionnaireResponse` (`POST` only) | the PET with unsaved changes | `in-progress`, `completed` | a healthcare worker who may pre-fill a PET; for a `completed` PET a physician, dentist, nurse or midwife | The PDF to sign by hand, made of the unsaved changes; see [Unsaved changes](#unsaved-changes). |
| `forSigning=DIGITAL` and `questionnaireResponse` (`POST` only) | the PET with unsaved changes | `in-progress`, `completed` | the patient | The PDF for the signature container, made of the unsaved changes; see [Unsaved changes](#unsaved-changes). |

Errors:

- `forSigning` with another value, or a `trusteeIdentifier` not in the form `system|value`: `400` `AHD-035`.
- In a `POST` body, `_id`, `patient`, `patient.identifier`, `forSigning` or `trusteeIdentifier` given as anything but a primitive value, for example `valueIdentifier`, `valueReference`, a resource or parts: `400` `AHD-035`.
- `trusteeIdentifier` without `forSigning=PAPER`: `400` `AHD-007`.
- `forSigning=PAPER` from anyone but a healthcare worker: `403` `AHD-037`.
- `trusteeIdentifier` from a healthcare worker who may not confirm a trusted person (only a physician, dentist, nurse or midwife may): `403` `AHD-037`.
- `forSigning=DIGITAL` from anyone but the patient, for example a representative or a healthcare worker: `403` `AHD-037`.
- `forSigning` must match the signing method in the [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html) extension of the printed PET. `forSigning=DIGITAL` on a PET marked `false` gets `400` `AHD-039`. `forSigning=PAPER` on a PET marked `true` gets `400` `AHD-031`. Without the extension, `forSigning` decides. The printout of a confirmed PET for adding a trusted person is not checked.
- On a `completed` PET, `forSigning=DIGITAL` without `questionnaireResponse` gets `400` `AHD-035`, and `forSigning=PAPER` without `trusteeIdentifier` gets `400` `AHD-006`.
- A trusted person who does not meet the conditions of UC-AHD-058 gets the same errors as in the trusted-person confirmation, and no PDF is returned. An unknown person gets `AHD-066`. The patient or a linked person gets `AHD-041`. A person with death data or without legal capacity gets `AHD-065`. A minor or a person with an unknown birth date gets `AHD-067`.

###### Unsaved changes

`questionnaireResponse` carries a pre-filled or confirmed PET that has been saved at least once, with the unsaved changes and the `id` of the stored PET. The PDF is always the printout to sign, because a changed confirmed PET is signed again, and has no pre-filled marker. With `forSigning=PAPER`, it has a signature section for the witness of the given PET or, without one, the patient; with `trusteeIdentifier`, also for the trusted person. With `forSigning=DIGITAL`, it is the PDF for the signature container, with the digital signing method and the patient as the signer. The client puts the same unsaved QuestionnaireResponse into the container as JSON. The PDF shows the answers, the patient and the witness of the given PET, and the stored PET's id in the footer. The PET itself is not stored. The parameter names the PET, so `_id`, `patient` and `patient.identifier` are not given with it.

The body is validated against the declared profile before the operation (`400` with the validation issues; an unparseable body gets `FEST_021`). The stored PET is then found and authorized as with `_id`. With `forSigning=PAPER`, the changes of a `completed` PET are printed only for a physician, dentist, nurse or midwife (`403` `AHD-037`). The changes are checked as on the update of a pre-filled PET, but the mandatory answers are not required. The checks cover the patient scope (`AHD-037`), `status` `in-progress` or `completed` (`AHD-035`), the profile (`AHD-004`, `AHD-005`), the questionnaire (`AHD-014`, `AHD-015`) and the content rules of the PET, including the witness (see [Witness reference](#witness-reference)).

Errors after the profile validation of the body and before the PET is looked up:

- `questionnaireResponse` without `forSigning`, or with `_id`, `patient` or `patient.identifier`: `400` `AHD-007`.
- A value that is not a QuestionnaireResponse: `400` `AHD-035`. A second value: `400` `AHD-008`. A value without an `id`: `400` `AHD-006`.
- With `forSigning=PAPER`, a healthcare worker who may not pre-fill a PET gets `403` `AHD-037`. With `forSigning=DIGITAL`, a patient who may not pre-fill their PET gets the same.

An unknown or deleted PET, a PET that is neither pre-filled nor confirmed, or an `id` that is not a PET id, gets `404` `AHD-010`.

##### PET confirmation

`$complete` takes exactly one of two input parameters. Otherwise the request gets `AHD-075`; a repeated parameter gets `AHD-008` and any other parameter `AHD-007`.

- `bundle`: paper signing. A collection Bundle declaring [`ahd-signed-bundle`](StructureDefinition-ahd-signed-bundle.html), with the PET and its signature Provenance; see [Paper signing](api-rules.html#paper-signing).
- `signedBinary`: digital signing. An ASiC-E container declaring [`ahd-signed-binary`](StructureDefinition-ahd-signed-binary.html); see [Digital signing](api-rules.html#digital-signing).

The output is a `Parameters` resource with the `questionnaireResponse` and `provenance` references and, for digital signing, `signedBinary`. The type-level call creates a new PET. The instance-level call creates the next version of an existing PET (`404` `AHD-010` for an unknown id). On the instance-level call, the PET in the bundle or container must carry the `id` of the URL; another `id` or none gets `400` `AHD-091`. A confirmed PET is modified by confirming it again at the instance level. Every confirmation signs a new PET version.

The caller is the patient or a physician. A PET marked as digitally signed gets `AHD-055` on the paper path, and so does an unmarked PET on the digital path. A digitally signed PET that carries the computed signature deadline gets `AHD-085` (see [Signature deadline](#signature-deadline)). The service then checks, in this order:

- the questionnaire (`AHD-014`, `AHD-015`), `status` and `language` (`AHD-035`);
- a physician confirms only while the patient's health record is open (`403` `AHD-086`), also when modifying a confirmed PET;
- the stored PET's status (`AHD-012`);
- the counselling decision of the patient and the linked persons: without a valid positive decision the request gets `AHD-013`, and with a later negative decision `AHD-056`;
- digital signing: the signer must be the PET's patient (`AHD-078`), and the signing time must not precede the counselling decision (`AHD-040`);
- paper signing: the signature Provenance (see [Paper signing](api-rules.html#paper-signing)); the signing time must not precede the counselling decision (`AHD-040`) or be in the future (`AHD-088`);
- the content rules of the PET, including the witness (see [Witness reference](#witness-reference)); finally the signing method in the [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html) extension (`AHD-030`): a patient author signs digitally (`AHD-039`), a healthcare worker author on paper (`AHD-031`).

##### PET validation

`POST /QuestionnaireResponse/$validate` takes the PET as the request body or as the `resource` parameter. A PET with an `id` is validated as the next version of that stored PET, and one without an `id` as a new PET. The operation runs the confirmation checks in the same order, including the signing method, but without the signature checks. A healthcare worker author need not be the session's healthcare worker; a patient author must be the session patient.

The response is HTTP 200 with an `OperationOutcome`. If the PET passes, it holds one `information` issue. Otherwise it holds the error of the first failed check of the PET with the confirmation's code, for example `AHD-054`, `AHD-035` for an invalid `status` or `language`, or `AHD-013`. A PET that breaks its profile gets `400`. These errors keep their own HTTP status: a malformed request (`AHD-006`, `AHD-007`, `AHD-008`, or `AHD-035` if `resource` is not a QuestionnaireResponse), the patient scope (`403` `AHD-037`), an unknown PET (`404` `AHD-010`), a missing questionnaire (`AHD-015`) and system errors.

##### Signature deadline

A read (`GET /QuestionnaireResponse/{id}`) and a search, also with `_summary=true`, return a pre-filled (`in-progress`) PET with the extension [`ahd-signature-deadline`](StructureDefinition-ahd-signature-deadline.html) (`valueDate`) if the PET can be signed until a known date (UC-AHD-052, UC-AHD-063 rule 1):

- the latest valid counselling decision of the patient or a linked identity is positive, and
- its date is the PET's creation date or later, both in Europe/Tallinn time.

The deadline is the decision date plus a configured number of days. The PET can be signed until the end of that date; the unsigned PET is deleted after the following Tallinn midnight. If no period is configured, no deadline is returned. A confirmed or cancelled PET, a version read (`_history/{versionId}`), the PDF and the `$validate` answer carry no deadline.

The deadline is computed for each response and never stored. If a request body contains `ahd-signature-deadline` (create, update, the `$complete` paper bundle, `$validate`, `$pdf`), it is removed before the profile validation, so a PET read from the API can be sent back unchanged. A digitally signed PET must not carry it, because the signed content must match the stored PET. The client removes the extension before building the container. A container whose PET carries it gets `AHD-085` (see [Digital signing](api-rules.html#digital-signing)).

##### Witness reference

The [`ahd-witness-reference`](StructureDefinition-ahd-witness-reference.html) extension names the PET witness (UC-AHD-055, UC-AHD-068) in one of two forms:

- `identifier` with an Estonian personal code (system `urn:oid:1.3.6.1.4.1.28284.6.2.2.1`; an 11-digit value without a system counts as one). The person must be registered in MPI, otherwise the request gets `AHD-027`.
- `RelatedPerson/{witness id}`, a witness id of the same patient or a linked identity, for example `witness-123`. An unknown id gets `AHD-027`, and a witness id of another patient `AHD-081`. `RelatedPerson/{MPI Patient id}` is also accepted for the same patient or a linked identity.

The service stores the witness as `RelatedPerson/{witness id}`, one id per patient and witness; linked identities count as the same patient. The personal code is not stored. The witness's age (`AHD-023`) and legal capacity (`AHD-024`) come from the witness's primary MPI record. The witness must not be the author (`AHD-025`) or the patient (`AHD-026`). A witness is allowed only with a healthcare worker author (`AHD-022`). On confirmation, a witness signer (`Provenance.agent.who`) must be the witness, in the same form or as the same MPI person (`AHD-060`).

##### Patient of a PET

A PET belongs to the patient of its latest version. An update or a confirmation may name another MPI record of the same person, that is, a patient linked to the stored patient in MPI; the PET then belongs to that patient. Before such a save, the service checks in MPI that the two are still linked (`AHD-019` otherwise) and that neither the new patient nor a linked person has another pre-filled or confirmed PET (`AHD-011`). If the persons are later unlinked in MPI, the PET stays with the patient it was last saved for.

#### Observation (counselling decision)

Profile: [AHD counselling result](StructureDefinition-ahd-counseling-result.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `POST /Observation` | Register a counselling decision (UC-AHD-053). | Physician only. The body is first validated against its declared profile (`400` with the validation issues, for example for a missing `effectiveInstant`). Then the profile (`AHD-004`, `AHD-005`) and the rules below are checked. A session patient must be the decision's patient or linked to it (`AHD-037`). A physician who is the decision's patient, also through a linked person record, may not register it (`403` `AHD-037`). The decision time must not be in the future (`AHD-042`). The latest valid decision must not be positive (`AHD-044`). A positive decision must not be earlier than a later negative one (`AHD-077`). If the patient's medical history is closed to the physician, both refusals are `AHD-092`, which names no decision. `status` must be `final` (`AHD-035`). `performer` must be a `PractitionerRole` of the session physician in the session organisation (`AHD-037`). An `encounter` is not supported (`AHD-072`). The patient must be an adult (`AHD-016`; unknown age `AHD-017`). A negative decision needs a reason. A reason on any decision must have the configured minimum number of letters (`AHD-076`) and must not exceed the configured free-text limit, by default 1000 characters (`AHD-090`). |
| `GET /Observation` | Search counselling decisions (UC-AHD-054). | `patient` is mandatory. Only decisions whose latest version is `final` are returned, the latest first. If a healthcare worker searches a patient with a closed health record, the answer is an empty Bundle with the warning `AHD-009`. |
| `POST /Observation/{id}/$cancel` | Cancel a counselling decision (UC-AHD-069). | Only a physician of the registering organisation (`403` `AHD-059`). Unknown id: `404` `AHD-047`. A physician who is the decision's patient, also through a linked person record, may not cancel it (`403` `AHD-037`). The decision must be `final` (`AHD-057`) and not linked to any PET (`AHD-058`). The operation has no input parameters: any parameter gets `AHD-007`. An empty `Parameters` body is accepted. The service creates an `entered-in-error` version and returns HTTP 200 without a body. |
| `GET /Observation/{id}/_history/{versionId}` | Read a counselling decision version for the Integrity validation. | Integrity service only, see [Version reads](api.html#version-reads). A cancelled decision keeps its `final` version 1; the cancellation is version 2 (`entered-in-error`). Unknown decision or version: `404` `AHD-047`. |

Operation: [Counselling decision cancellation](OperationDefinition-ahd-observation-cancel.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `1..1` | MPI id or chained `patient.identifier`. An unknown patient gets `404` `AHD-036`; `patient=Patient/` without an id gets `AHD-035`. |
| `_lastUpdated` | `0..1` | Registration time with the prefix `ge` or `gt`, for example `_lastUpdated=ge2026-05-01`. A date without a time starts at midnight Estonian time. |
| `last` | `0..1` | `last=true` returns only the latest valid decision. See [AHD counselling last](SearchParameter-ahd-counseling-last.html). |
| `_profile` | `1..1` | One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result`. Missing: `AHD-006`. Any other profile or a comma-separated list: `AHD-035`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | Page number, starting from 1. |

The latest decision is the one with the latest `effectiveInstant`; of decisions with the same time, the one registered later. The same rule applies to registration, PET confirmation and search.

`_profile` is the standard FHIR search parameter on `Resource.meta.profile`. It is mandatory, also when the service is called directly; see [Searches](api-rules.html#searches).

```http
GET /ahd/fhir/Observation?patient=Patient/123&last=true&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result HTTP/1.1
Accept: application/fhir+json
```

#### Task (trusted-person invitation)

Profile: [Trusted-person request Task](StructureDefinition-trustee-request-task.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `POST /Task` | Create a trusted-person invitation (UC-AHD-057). | `status` must be `requested`. `for` names the patient, who must have a confirmed PET (`AHD-062`). The recipient is given by an Estonian personal code in `requestedPerformer.reference.identifier` or `focus.identifier`; a missing code, or one not in MPI, gets `AHD-045`. The profile requires both elements. If both carry a personal code, the codes must be the same (`AHD-035`). The service creates the trusted-person record and returns it in `focus` and `requestedPerformer` (in the body with `Prefer: return=representation`). `requester` is the patient or a `PractitionerRole` of the session's healthcare worker and organisation (`AHD-037`). A healthcare worker requester must be a physician, dentist, nurse or midwife (`AHD-037`). The recipient must be an adult (`AHD-067`, also for an unknown birth date) and must not be the patient (`AHD-041`). The recipient must have no death data and must have legal capacity (`AHD-065`). Contact details are checked on acceptance, not here. The patient must not already have a trusted person (`AHD-063`) or a pending invitation (`AHD-064`). |
| `GET /Task` | Search invitations (UC-AHD-059). | The required parameters depend on the caller; see below. |
| `DELETE /Task/{id}` | Delete an invitation (UC-AHD-072). | Unknown id: `404` `AHD-070`. Only a `requested` invitation can be deleted (`AHD-068`). HTTP 204. |
| `GET /Task/{id}/_history/{versionId}` | Read an invitation version for the Integrity validation. | Integrity service only, see [Version reads](api.html#version-reads). Unknown or deleted invitation or version: `404` `AHD-070`. |
| `POST /Task/{id}/$complete` | Accept an invitation (UC-AHD-060). | One `signedBinary` parameter: missing `AHD-074`, repeated `AHD-008`, any other parameter `AHD-007`. It declares [`ahd-trustee-signed-binary`](StructureDefinition-ahd-trustee-signed-binary.html): missing `AHD-004`, another `AHD-005`; see [Digital signing](api-rules.html#digital-signing). The signer must be the invited person (`AHD-079`). An unknown id, or an invitation that is not pending or not addressed to the caller, gets `404` `AHD-070`. The signed trusted person must name the invited person and the invitation's patient (`AHD-071`). In [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html) it must name the PET of the invitation as `QuestionnaireResponse/{id}`, optionally with `/_history/{versionId}` (`AHD-089` if missing or another). The recipient must have a phone number or e-mail address in MPI (`AHD-069`), see [Trusted-person contact details](api-rules.html#trusted-person-contact-details). The acceptance sets the trusted person's status to `completed` and `active` to `true`. |
| `POST /Task/{id}/$reject` | Reject an invitation (UC-AHD-060). | The operation has no input parameters: any parameter gets `AHD-007`. An empty `Parameters` body is accepted. An unknown invitation, one that is not pending, or one addressed to another person gets `404` `AHD-070`. |

Operations: [Invitation acceptance](OperationDefinition-ahd-task-complete.html) and [Invitation rejection](OperationDefinition-ahd-task-reject.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `0..1` | MPI id or chained `patient.identifier`. Required for a patient, representative or healthcare worker if `ahd-questionnaire-response-id` is absent. |
| `status` | `0..*` | `requested`, `completed` or `rejected`; comma-separated. |
| `requestedperformer-reference` | `0..1` | The recipient as `RelatedPerson/{id}` or chained `.identifier`. Required when the recipient queries their own invitations. |
| `ahd-questionnaire-response-id` | `0..1` | PET id. See [AHD QuestionnaireResponse id](SearchParameter-ahd-questionnaire-response-id.html). |
| `_lastUpdated` | `0..1` | Prefix `ge` or `gt`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | Page number, starting from 1. |

The entries are ordered by `meta.lastUpdated`, oldest first, then by id. In the patient role, the recipient's own query is a `requestedperformer-reference` that names the user's own trusted-person record (or that of a linked person), or a `requestedperformer-reference.identifier` with the user's own personal code. Any other well-formed value is a plain filter if `patient` is present; without `patient` it gets `403` `AHD-037`. The answer does not reveal whether the referenced record exists. For representatives and healthcare workers, the parameter is always a plain filter.

#### RelatedPerson (trusted person)

Profile: [AHD trusted person](StructureDefinition-ahd-trustee.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /RelatedPerson/{id}` | Read a trusted person (UC-AHD-061). | The caller must be entitled to the patient. Unknown id: `404` `AHD-034`. A healthcare worker reads only a valid trusted person (`403` `AHD-037` otherwise). |
| `GET /RelatedPerson/{id}/_history/{versionId}` | Read a trusted-person version for the Integrity validation. | Integrity service only, see [Version reads](api.html#version-reads). The version has no MPI identifiers, name, contacts or relationship display. Unknown or deleted trusted person or version: `404` `AHD-034`. |
| `GET /RelatedPerson` | Search trusted persons (UC-AHD-061). | The required parameters depend on the caller; see below. |
| `DELETE /RelatedPerson/{id}` | Remove a trusted person (UC-AHD-062). | Only a valid (`completed`) trusted person can be removed. An unknown, deleted, pending or ended one gets `404` `AHD-034`. Allowed for the patient, the trusted person themself and a physician, dentist, nurse or midwife. A representative gets `403` `AHD-037`. If the trusted person was added through an invitation, the invitation is deleted too. HTTP 204. |
| `POST /RelatedPerson/$confirm` | Confirm a paper-signed trusted person (UC-AHD-058). | Physician, dentist, nurse or midwife. One `bundle` parameter: missing `AHD-074`, repeated `AHD-008`, any other parameter `AHD-007`. It declares [`ahd-trustee-signed-bundle`](StructureDefinition-ahd-trustee-signed-bundle.html) (missing `AHD-004`, another `AHD-005`) and holds the RelatedPerson and its signature Provenance; see [Paper signing](api-rules.html#paper-signing). A session patient context that is neither the trusted person's patient nor linked to them gets `AHD-071`. The patient or a linked person must have a confirmed PET (`AHD-062`) and no trusted person or pending invitation (`AHD-063`, `AHD-064`). The trusted person must be known in MPI (`AHD-066`) and must not be the patient (`AHD-041`). The trusted person must be an adult (`AHD-067`, also for an unknown birth date), must have no death data and must have legal capacity (`AHD-065`). The trusted person must have a phone number or e-mail address in MPI (`AHD-069`), see [Trusted-person contact details](api-rules.html#trusted-person-contact-details). The RelatedPerson must reference the patient's valid confirmed PET in [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html), as `QuestionnaireResponse/ahd-{number}`, optionally with `/_history/{versionId}`. The trusted person is linked to that PET. The profile requires the extension, so a missing reference is a profile violation (HTTP 400). An absolute URL, or a reference to another PET or resource, gets `AHD-089`. This check follows the confirmed PET check (`AHD-062`) and precedes the trusted person and invitation checks (`AHD-063`, `AHD-064`). The submitted [`ahd-trustee-status`](StructureDefinition-ahd-trustee-status.html) must be `completed` (`AHD-035`). The profile requires `active`; the service ignores the submitted value and returns `active` from the trusted person's status. The service assigns the id of the stored trusted person. The request identifies the RelatedPerson by the `fullUrl` of its Bundle entry, and the Provenance `target` and `agent.who` refer to that `fullUrl`. |

Operation: [Trusted-person confirmation](OperationDefinition-ahd-trustee-confirm.html).

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `patient` | `0..1` | Patient MPI id or chained `patient.identifier`. Required for a patient, representative or healthcare worker if `ahd-questionnaire-response-id` is absent. |
| `identifier` | `0..1` | Personal code or `RelatedPerson/{id}`. Required when a trusted person searches for themself. |
| `active` | `0..1` | `true` (valid, status `completed`) or `false` (any other status). A healthcare worker may query only `active=true` (`AHD-035` otherwise) and gets only valid trusted persons, also without `active`. |
| `status` | `0..*` | Status of the trusted person: `requested`, `completed`, `rejected` or `cancelled`; comma-separated, for example `status=requested,completed`. See [AHD trustee status](SearchParameter-ahd-trustee-status.html). Another value gets `AHD-035`. A healthcare worker may query only `completed` (`AHD-035` otherwise). With `active`, both conditions apply. |
| `ahd-questionnaire-response-id` | `0..1` | PET id. |
| `_revinclude` | `0..1` | Only `Provenance:target`. |
| `_profile` | `1..1` | One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-trustee`. The search returns trusted persons only. Missing: `AHD-006`. Any other profile, including the witness profile, or a comma-separated list: `AHD-035`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | Page number, starting from 1. |

The entries are ordered by id. In the patient role, the trusted person's own query is an `identifier` that names the user's own trusted-person record (or that of a linked person) or the user's own personal code. Any other well-formed value is a plain filter if `patient` is present; without `patient` it gets `403` `AHD-037`. For representatives and healthcare workers, the parameter is always a plain filter.

`_profile` is mandatory, as in the Observation search; see [Searches](api-rules.html#searches). Through the FIS gateway, a RelatedPerson search without `_profile` does not fail: another service answers with an empty Bundle, which looks as if the patient had no trusted persons.

#### RelatedPerson (PET witness)

Profile: [AHD witness](StructureDefinition-ahd-witness.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /RelatedPerson/{witness id}` | Read a PET witness (UC-AHD-085); a witness id has the form `witness-123`. | A healthcare worker: a session patient, if present, must be the witness's patient or linked to it. The patient and representatives: only the witness of their own PET. A pending or valid trusted person: only the witness of their patient's PET. Otherwise `403` `AHD-037`. |

`patient` is the patient of the latest non-deleted PET that names the witness. The [`ahd-witness-identity`](StructureDefinition-ahd-witness-identity.html) extension names the witness's own MPI Patient. The identifiers, name and `active` come from MPI. An unknown witness id gets `404` `AHD-080` only for a healthcare worker without a session patient; every other caller gets `403` `AHD-037`. A version read is not supported.

#### Patient (PET patient)

Profile: [AHD patient for trustee](StructureDefinition-ahd-patient-for-trustee.html)

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /Patient?_id={id}&_profile=…` | Search the patient of a PET by the MPI Patient id (UC-AHD-091). | The same roles, checks and errors as the read. A refusal is the read's error, not an empty Bundle. The searchset holds the read's Patient as its only entry (`total` 1). |
| `GET /Patient/{id}` | Read a PET patient (UC-AHD-091); `id` is the MPI Patient id. Available only when the service is called directly, see below. | A healthcare worker: a session patient, if present, must be the patient or linked to it. The patient and representatives: only the patient or a linked person. A pending or valid trusted person: only the patient whose trusted person they are, including linked persons. Otherwise `403` `AHD-037`. The patient or a linked person must then have a PET that is not deleted (pre-filled or confirmed), otherwise `404` `AHD-036`. Only then is the patient read from MPI. |

Search parameters:

| Parameter | Cardinality | Description |
| --- | --- | --- |
| `_id` | `1..1` | MPI Patient id. Missing or blank: `AHD-006`. Several values: `AHD-008`. Not a FHIR id: `AHD-035`. |
| `_profile` | `1..1` | One profile URL without a version: `https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee`. Missing: `AHD-006`. Any other profile or a comma-separated list: `AHD-035`. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | Page number, starting from 1. |

The response carries only the MPI Patient id, `meta.versionId` and `meta.lastUpdated`, the Estonian personal code and the foreign national identifiers (type `ni`), and the first MPI name. No other MPI identifier or element is returned.

The caller's relation is checked before the PET, so a caller without a relation gets `403` `AHD-037` also for a patient without a PET. An id that MPI does not know gets `403` `AHD-037` for a caller without a relation, and `404` `AHD-036` for a healthcare worker without a session patient. A patient with a PET whom MPI does not return, or who has neither an Estonian personal code nor a foreign national identifier in MPI, gets `400` `AHD-083`. A version read and history are not supported: `GET /Patient/{id}/_history` and `GET /Patient/{id}/_history/{vid}` get `405` `AHD-087`, like any route that is not in the API. An id or `_id` that is not a FHIR id, such as `_history` in `GET /Patient/_history`, gets `400` `AHD-035`.

The service issues no Patient ids of its own; the Patient is the MPI Patient. The CapabilityStatement declares the Patient `identifier` search parameter only for the chained `patient.identifier` searches of the other resources. The Patient search itself rejects it with `AHD-007`.

Through the FIS gateway, use the search and send `_profile`: FIS routes a Patient search to PET by the profile, but a read by id to MPI. `_profile` is mandatory in the Patient search, also when the service is called directly; see [Searches](api-rules.html#searches).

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
| `target` | `0..1` | Signed `QuestionnaireResponse/{id}` or `RelatedPerson/{id}`. For trusted-person signatures, the chained `target:RelatedPerson.identifier`, `target:RelatedPerson.patient` (also `.identifier`) and `target:RelatedPerson.active` are supported. |
| `_id` | `0..1` | Provenance logical id. Required if `target` is absent. Returns the named signature, also one of an earlier PET version. |
| `_include` | `0..*` | `Provenance:entity:Binary` for both target types; `Provenance:target:RelatedPerson` for trusted-person signatures. |
| `_count` | `0..1` | Page size; default 10, maximum 200. `_count=0` returns only the total. |
| `_page` | `0..1` | Page number, starting from 1. |

Each PET confirmation, including a re-confirmation, signs a new PET version with its own signature and signed Binary. A `target=QuestionnaireResponse/{id}` search returns only the signature of the PET's latest signed version, and `_include=Provenance:entity:Binary` only its Binary. If the PET was cancelled, the patient and representatives get its last signature; a healthcare worker sees no signature of an `entered-in-error` PET. A PET signature search follows the PET access rules: another patient's PET gets `403` `AHD-037`, and an unknown PET id returns an empty result.

The entries are ordered by id. In the patient role, a trusted-person signature search is the trusted person's own query if its person filter (`target=RelatedPerson/{id}` or `target:RelatedPerson.identifier`) names the user's own record or personal code. Any other well-formed value is a plain filter if `target:RelatedPerson.patient` is present; without it the request gets `403` `AHD-037`. An `_id` of a trusted-person signature that the user may not see returns the same empty result as an unknown id. An `_id` of another patient's PET signature gets `403` `AHD-037`.

#### OperationDefinition (operation contracts)

The service serves its own operation definitions: `ahd-complete`, `ahd-cancel`, `ahd-pdf`, `ahd-validate`, `ahd-task-complete`, `ahd-task-reject`, `ahd-trustee-confirm` and `ahd-observation-cancel`. Both interactions are public, like `GET /metadata`.

| Method and path | Description | Main business rules |
| --- | --- | --- |
| `GET /OperationDefinition` | List the operation definitions. | Optional `_id` (one or more ids). `_count` is not capped here. |
| `GET /OperationDefinition/{id}` | Read one operation definition, for example `ahd-complete`. | Served as version 1; there is no history. |
