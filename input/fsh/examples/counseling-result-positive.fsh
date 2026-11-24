Instance: AHDCounselingPositiveResultExample
InstanceOf: AHDCounselingResult
Usage: #example
Title: "AHD counselling result - Positive"
Description: "A counselling decision by which the physician has deemed the patient able to confirm their PET. A reason is not required."

* id = "ahd-counseling-positive-result-example"
* status = #final
* code.text = "Luba kinnitada PET"
* subject = Reference(AHDPatientExample)
* performer[0] = Reference(PractitionerRoleExample)
* effectiveInstant = "2026-05-26T11:15:00+03:00"
* valueBoolean = true
