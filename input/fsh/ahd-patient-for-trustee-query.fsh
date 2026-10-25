Profile: AHDPatientForTrustee
Parent: Patient
Id: ahd-patient-for-trustee
Title: "AHD patient with limited data"
Description: "Patient data that assigned trustee can query. Although the general AHD patient data comes from MPI, the trustee cannot query this data since trustee is not a valid role for MPI. This is why a constrained patient profile is created and the trustee can query this data from AHD instead of MPI (identifier and name)."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee"
* ^status = #draft
* ^version = "1.0.0"

// Unused base Patient elements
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

* identifier 1..*
* name 1..1
* telecom 0..0
* gender 0..0
* birthDate 0..0
* address 0..0
* photo 0..0
* communication 0..0
* deceased[x] 0..0
* link 0..0
* active 0..0
