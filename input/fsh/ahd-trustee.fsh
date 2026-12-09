Profile: AHDTrustee
Parent: RelatedPerson
Id: ahd-trustee
Title: "AHD trustee (RelatedPerson)"
Description: "The trusted person who represents the patient's wishes when the patient can no longer do so. A trusted person is added by an invitation that the invited person accepts with a digital signature (Task/$complete), or confirmed on paper by a healthcare worker (RelatedPerson/$confirm). The witness, in contrast, signs a paper PET on behalf of the patient."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-trustee"
* ^status = #draft
* ^version = "1.0.0"

// Unused base RelatedPerson elements
* meta.id 0..0
* meta.extension 0..0
* meta.source 0..0
* meta.security 0..0
* meta.tag 0..0
* implicitRules 0..0
* language 0..0
* text 0..1
* contained 0..0
* modifierExtension 0..0
* id 0..1
* meta.versionId 0..1
* meta.lastUpdated 0..1
* meta.profile 1..1

* extension 2..2
* extension contains
    AHDQuestionnaireResponseReference named questionnaireResponse 1..1 and AHDTrusteeStatus named status 1..1
* extension ^slicing.rules = #closed
* extension[questionnaireResponse] ^comment = "The patient's valid confirmed PET, to which the trusted person is linked. RelatedPerson/$confirm must name the patient's valid confirmed PET, the signed RelatedPerson of an invitation acceptance the PET of the invitation (AHD-089 otherwise)."
* extension[status] ^comment = "RelatedPerson/$confirm must send completed (AHD-035). The signed RelatedPerson of an invitation acceptance need not carry it; the acceptance sets it."

* identifier 1..*
* identifier ^comment = "The personal code of the trusted person. In responses the identifiers, name and telecom come from MPI; a name, phone number or e-mail address sent in a request is not used, and a trusted person without a phone number and an e-mail address in MPI is rejected (AHD-069)."

* active 1..1
* active ^comment = "True only for a valid (completed) trusted person. The service sets the value on confirmation and acceptance."

* patient 1..1
* patient only Reference(Patient)
* patient ^type.targetProfile = "https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified"

* relationship 1..1
* relationship from https://fhir.ee/ValueSet/isiku-seos-patsiendiga (required)
* relationship.id 0..0
* relationship.extension 0..0
* relationship.text 0..0
* relationship.coding 1..1
* relationship.coding.code 1..1
* relationship.coding.code = #CON
* relationship.coding.system 1..1
* relationship.coding.system = "https://fhir.ee/CodeSystem/olemi-seos"
* relationship.coding.id 0..0
* relationship.coding.extension 0..0
* relationship.coding.version 0..0
* relationship.coding.userSelected 0..0



* name 0..1
* telecom 0..*
* gender 0..0
* birthDate 0..0
* address 0..0
* photo 0..0
* period 0..0
* communication 0..0
