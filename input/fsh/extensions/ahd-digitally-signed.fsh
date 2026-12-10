Extension: AHDSignedDigitally
Id: ahd-signed-digitally
Title: "Digitally signed (Boolean)"
Description: "Signing method of the PET: true when the patient signs digitally (ASiC-E container), false when the PET is signed on paper by the patient or a witness and confirmed by a physician. Required on confirmation and validation (AHD-030): a patient author signs digitally (AHD-039), a healthcare worker author on paper (AHD-031). A $pdf printout for signing must ask for the same method (forSigning DIGITAL on false: AHD-039, PAPER on true: AHD-031)."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-signed-digitally"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "QuestionnaireResponse"

* value[x] 1..1
* value[x] only boolean
