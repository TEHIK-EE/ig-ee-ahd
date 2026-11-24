Instance: AHDWitnessExample
InstanceOf: AHDWitness
Usage: #example
Title: "AHD witness"
Description: "A PET witness as a read by the witness id returns it: the identifiers, name and active come from the witness's MPI record (ahd-witness-identity), and patient is the patient of the PET that names the witness."

* id = "ahd-witness-example"
* active = true


* extension[mpiIdentity].valueReference = Reference(AHDWitnessFromMPI)

* identifier[0].system = "https://fhir.ee/sid/pid/est/ni"
* identifier[0].value = "39603161414"
* patient = Reference(AHDPatientExample)


* name.use = #official
* name.family = "Jõeorg"
* name.given[0] = "Kristjan"