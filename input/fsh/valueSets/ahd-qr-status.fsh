ValueSet: AHDQuestionnaireResponseStatusVS
Id: ahd-questionnaire-response-status
Title: "AHD QuestionnaireResponse status value set"
Description: "Statuses of the PET: in-progress for a pre-filled PET, completed for a confirmed (signed) PET and entered-in-error for a cancelled PET."
* ^status = #draft
* ^experimental = false
* http://hl7.org/fhir/questionnaire-answers-status#in-progress
* http://hl7.org/fhir/questionnaire-answers-status#completed
* http://hl7.org/fhir/questionnaire-answers-status#entered-in-error