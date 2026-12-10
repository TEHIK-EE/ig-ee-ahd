Extension: AHDSignatureDeadline
Id: ahd-signature-deadline
Title: "Signature deadline"
Description: "Signature deadline of a pre-filled PET: the date of the positive counselling decision plus the signing period set in the service configuration. The PET can be signed throughout the deadline date; an unsigned PET is deleted after it. The service computes the value for the read and search responses of a pre-filled (in-progress) PET when a signing period is configured and the conditions on the API page (Signature deadline) are met, and never stores it; a value sent in a request is removed. A digitally signed PET must not carry it (AHD-085)."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-signature-deadline"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "QuestionnaireResponse"

* value[x] 1..1
* value[x] only date