ValueSet: AHDSignerRoleVS
Id: ahd-signer-role-vs
Title: "AHD signer role value set"
Description: "Signer roles of the PET signature Provenance resources. The patient signs the PET as the data subject (datasubject); a witness who signs a paper PET on behalf of the patient has the role legal. The trusted person signs their own record as the data subject."
* ^status = #draft
* ^version = "1.0.0"
* ^experimental = false
* http://terminology.hl7.org/CodeSystem/extra-security-role-type#datasubject "Data Subject"
* http://terminology.hl7.org/CodeSystem/provenance-participant-type#legal "Legal Authenticator"