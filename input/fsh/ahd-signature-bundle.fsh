Profile: AHDSignedBundle
Parent: Bundle
Id: ahd-signed-bundle
Title: "AHD data bundle (Bundle)"
Description: "Paper signing of a PET: a collection Bundle with the PET and its signature Provenance, sent in the bundle parameter of QuestionnaireResponse/$complete. The Provenance refers to the PET by the fullUrl of its entry."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-signed-bundle"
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
  QRContent 1..1 and
  provenance 1..1

* entry[QRContent].fullUrl 0..1
* entry[QRContent].fullUrl ^comment = "A temporary id such as urn:uuid:..., to which Provenance.target refers."
* entry[QRContent].resource 1..1
* entry[QRContent].resource only AHDQuestionnaireResponse

* entry[provenance].fullUrl 0..1
* entry[provenance].resource 1..1
* entry[provenance].resource only AHDSignatureProvenance

* entry.resource 1..1
* entry.id 0..0
* entry.extension 0..0
* entry.modifierExtension 0..0
* entry.link 0..0
* entry.search 0..0
* entry.request 0..0
* entry.response 0..0
* entry[QRContent].id 0..0
* entry[QRContent].extension 0..0
* entry[QRContent].modifierExtension 0..0
* entry[QRContent].link 0..0
* entry[QRContent].search 0..0
* entry[QRContent].request 0..0
* entry[QRContent].response 0..0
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
