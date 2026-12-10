Profile: AHDCounselingResult
Parent: Observation
Id: ahd-counseling-result
Title: "AHD consultation result (Observation)"
Description: "The counselling decision of a physician stating whether the patient may confirm their PET. A negative decision must give the reason in note."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result"
* ^status = #draft
* ^version = "1.0.0"

* obeys ahd-counseling-reason

// Unused base Observation elements
* meta.id 0..0
* meta.extension 0..0
* meta.source 0..0
* meta.security 0..0
* meta.tag 0..0
* implicitRules 0..0
* language 0..0
* contained 0..0
* extension 0..0
* modifierExtension 0..0
* identifier 0..0
* instantiates[x] 0..0
* basedOn 0..0
* triggeredBy 0..0
* partOf 0..0


* id 0..1
* meta.versionId 0..1
* meta.lastUpdated 0..1
* meta.profile 1..1
* text 0..1

* status 1..1
* status from AHDCounselingResultStatusVS (required)

* category 0..0
* code 1..1
* code.id 0..0
* code.extension 0..0
* code.coding 0..0
* code.text 1..1
* code.text = "Luba kinnitada PET"

* effective[x] 1..1
* effective[x] only instant

* subject 1..1
* subject only Reference(Patient)
* subject ^type.targetProfile = "https://fhir.ee/mpi/StructureDefinition/ee-mpi-patient-verified"
* focus 0..0

* encounter 0..1
* encounter only Reference(Encounter)
* encounter ^comment = "Not supported by the service: a decision with an encounter reference is rejected (AHD-072)."

* issued 0..0
* performer 1..1
* performer only Reference(PractitionerRole)
* performer ^type.targetProfile = "https://fhir.ee/spd/StructureDefinition/ee-spd-practitioner-role"
* performer ^comment = "The PractitionerRole of the session physician in the session organisation. It is stored and returned with its version, as PractitionerRole/{id}/_history/{version}."


* value[x] 1..1
* value[x] only boolean

* dataAbsentReason 0..0
* interpretation 0..0
* note 0..1
* note.id 0..0
* note.extension 0..0
* note.time 0..0
* note.author[x] 0..0
* note ^condition[+] = "ahd-counseling-reason"
* note ^comment = "Required for a negative decision. A reason on any decision must have the minimum number of letters set in the service configuration (AHD-076) and must not be longer than the configured free-text limit, by default 1000 characters (AHD-090)."
* bodySite 0..0
* bodyStructure 0..0
* method 0..0
* specimen 0..0
* device 0..0
* referenceRange 0..0
* hasMember 0..0
* derivedFrom 0..0
* component 0..0
