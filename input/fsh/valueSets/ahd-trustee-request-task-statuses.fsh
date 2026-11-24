ValueSet: AHDTrusteeRequestTaskStatusVS
Id: ahd-trustee-request-task-status-vs
Title: "AHD trustee request status value set"
Description: "Statuses of the trusted-person invitation: requested (sent, not yet answered), completed (accepted by the invited person) and rejected (rejected by the invited person)."
* ^url = "https://fhir.ee/ahd/ValueSet/ahd-trustee-request-task-status-vs"
* ^status = #draft
* ^version = "1.0.0"
* ^experimental = false

* http://hl7.org/fhir/task-status#requested "Requested"
* http://hl7.org/fhir/task-status#completed "Completed"
* http://hl7.org/fhir/task-status#rejected  "Rejected"

