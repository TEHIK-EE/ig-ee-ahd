This page describes the error responses and error codes of the PET service. It is a part of the [PET FHIR API](api.html) description.

### Errors

Invalid input and failed business rules return an `OperationOutcome`. `issue.details.coding.code` is the error code (system `https://ahd.tehik.ee/issue`); clients must evaluate the HTTP status and the code, not the text. Unexpected failures, including failures inside the FHIR framework, return HTTP 500 `AHD-001` without technical detail. A partner-service failure returns `AHD-003` naming the partner service and, when available, the partner's own error code and text; personal codes in identifier parameters of that text are replaced with `[REMOVED]` and the text is cut to 500 characters. `AHD-009` and `AHD-038` also occur as warnings of a successful response, see [Response warnings](api-rules.html#response-warnings).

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
| `AHD-093` | 400 | Patient is deceased according to MPI (from a release after 1.0.0): a PET cannot be created, updated, confirmed or printed with unsaved changes (`$pdf`), nor a counselling decision registered. `$validate` reports it as an issue in its HTTP 200 answer. |
| `TERM-004` | 500 | A PET answer has no display in any language (read, `$pdf`). |
| `TERM-008` | error in a search Bundle | Answer code not found in TERM; the PET search leaves out the PETs that carry it. |

`TERM-004` and `TERM-008` are codes of the terminology client, not of the PET service catalogue. The service returns them in `issue.details.coding.code` with the same system `https://ahd.tehik.ee/issue`. `TERM-004` is returned in the error OperationOutcome (severity `error`, code `exception`). `TERM-008` is returned only by `GET /QuestionnaireResponse`, in the `issues` OperationOutcome of the HTTP 200 search Bundle (severity `error`, code `not-found`); see [Response warnings](api-rules.html#response-warnings).

The framework codes `FEST_019` (a modifier that the parameter does not support) and `FEST_021` (an unparseable body) are returned with HTTP 400. A search parameter that the CapabilityStatement does not declare for the resource is rejected by the framework before the service's own checks, also with HTTP 400: `FEST_024` when no search parameter of that name exists for the resource, `FEST_018` when it exists but is not declared.

#### Request limit

The requests of one authenticated user are limited in each instance of the service, by default to 100 per second on the protected routes, so with several instances the total limit is that many times higher; the public `metadata` and `OperationDefinition` routes are not limited. The window is fixed: the limit applies to one window, so across a window change up to twice the limit can pass in a short time. A request over the limit is not processed and returns HTTP 429 with `Retry-After` (whole seconds until the limit resets, at least 1) and an `OperationOutcome` with `issue.code` `throttled` and no AHD error code; see the [example](api-examples.html#example-throttled). The client waits for the `Retry-After` time before it repeats the request. FIS passes the 429 and its `Retry-After` header on to the client. When a resource is written through FIS, FIS reads each of its references from AHD in the name of the same user; if the limit refuses such a reference check, the client gets 429 as well. Every other answer than 200 to a reference check FIS turns into 404 (`Referential constraint validation error`). Through FIS one client request can cause several AHD requests in the name of the same user (reference checks, `_include`, pages); the limit has to allow for that. Requests without a token are not counted.
