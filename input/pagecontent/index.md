> **NB!** This is a development build and should be considered as “work in progress”. This is not an official product release yet.

This implementation guide describes the advanced healthcare directive (PET, *patsiendi elulõpu tahteavaldus*) service maintained by the Health and Welfare Information Systems Centre (TEHIK). The guide is in English; the names and displays of the Estonian value sets and code systems and the example answers are in Estonian.

The guide describes version 1.0.0 of the PET service.

### Introduction

A PET is a patient's advance directive for the end of life: the person decides in advance which treatments they want or refuse for the time when they can no longer decide for themselves.

### Contents

- [PET FHIR API](api.html): endpoints, authorization, business rules, error codes and request and response examples.
- [Artifacts](artifacts.html): the profiles, extensions, value sets, operations, search parameters and examples.

The main flow:

1. A healthcare worker or the patient pre-fills the PET ([AHD content](StructureDefinition-ahd-content.html), status `in-progress`). The answers follow the PET questionnaire published in QRE.
2. A physician registers the counselling decision ([AHD counselling result](StructureDefinition-ahd-counseling-result.html)).
3. The PET is confirmed: the patient signs it digitally ([signed Binary](StructureDefinition-ahd-signed-binary.html)), or it is signed on paper by the patient or a witness and confirmed by a physician ([signed Bundle](StructureDefinition-ahd-signed-bundle.html)). Each confirmation stores the signature data ([PET signature Provenance](StructureDefinition-ahd-signature-provenance.html)).
4. The patient may get a trusted person: by an invitation ([Task](StructureDefinition-trustee-request-task.html)) that the invited person accepts with a digital signature, or by a paper confirmation of a healthcare worker ([trusted-person signed Bundle](StructureDefinition-ahd-trustee-signed-bundle.html)). The trusted person is a [RelatedPerson](StructureDefinition-ahd-trustee.html) linked to the patient's confirmed PET.

Persons come from MPI and healthcare workers and organisations from SPD; their resources are shown here only as examples.

### Source code and tools

The source of the guide is on [GitHub](https://github.com/TEHIK-EE/ig-ee-ahd). The guide is written in [FHIR Shorthand](https://build.fhir.org/ig/HL7/fhir-shorthand).
