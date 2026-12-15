Instance: AHDTrusteeExample
InstanceOf: AHDTrustee
Usage: #example
Title: "AHD trustee"
Description: "A valid trusted person as a read returns it: linked to the patient's confirmed PET, with the status completed. The identifiers, name and telecom come from MPI."

* id = "ahd-trustee-example"
* active = true
* extension[questionnaireResponse].valueReference = Reference(AHDQuestionnaireResponseExample)
* extension[status].valueCode = #completed
* patient = Reference(AHDPatientExample)
* relationship.coding[0].system = "http://terminology.hl7.org/CodeSystem/v3-RoleClass"
* relationship.coding[0].code = #CON
* identifier[0].system = "https://fhir.ee/sid/pid/est/ni"
* identifier[0].value = "47505020022"
* name[0].use = #official
* name[0].family = "Maasikas"
* name[0].given[0] = "Mari"
* telecom[0].system = #phone
* telecom[0].value = "+37251234567"
* telecom[0].use = #mobile
* telecom[1].system = #email
* telecom[1].value = "mari.maasikas@example.ee"
* telecom[1].use = #home


Instance: TrusteeRequestTaskExample
InstanceOf: TrusteeRequestTask
Usage: #example
Title: "AHD trustee request"
Description: "An invitation that the patient created and the invited person has accepted, as a read returns it. On creation focus and requestedPerformer carry the personal code of the invited person (identifier); the service creates the trusted-person record and returns the references to it."
* id = "ahd-trustee-request-task-example"
* status = #completed
* intent = #proposal
* code.text = "Usaldusisikuks olemise kinnitamine"
* focus = Reference(AHDTrusteeExample)
* for = Reference(AHDPatientExample)
* requester = Reference(AHDPatientExample)
* requestedPerformer[0].reference = Reference(AHDTrusteeExample)


Instance: AHDTrusteeConfirmInline
InstanceOf: AHDTrustee
Usage: #inline
* active = true
* extension[questionnaireResponse].valueReference = Reference(QuestionnaireResponse/ahd-questionnaire-response-example)
* extension[status].valueCode = #completed
* patient = Reference(Patient/200)
* relationship.coding[0].system = "http://terminology.hl7.org/CodeSystem/v3-RoleClass"
* relationship.coding[0].code = #CON
* identifier[0].system = "https://fhir.ee/sid/pid/est/ni"
* identifier[0].value = "47505020022"


Instance: AHDTrusteeSignatureProvenanceConfirmInline
InstanceOf: AHDTrusteeSignatureProvenance
Usage: #inline
* target = Reference(urn:uuid:22222222-2222-4222-8222-222222222222)
* patient = Reference(Patient/200)
* occurredDateTime = "2026-06-02T10:05:00+03:00"
* agent[0].role.coding = http://terminology.hl7.org/CodeSystem/extra-security-role-type#datasubject
* agent[0].who = Reference(urn:uuid:22222222-2222-4222-8222-222222222222)


Instance: AHDTrusteeSignedBundleExampleInline
InstanceOf: AHDTrusteeSignedBundle
Usage: #inline
* type = #collection
* timestamp = "2026-06-02T10:10:00+03:00"
* entry[trustee].fullUrl = "urn:uuid:22222222-2222-4222-8222-222222222222"
* entry[trustee].resource = AHDTrusteeConfirmInline
* entry[provenance].fullUrl = "urn:uuid:44444444-4444-4444-8444-444444444444"
* entry[provenance].resource = AHDTrusteeSignatureProvenanceConfirmInline


Instance: AHDTrusteeSignedBundleExample
InstanceOf: Parameters
Usage: #example
Title: "AHD trustee paper confirmation request"
Description: "The bundle parameter of RelatedPerson/$confirm. The RelatedPerson has no id: it is identified by the fullUrl of its entry, to which the Provenance refers as target and signer, and the service assigns the id of the stored trusted person. The RelatedPerson carries the reference to the patient's valid confirmed PET, the status completed and active; the trusted person is linked to that PET."
* id = "ahd-trustee-confirm-request-example"
* parameter[0].name = "bundle"
* parameter[0].resource = AHDTrusteeSignedBundleExampleInline
