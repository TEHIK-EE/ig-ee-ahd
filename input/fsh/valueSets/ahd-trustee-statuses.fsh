ValueSet: AHDTrusteeStatusVS
Id: ahd-trustee-status-vs
Title: "AHD trustee status value set"
Description: "Statuses of the trusted person, with Estonian designations: requested = ootel (pending invitation), completed = kehtiv (valid), rejected = tagasilükatud (invitation rejected), cancelled = tühistatud (the PET was cancelled, or a duplicate was resolved when the patient's MPI records were linked)."
* ^url = "https://fhir.ee/ahd/ValueSet/ahd-trustee-status-vs"
* ^status = #draft
* ^version = "1.0.0"
* ^experimental = false

* http://hl7.org/fhir/task-status#requested "Requested"
* http://hl7.org/fhir/task-status#completed "Completed"
* http://hl7.org/fhir/task-status#rejected  "Rejected"
* http://hl7.org/fhir/task-status#cancelled "Cancelled"

* ^compose.include[0].concept[0].designation[0].language = #et
* ^compose.include[0].concept[0].designation[0].use = http://terminology.hl7.org/CodeSystem/designation-usage#display
* ^compose.include[0].concept[0].designation[0].value = "ootel"

* ^compose.include[0].concept[1].designation[0].language = #et
* ^compose.include[0].concept[1].designation[0].use = http://terminology.hl7.org/CodeSystem/designation-usage#display
* ^compose.include[0].concept[1].designation[0].value = "kehtiv"

* ^compose.include[0].concept[2].designation[0].language = #et
* ^compose.include[0].concept[2].designation[0].use = http://terminology.hl7.org/CodeSystem/designation-usage#display
* ^compose.include[0].concept[2].designation[0].value = "tagasilükatud"

* ^compose.include[0].concept[3].designation[0].language = #et
* ^compose.include[0].concept[3].designation[0].use = http://terminology.hl7.org/CodeSystem/designation-usage#display
* ^compose.include[0].concept[3].designation[0].value = "tühistatud"