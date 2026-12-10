Profile: AHDSignatureProvenance
Parent: Provenance
Id: ahd-signature-provenance
Title: "AHD signature data (Provenance)"
Description: "Signature data of a confirmed PET version: when the PET was signed and whether the signer was the patient or a witness on behalf of the patient. On paper signing the healthcare worker sends it in the ahd-signed-bundle; on digital signing the service creates it from the signature and links the stored ASiC-E container in entity."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-signature-provenance"
* ^status = #draft
* ^version = "1.0.0"
* ^experimental = false

// Unused base Provenance elements
* meta.id 0..0
* meta.extension 0..0
* meta.source 0..0
* meta.security 0..0
* meta.tag 0..0
* implicitRules 0..0
* language 0..0
* text 0..1
* contained 0..0
* extension 0..0
* modifierExtension 0..0
* id 0..1
* meta.versionId 0..1
* meta.lastUpdated 0..1
* meta.profile 1..1

* target 1..1
* target only Reference(AHDQuestionnaireResponse)
* target ^comment = "In the paper-signing Bundle: the fullUrl of the PET entry; with QuestionnaireResponse/{id}/$complete also QuestionnaireResponse/{id} of the stored PET (AHD-020). In responses: the signed PET version."

* patient 1..1
* patient only Reference(https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified)

* recorded 0..0
* occurred[x] 1..1
* occurred[x] only dateTime
* occurred[x] ^short = "Allkirjastamise aeg"
* occurred[x] ^comment = "For a paper signature the healthcare worker sends the signing time with a time zone; for a digital signature the service takes the time from the signature. The time must not be earlier than the positive counselling decision (AHD-040)."

* policy 0..0
* location 0..0
* authorization 0..0
* activity 0..0
* basedOn 0..0
* encounter 0..0

* agent 1..1
* agent.id 0..0
* agent.extension 0..0
* agent.modifierExtension 0..0
* agent.type 0..0
* agent.role 1..1
* agent.role from AHDSignerRoleVS (required)
* agent.role ^comment = "datasubject when the patient signs, legal when the witness signs on behalf of the patient."
* agent.role.id 0..0 
* agent.role.extension 0..0
* agent.role.text  0..0
* agent.role.coding 1..1
* agent.role.coding.system 1..1
* agent.role.coding.code 1..1
* agent.role.coding.id 0..0
* agent.role.coding.extension 0..0
* agent.role.coding.version 0..0
* agent.role.coding.userSelected 0..0



* agent.who 1..1
* agent.who only Reference(https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified or AHDWitness)
* agent.who ^comment = "The patient of the PET, or the witness named on the PET, in the same form as in the ahd-witness-reference extension or as the same MPI person (AHD-060)."

* agent.onBehalfOf 0..1
* agent.onBehalfOf only Reference(Patient)
* agent.onBehalfOf ^type.targetProfile[0] = "https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified"
* agent.onBehalfOf ^comment = "Required when the witness signs: the patient of the PET (AHD-061). Absent when the patient signs."




* entity 0..1
* entity ^comment = "Set by the service on digital signing: the stored ASiC-E container. A paper signature has no entity."
* entity.role 1..1
* entity.role = #source
* entity.id 0..0
* entity.extension 0..0
* entity.modifierExtension 0..0
* entity.agent 0..0

* entity.what 1..1
* entity.what only Reference(AHDSignedBinary)

* signature 0..0



