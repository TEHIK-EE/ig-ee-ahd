Instance: AHDPatientExample
InstanceOf: EEMPIPatientVerified
Usage: #example
Description: "Example instance of the patient from master patient index."
Title: "MPI patient example"
* id = "200"
* active = true
* identifier[0]
  * system = "https://fhir.ee/sid/pid/est/ni"
  * value = "49406240016"
* name[official]
  * use = #official
  * given = "Pauliine"
  * family = "Jänes"

Instance: AHDPatientForTrusteeExample
InstanceOf: AHDPatientForTrustee
Usage: #example
Description: "The PET patient as the PET service returns it: the MPI Patient id, the personal code and the name from MPI. In a response the id is the MPI Patient id."
Title: "PET patient example"
* identifier[0]
  * system = "https://fhir.ee/sid/pid/est/ni"
  * value = "49406240016"
* name
  * use = #official
  * given = "Pauliine"
  * family = "Jänes"

Instance: AHDWitnessFromMPI
InstanceOf: EEMPIPatientVerified
Usage: #example
Description: "Example instance of the patient from master patient index assigned as a witness."
Title: "MPI witness example"
* id = "404"
* active = true
* identifier[0]
  * system = "https://fhir.ee/sid/pid/est/ni"
  * value = "39603161414"
* name[official]
  * use = #official
  * given = "Kristjan"
  * family = "Jõeorg"

Instance: PractitionerExample
InstanceOf: EESPDPractitioner
Usage: #example
Title: "SPD practitioner example"
Description: "Example physician who registers the counselling decision. The data comes from SPD."
* id = "spd-practitioner-example"
* active = true
* identifier[0].system = "https://fhir.ee/sid/pid/est/ni"
* identifier[0].value = "38101010021"
* name[0].family = "Tamm"
* name[0].given[0] = "Katrin"
* telecom[0].system = #phone
* telecom[0].value = "+3726001234"
* telecom[0].use = #work

Instance: OrganizationExample
InstanceOf: EESPDOrganization
Usage: #example
Title: "SPD organization example"
Description: "Example healthcare provider where the counselling takes place. The data comes from SPD."
* id = "spd-organization-example"
* active = true
* name = "Kesklinna Perearstikeskus"
* type.coding.system = "http://terminology.hl7.org/CodeSystem/organization-type"
* type.coding.code = #prov
* type.coding.display = "TTO"
* identifier[0].system = "https://fhir.ee/sid/org/est/br"
* identifier[0].value = "12345678"

Instance: PractitionerRoleExample
InstanceOf: EESPDPractitionerRole
Usage: #example
Title: "SPD practitioner role example"
Description: "Example role of the physician in the healthcare provider, used as the PET author, the counselling decision performer and the invitation requester. The data comes from SPD; the PET service stores the reference with the role's SPD version."
* id = "spd-practitioner-role-example"
* active = true
* practitioner = Reference(PractitionerExample)
* organization = Reference(OrganizationExample)
