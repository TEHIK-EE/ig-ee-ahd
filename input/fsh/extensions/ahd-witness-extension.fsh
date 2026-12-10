Extension: AHDWitnessReference
Id: ahd-witness-reference
Title: "AHD witness reference"
Description: "The witness of a paper-signed PET. A request names the witness by identifier with the Estonian personal code, or as RelatedPerson/{witness id}; the service stores and returns RelatedPerson/{witness id}. A witness is allowed only with a healthcare worker author (AHD-022)."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-witness-reference"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "QuestionnaireResponse"

* value[x] 1..1
* value[x] only Reference(Person)
* valueReference ^type.targetProfile = "https://fhir.ee/ahd/StructureDefinition/ahd-witness"