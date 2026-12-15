Profile: AHDTrusteeSignedBundle
Parent: Bundle
Id: ahd-trustee-signed-bundle
Title: "AHD trustee's data bundle (Bundle)"
Description: "Paper confirmation of a trusted person: a collection Bundle with the RelatedPerson and its signature Provenance, sent in the bundle parameter of RelatedPerson/$confirm. The Provenance refers to the RelatedPerson by the fullUrl of its entry; the service assigns the id of the stored trusted person."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-signed-bundle"
* ^status = #draft
* ^version = "1.0.0"

// Unused base Bundle elements
* meta.id 0..0
* meta.extension 0..0
* meta.source 0..0
* meta.security 0..0
* meta.tag 0..0
* meta.versionId 0..0
* meta.lastUpdated 0..0
* id 0..0
* implicitRules 0..0
* language 0..0
* identifier 0..0
* type 1..1
* type = #collection
* meta.profile 1..1

* timestamp 1..1
* total 0..0
* link 0..0

* entry 2..2

* entry ^slicing.discriminator[0].type = #profile
* entry ^slicing.discriminator[0].path = "resource"
* entry ^slicing.rules = #closed
* entry contains
  trustee 1..1 and
  provenance 1..1

* entry[trustee].fullUrl 0..1
* entry[trustee].fullUrl ^comment = "A temporary id such as urn:uuid:..., to which Provenance.target and Provenance.agent.who refer. Without it the signature does not match the trusted person (AHD-020). The service assigns the id of the stored trusted person."
* entry[trustee].resource 1..1
* entry[trustee].resource only AHDTrustee

* entry[provenance].fullUrl 0..1
* entry[provenance].resource 1..1
* entry[provenance].resource only AHDTrusteeSignatureProvenance

* entry.resource 1..1
* entry.id 0..0
* entry.extension 0..0
* entry.modifierExtension 0..0
* entry.link 0..0
* entry.search 0..0
* entry.request 0..0
* entry.response 0..0
* entry[trustee].id 0..0
* entry[trustee].extension 0..0
* entry[trustee].modifierExtension 0..0
* entry[trustee].link 0..0
* entry[trustee].search 0..0
* entry[trustee].request 0..0
* entry[trustee].response 0..0
* entry[provenance].id 0..0
* entry[provenance].extension 0..0
* entry[provenance].modifierExtension 0..0
* entry[provenance].link 0..0
* entry[provenance].search 0..0
* entry[provenance].request 0..0
* entry[provenance].response 0..0

* signature 0..0
* issues 0..0

* obeys ahd-provenance-entity-absent
