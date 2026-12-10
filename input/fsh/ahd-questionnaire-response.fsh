Profile: AHDQuestionnaireResponse
Parent: QuestionnaireResponse
Id: ahd-content
Title: "AHD content (QuestionnaireResponse)"
Description: "The content of the PET: the patient's answers to the PET questionnaire (Questionnaire-AHD in QRE). A pre-filled PET has the status in-progress, a confirmed PET completed and a cancelled PET entered-in-error."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-content"
* ^version = "1.0.0"
* ^status = #draft

// Unused base QuestionnaireResponse elements

* meta.id 0..0
* meta.extension 0..0
* meta.source 0..0
* meta.security 0..0
* meta.tag 0..0
* meta.tag ^comment = "A PET search with _summary=true returns summary entries tagged SUBSETTED. Such an entry omits the answers and is not a complete instance of this profile."

* id 0..1
* meta.versionId 0..1
* meta.lastUpdated 0..1
* meta.profile 1..1
* language 1..1
* language from AHDLanguageVS (required)
* language ^comment = "In read, search and $pdf responses the service sets language to the Accept-Language of the request (Estonian by default) and resolves the answer displays and question texts in it."

* extension contains 
    AHDWitnessReference named witness 0..1 and
    AHDSignedDigitally named signedDigitally 0..1 and
    AHDSignatureDeadline named signatureDeadline 0..1
* extension ^slicing.rules = #closed


* questionnaire 1..1
* questionnaire ^comment = "The canonical of the PET questionnaire with its business version, for example https://fhir.ee/qre/Questionnaire-AHD|1.0.0. The profile does not fix the version: the service checks that the PET refers to the PET questionnaire that is valid in QRE at the time of the request (AHD-014, AHD-015)."

* status 1..1
* status from AHDQuestionnaireResponseStatusVS (required)

* subject 1..1
* subject only Reference(Patient)
* subject ^type.targetProfile = "https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified"

* author 1..1
* author only Reference(Patient or PractitionerRole)
* author ^type.targetProfile[0] = "https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified"
* author ^type.targetProfile[1] = "https://fhir.ee/spd/StructureDefinition/ee-spd-practitioner-role"
* author ^comment = "The patient (digital signing) or the PractitionerRole of the healthcare worker who pre-fills the PET (paper signing). A PractitionerRole author is stored and returned with its version, as PractitionerRole/{id}/_history/{version}."

* identifier 0..0
* authored 0..0
* source 0..0
* basedOn 0..0
* partOf 0..0
* encounter 0..0
* text 0..0
* modifierExtension 0..0
* contained 0..0
* implicitRules 0..0



* item 0..*
  * id 0..0
  * linkId 1..1
  * definition 0..0
  * text 0..1
  * extension 0..0
  * modifierExtension 0..0
  * answer 0..*
    * id 0..0
    * extension 0..0
    * modifierExtension 0..0
    * value[x] 1..1
    * item 0..*
  * item 0..*
