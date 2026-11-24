Extension: AHDTrusteeStatus
Id: ahd-trustee-status
Title: "AHD trustee status (Code)"
Description: "Status of the trusted person: requested (ootel, pending invitation), completed (kehtiv, valid), rejected (tagasilükatud, invitation rejected) or cancelled (tühistatud: the PET was cancelled, or a duplicate was resolved when the patient's MPI records were linked). A removed trusted person is deleted and has no status. RelatedPerson/$confirm must send completed (AHD-035); the signed RelatedPerson of an invitation acceptance need not carry it, as the acceptance sets it."
* ^url = "https://fhir.ee/ahd/StructureDefinition/ahd-trustee-status"
* ^status = #draft
* ^version = "1.0.0"
* ^context[0].type = #element
* ^context[0].expression = "RelatedPerson"
* value[x] only code
* valueCode 1..1
* valueCode from AHDTrusteeStatusVS (required)