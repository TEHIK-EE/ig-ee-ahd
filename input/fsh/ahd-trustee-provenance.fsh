Profile: AHDTrusteeSignatureProvenance
Parent: Provenance
Id: ahd-trustee-signature-provenance
Title: "AHD trustee's signature data (Provenance)"
Description: "Signature data of a trusted person who agrees to represent the patient's wishes. On paper confirmation the healthcare worker sends it in the ahd-trustee-signed-bundle; on digital acceptance of an invitation the service creates it from the signature and links the stored ASiC-E container in entity."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signature-provenance"
* ^status = #draft
* ^version = "1.0.0"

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
* target only Reference(AHDTrustee)
* target ^comment = "In the paper-confirmation Bundle: the fullUrl of the RelatedPerson entry (AHD-020). In responses: the signed RelatedPerson version."


* patient 1..1
* patient only Reference(https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified)

* recorded 0..0
* occurred[x] 1..1
* occurred[x] only dateTime
* occurred[x] ^short = "Allkirjastamise aeg"
* occurred[x] ^comment = "For a paper confirmation the healthcare worker sends the signing time; for a digital signature the service takes the time from the signature, or the server time when the signature carries none."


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
* agent.role.id 0..0 
* agent.role.extension 0..0
* agent.role.text 0..0
* agent.role.coding 1..1
* agent.role.coding.id 0..0
* agent.role.coding.extension 0..0
* agent.role.coding.version 0..0
* agent.role.coding.userSelected 0..0
* agent.role.coding.system 1..1
* agent.role.coding.code 1..1
* agent.role.coding.display 0..1
* agent.role.coding = http://terminology.hl7.org/CodeSystem/extra-security-role-type#datasubject

* agent.who 1..1
* agent.who only Reference(AHDTrustee)
* agent.who ^comment = "The trusted person. In the paper-confirmation Bundle: the fullUrl of the RelatedPerson entry (AHD-060)."

* agent.onBehalfOf 0..0



* entity 0..1
* entity ^comment = "Set by the service on digital acceptance: the stored ASiC-E container. A paper signature has no entity."
* entity.id 0..0
* entity.extension 0..0
* entity.modifierExtension 0..0
* entity.agent 0..0
* entity.role 1..1
* entity.role = #source

* entity.what 1..1
* entity.what only Reference(AHDTrusteeSignedBinary)

* signature 0..0




