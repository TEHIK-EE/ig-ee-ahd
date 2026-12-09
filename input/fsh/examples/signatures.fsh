Instance: AHDSignedBinaryExample
InstanceOf: AHDSignedBinary
Usage: #example
Title: "AHD signed PET container"
Description: "A structural example of the signedBinary parameter of QuestionnaireResponse/$complete: an ASiC-E container whose data file is the signed PET. It has no verifiable signature; the service would reject it with AHD-055. A real container is signed with an Estonian eID by the patient of the PET."
* id = "ahd-signed-binary-example"
* contentType = #application/vnd.etsi.asic-e+zip
* data = "UEsDBBQAAAAAALR8IV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIALR8IV1RiXM/5gAAAJkBAAAaAAAAcXVlc3Rpb25uYWlyZXJlc3BvbnNlLmpzb26VkDFPwzAUhP/LzU7SwuYN1IGRAlvVwSSXxMh9Tu1nRFXy35E3kJAQ693pO91dkZhjST1fLgthsS/M6qOI84lPzEuUTBj4ARZuHprtzS0MTlQHe8WS4ugDYQ+YVZdsu26cfWrJzs1D96yp9FoSdxy9+AquetNHUYriuBrwQynZR4E9XFFSgP0XK/tJODSDn7y6EC4weHeh8D7GQCewmgrXo8H5+7RfSs6J3Y/5zd3D7nPbbtoNDLI6LRkWfTwtgcqhiuX1jb3WJxJHJkpfyY9OPUW7+tVq4IrOMf0RCk6m4qbqULF+AVBLAQIUABQAAAAAALR8IV2KIflFHwAAAB8AAAAIAAAAAAAAAAAAAACAAQAAAABtaW1ldHlwZVBLAQIUABQAAAAIALR8IV1RiXM/5gAAAJkBAAAaAAAAAAAAAAAAAACAAUUAAABxdWVzdGlvbm5haXJlcmVzcG9uc2UuanNvblBLBQYAAAAAAgACAH4AAABjAQAAAAA="


Instance: AHDSignatureProvenanceExample
InstanceOf: AHDSignatureProvenance
Usage: #example
Title: "AHD digital signature data"
Description: "The signature data that the service creates on digital confirmation of a PET: the patient as the signer, the signing time taken from the signature and the stored container in entity. In responses target refers to the signed PET version (QuestionnaireResponse/{id}/_history/{version})."
* id = "ahd-signature-provenance-example"
* target = Reference(AHDQuestionnaireResponseExample)
* patient = Reference(AHDPatientExample)
* occurredDateTime = "2026-05-27T09:40:00+03:00"
* agent[0].role.coding = http://terminology.hl7.org/CodeSystem/extra-security-role-type#datasubject
* agent[0].who = Reference(AHDPatientExample)
* entity[0].role = #source
* entity[0].what = Reference(AHDSignedBinaryExample)


Instance: AHDTrusteeSignedBinaryExample
InstanceOf: AHDTrusteeSignedBinary
Usage: #example
Title: "AHD signed trustee container"
Description: "A structural example of the signedBinary parameter of Task/$complete: an ASiC-E container whose data file is the RelatedPerson signed by the invited person. It has no verifiable signature; the service would reject it with AHD-055. The signed RelatedPerson names the PET of the invitation in ahd-questionnaire-response-reference (AHD-089 otherwise); it need not carry the status extension or active, which the acceptance sets."
* id = "ahd-trustee-signed-binary-example"
* contentType = #application/vnd.etsi.asic-e+zip
* data = "UEsDBBQAAAAAAKtiIV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIAKtiIV3crxXqKwEAAF4CAAASAAAAcmVsYXRlZHBlcnNvbi5qc29unZHNTsMwEITfZc8JTsuPVF/LGUrLrcrBiidkpcQO9rqiivLuKGkLCCEkuHlnteNvdgcKiD6FCs/HHqRpi9YI7AYhekcZsSVNprH5qigoow5iSA/UB19zC9J7akT6qJWqGw5XgDKNVTsJqZIUcI+aHQt7N+m5hBQFoHLMCG8CF9k70vuBUmhJ/8nrNSFOhTMckAfE3rs4PWoEuAqU0cG0CdsPQQ/02dX09NVge56frRfLaxrH7D9U54R5FCMpXhjW3k4/Vr7rWwgsjWVGphI+gLSEhIx6Iwwn3yE3J1nNSNM54IRrRpi3Fo9R0P2AGNmqnq1CFOX4gkGablZFsSwWxerudoYI073Zu9hwP1tW3rJ7+d19irObm8q36DiP8FPW6hRz/fhAYzmW4ztQSwECFAAUAAAAAACrYiFdiiH5RR8AAAAfAAAACAAAAAAAAAAAAAAAgAEAAAAAbWltZXR5cGVQSwECFAAUAAAACACrYiFd3K8V6isBAABeAgAAEgAAAAAAAAAAAAAAgAFFAAAAcmVsYXRlZHBlcnNvbi5qc29uUEsFBgAAAAACAAIAdgAAAKABAAAAAA=="


Instance: AHDTrusteeSignatureProvenanceExample
InstanceOf: AHDTrusteeSignatureProvenance
Usage: #example
Title: "AHD trustee digital signature data"
Description: "The signature data that the service creates when the invited person accepts the invitation: the trusted person as the signer with the role datasubject, the signing time taken from the signature and the stored container in entity."
* id = "ahd-trustee-signature-provenance-example"
* target = Reference(AHDTrusteeExample)
* patient = Reference(AHDPatientExample)
* occurredDateTime = "2026-06-01T18:20:00+03:00"
* agent[0].role.coding = http://terminology.hl7.org/CodeSystem/extra-security-role-type#datasubject
* agent[0].who = Reference(AHDTrusteeExample)
* entity[0].role = #source
* entity[0].what = Reference(AHDTrusteeSignedBinaryExample)
