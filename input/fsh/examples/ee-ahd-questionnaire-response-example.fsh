// Answers that follow the PET questionnaire (Questionnaire-AHD|1.0.0 in QRE): the first PET choice,
// unacceptable conditions, the listed life-sustaining treatments,
// refused palliative treatments, other end-of-life preferences with the free-text "other" place of death and the three confirmation statements.
RuleSet: AHDAnswers
* item[0].linkId = "pet-indication"
* item[=].answer[0].valueCoding = $PETQ#pet-indication-first-choice "Elu säilitavast ravist keeldumine, kui selle tulemus on mulle vastuvõetamatu"

* item[+].linkId = "pet-indication-first"
* item[=].item[0].linkId = "pet-indication-first.unacceptable-condition"
* item[=].item[=].answer[0].valueCoding = $VSEIS#12 "Ma jään püsivalt teadvusetusse seisundisse ehk koomasse"
* item[=].item[=].answer[+].valueCoding = $VSEIS#18 "Minu vaimne võimekus halveneb pöördumatult, nii et ma ei ole suuteline oma seisundist aru saama, otsuseid tegema ega inimestega suhtlema"
* item[=].item[=].answer[+].valueCoding = $VSEIS#65 "Ma sõltun igapäevatoimingutes (nt söömine, joomine, enesehooldus, riietumine jm) täielikult teistest inimestest"
* item[=].item[+].linkId = "pet-indication-first.unacceptable-treatment"
* item[=].item[=].answer[0].valueCoding = $PETQ#these-life-sustaining-treatments "Ei soovi ma järgmisi elu säilitavaid sekkumisi"
* item[=].item[=].answer[=].item[0].linkId = "pet-indication-first.unacceptable-treatment.list"
* item[=].item[=].answer[=].item[=].answer[0].valueCoding = $ELUS#20 "Elustamine kliinilisest surmast"
* item[=].item[=].answer[=].item[=].answer[+].valueCoding = $ELUS#13 "Hingamisaparaadi kasutamine"
* item[=].item[=].answer[=].item[=].answer[+].valueCoding = $ELUS#45 "Neeruasendusravi ehk dialüüs"
* item[=].item[=].answer[=].item[=].answer[+].valueCoding = $ELUS#15 "Kunstlik toitmine ja kunstlik vedeliku manustamine"

* item[+].linkId = "palliative-treatment"
* item[=].answer[0].valueCoding = $PETQ#refuse-specified-treatments "Ei soovi selliseid sekkumisi"
* item[=].answer[=].item[0].linkId = "palliative-treatment.treatments"
* item[=].answer[=].item[=].answer[0].valueString = "Soovin vältida tugevat sedatsiooni."

* item[+].linkId = "other-preferences"
* item[=].item[0].linkId = "other-preferences.preferred-death-location"
* item[=].item[=].answer[0].valueCoding = $SUREM#99 "Muu"
* item[=].item[=].answer[=].item[0].linkId = "other-preferences.preferred-death-location.other"
* item[=].item[=].answer[=].item[=].answer[0].valueString = "Hospiitsis, kus lähedased saavad mind külastada."
* item[=].item[+].linkId = "other-preferences.people-by-side-death"
* item[=].item[=].answer[0].valueString = "Abikaasa ja tütar."
* item[=].item[+].linkId = "other-preferences.religious-preferences"
* item[=].item[=].answer[0].valueString = "Soovin, et vajadusel kutsutaks luteri vaimulik."
* item[=].item[+].linkId = "other-preferences.actions-after-death"
* item[=].item[=].answer[0].valueCoding = $MATM#34 "Tuhastamismatus"
* item[=].item[+].linkId = "other-preferences.other-wishes"
* item[=].item[=].answer[0].valueString = "Soovin, et mu tuhk puistataks merele."

* item[+].linkId = "confirmation"
* item[=].item[0].linkId = "confirmation.volition"
* item[=].item[=].answer[0].valueBoolean = true
* item[=].item[+].linkId = "confirmation.understand-content"
* item[=].item[=].answer[0].valueBoolean = true
* item[=].item[+].linkId = "confirmation.modification"
* item[=].item[=].answer[0].valueBoolean = true


