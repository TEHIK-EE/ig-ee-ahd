Extension: AHDQuestionnaireResponseReference
Id: ahd-questionnaire-response-reference
Title: "AHD content reference"
Description: "The patient's valid confirmed PET to which the trusted person is linked, as QuestionnaireResponse/{id}, optionally with /_history/{versionId}. RelatedPerson/$confirm must name the patient's valid confirmed PET, and the signed RelatedPerson of an invitation acceptance the PET of the invitation; a missing or another reference is rejected with AHD-089."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-questionnaire-response-reference"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "RelatedPerson"

* value[x] 1..1
* value[x] only Reference(QuestionnaireResponse)
* valueReference ^type.targetProfile = "https://fhir.ee/ahd/StructureDefinition/ahd-content"
