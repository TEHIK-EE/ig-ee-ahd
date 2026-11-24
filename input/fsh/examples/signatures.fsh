Instance: AHDSignedBinaryExample
InstanceOf: AHDSignedBinary
Usage: #example
Title: "AHD signed PET container"
Description: "A structural example of the signedBinary parameter of QuestionnaireResponse/$complete: an ASiC-E container whose data file is the signed PET. It has no verifiable signature; the service would reject it with AHD-055. A real container is signed with an Estonian eID by the patient of the PET."
* id = "ahd-signed-binary-example"
* contentType = #application/vnd.etsi.asic-e+zip
* data = "UEsDBBQAAAAAALR8IV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIALR8IV2zYavh6wAAAJgBAAAaAAAAcXVlc3Rpb25uYWlyZXJlc3BvbnNlLmpzb26UkDFPwzAUhP/LzW7SwuYN1IGRAlvVwSSXxMi10+dnRBXy35E3kJAQ693pO90tEOZUpOPLdSYsDoVZfYrReeET85xiJgx8Dws39bubWxicqQ52wSxp8IGwR0yqc7ZtO0xeGrJ1U98+q5ROi3DPwUdfuVXfdCkqo+K0GvBDGbNPEfa4oEiA/Rcr+zGy3/R+9OpCuMLg3YXC+5QCXYRVKVxPBpfvy34puQjbH+s3dw/7z12zbbYwyOq0ZFh06TwHKvsqltc3dlqfEA4Uxq6SH516Rm3rV6uBKzol+SMUXByLG6tDxfoFAAD//wMAUEsBAhQAFAAAAAAAtHwhXYoh+UUfAAAAHwAAAAgAAAAAAAAAAAAAAAAAAAAAAG1pbWV0eXBlUEsBAhQAFAAAAAgAtHwhXbNhq+HrAAAAmAEAABoAAAAAAAAAAAAAAAAARQAAAHF1ZXN0aW9ubmFpcmVyZXNwb25zZS5qc29uUEsFBgAAAAACAAIAfgAAAGgBAAAAAA=="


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
Description: "A structural example of the signedBinary parameter of Task/$complete: an ASiC-E container whose data file is the RelatedPerson signed by the invited person. It has no verifiable signature; the service would reject it with AHD-055. The signed RelatedPerson need not carry the PET reference, the status extension or active; the acceptance sets them."
* id = "ahd-trustee-signed-binary-example"
* contentType = #application/vnd.etsi.asic-e+zip
* data = "UEsDBBQAAAAAAKtiIV2KIflFHwAAAB8AAAAIAAAAbWltZXR5cGVhcHBsaWNhdGlvbi92bmQuZXRzaS5hc2ljLWUremlwUEsDBBQAAAAIAKtiIV2UrmR9KgEAAFwCAAASAAAAcmVsYXRlZHBlcnNvbi5qc29unZHNTsMwEITfZc8JTsuPVF/LGUrLrcrBiidkpdQO9rqiqvLuyGkLCCEkuHlnteNvdo8UEH0KDZ4PA0jTGr0R2BVC9I4KYkuaTGcXVUUF7SCG9JGG4FvuQXpLncgQtVJtx+EKUKazaiMhNZIC7tGyY2Hvsl5KSFEAqseC8CZwkb0jvT1SCj3pP3m9JsRcOMMBZUAcvIv50SLANaCC9qZPWH8I+kifXU1PXw3W5/lsPZtf0zgW/4E6ByyjGEnxgrD0Nn/Y+N3QQ2BprAsyjfAepCUkFDQYYTj5zrg6yWpCyseAE24ZYVpaPETB7gfEyFYNbBWiKMcXDNJ0s6iqeTWrFne3E0TI12bvYsfDZNl4y+7ld/ccZzM1le+x4zLC56zNKeby8YHGeqzHd1BLAQIUABQAAAAAAKtiIV2KIflFHwAAAB8AAAAIAAAAAAAAAAAAAAAAAAAAAABtaW1ldHlwZVBLAQIUABQAAAAIAKtiIV2UrmR9KgEAAFwCAAASAAAAAAAAAAAAAAAAAEUAAAByZWxhdGVkcGVyc29uLmpzb25QSwUGAAAAAAIAAgB2AAAAnwEAAAAA"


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
