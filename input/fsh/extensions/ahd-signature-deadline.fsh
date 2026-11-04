Extension: AHDSignatureDeadline
Id: ahd-signature-deadline
Title: "Signature deadline"
Description: "If the AHD is prepared prior to the counseling by the practitioner (note that preparing the AHD and the counseling are two separate events), the patient must sign the document within 30 days following the counseling. This element contains the automatically calculated signature deadline: the date of the positive counseling result plus 30 days."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-signature-deadline"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "QuestionnaireResponse"

* value[x] 1..1
* value[x] only date