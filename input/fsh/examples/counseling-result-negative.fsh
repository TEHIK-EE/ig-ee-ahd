Instance: AHDCounselingNegativeResultExample
InstanceOf: AHDCounselingResult
Usage: #example
Title: "AHD counselling result - Negative"
Description: "A counselling decision by which the physician has deemed the patient unable to confirm their PET. A negative decision must give the reason."

* id = "ahd-counseling-result-example"
* status = #final
* subject = Reference(AHDPatientExample)
* performer[0] = Reference(PractitionerRoleExample)
* code.text = "Luba kinnitada PET"
* effectiveInstant = "2026-05-26T10:30:00+03:00"
* valueBoolean = false
* note[0].text = "Nõustamise ajal ei olnud patsient piisavalt otsusevõimeline, et mõista sekkumistest loobumise tagajärgi."