Instance: AHDQuestionnaireResponseExample
InstanceOf: AHDQuestionnaireResponse
Usage: #example
Title: "AHD questionnaire response - digitally signed"
Description: "A confirmed PET that the patient wrote and signed digitally. The questionnaire is published in QRE."
* id = "ahd-questionnaire-response-example"
* status = #completed
* questionnaire = "https://fhir.ee/qre/Questionnaire-AHD|1.0.0"
* subject = Reference(AHDPatientExample)
* author = Reference(AHDPatientExample)
* language = #et
* extension[signedDigitally].valueBoolean = true
* insert AHDAnswers


Instance: AHDQuestionnaireResponsePrefilledExample
InstanceOf: AHDQuestionnaireResponse
Usage: #example
Title: "AHD questionnaire response - pre-filled"
Description: "A pre-filled PET written by a healthcare worker, after a positive counselling decision, with the computed signature deadline. In a response the author reference carries the PractitionerRole version. The deadline is never stored and must not be part of a digitally signed PET."
* id = "ahd-questionnaire-response-prefilled-example"
* status = #in-progress
* questionnaire = "https://fhir.ee/qre/Questionnaire-AHD|1.0.0"
* subject = Reference(AHDPatientExample)
* author = Reference(PractitionerRoleExample)
* language = #et
* extension[signatureDeadline].valueDate = "2026-06-25"
* insert AHDAnswers


Instance: AHDQuestionnaireResponsePaperInline
InstanceOf: AHDQuestionnaireResponse
Usage: #inline
* status = #completed
* questionnaire = "https://fhir.ee/qre/Questionnaire-AHD|1.0.0"
* subject = Reference(Patient/200)
* author = Reference(PractitionerRole/spd-practitioner-role-example)
* language = #et
* extension[signedDigitally].valueBoolean = false
* extension[witness].valueReference.identifier.system = "urn:oid:1.3.6.1.4.1.28284.6.2.2.1"
* extension[witness].valueReference.identifier.value = "39603161414"
* insert AHDAnswers


Instance: AHDSignatureProvenancePaperInline
InstanceOf: AHDSignatureProvenance
Usage: #inline
* target = Reference(urn:uuid:11111111-1111-4111-8111-111111111111)
* patient = Reference(Patient/200)
* occurredDateTime = "2026-05-27T09:40:00+03:00"
* agent[0].role.coding = http://terminology.hl7.org/CodeSystem/provenance-participant-type#legal
* agent[0].who.identifier.system = "urn:oid:1.3.6.1.4.1.28284.6.2.2.1"
* agent[0].who.identifier.value = "39603161414"
* agent[0].onBehalfOf = Reference(Patient/200)


Instance: AHDSignedBundleExampleInline
InstanceOf: AHDSignedBundle
Usage: #inline
* type = #collection
* timestamp = "2026-05-27T09:45:00+03:00"
* entry[QRContent].fullUrl = "urn:uuid:11111111-1111-4111-8111-111111111111"
* entry[QRContent].resource = AHDQuestionnaireResponsePaperInline
* entry[provenance].fullUrl = "urn:uuid:33333333-3333-4333-8333-333333333333"
* entry[provenance].resource = AHDSignatureProvenancePaperInline


Instance: AHDSignedBundleExample
InstanceOf: Parameters
Usage: #example
Title: "AHD paper confirmation request"
Description: "The bundle parameter of QuestionnaireResponse/$complete for a PET signed on paper by a witness on behalf of the patient. A healthcare worker wrote the PET; the witness is named by personal code and signs with the role legal on behalf of the patient. The Provenance refers to the PET by the fullUrl of its entry; the service sets the ids of the stored resources."
* id = "ahd-complete-paper-request-example"
* parameter[0].name = "bundle"
* parameter[0].resource = AHDSignedBundleExampleInline
