Extension: AHDQuestionnaireResponseReference
Id: ahd-questionnaire-response-reference
Title: "AHD content reference"
Description: "The patient's valid confirmed PET to which the trusted person is linked. RelatedPerson/$confirm must send it; the signed RelatedPerson of an invitation acceptance need not carry it, as the acceptance sets it."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-questionnaire-response-reference"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "RelatedPerson"

* value[x] 1..1
* value[x] only Reference(QuestionnaireResponse)
* valueReference ^type.targetProfile = "https://fhir.ee/ahd/StructureDefinition/ahd-content"
