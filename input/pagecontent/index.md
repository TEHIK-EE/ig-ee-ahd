> **NB!** This is a development build and should be considered as “work in progress”. This is not an official product release yet.
>
> **Juhend on arendusjärgus ja seda täiendatakse. Tegu on MUSTANDIGA.**

This implementation guide describes the advanced healthcare directive (PET, *patsiendi elulõpu tahteavaldus*) service maintained by the Health and Welfare Information Systems Centre (TEHIK). The main content is in English; names of local value sets and code systems and some element descriptions are in Estonian.

Käesolev juhend kirjeldab PETi (patsiendi elulõpu tahteavaldus) teenust, mida haldab Tervise ja Heaolu Infosüsteemide Keskus.

### Sissejuhatus

PET on patsiendi elulõpu tahteavaldus: see annab inimesele võimaluse otsustada ette, milliseid ravisekkumisi ta soovib või ei soovi olukorras, kus ta ei ole enam otsusevõimeline.

### Contents

- [PET FHIR API](api.html): endpoints, authorization, business rules, error codes and request and response examples.
- [Artifacts](artifacts.html): the profiles, extensions, value sets, operations, search parameters and examples.

The main flow:

1. A healthcare worker or the patient pre-fills the PET ([AHD content](StructureDefinition-ahd-content.html), status `in-progress`). The answers follow the PET questionnaire published in QRE.
2. A physician registers the counselling decision ([AHD counselling result](StructureDefinition-ahd-counseling-result.html)).
3. The PET is confirmed: the patient signs it digitally ([signed Binary](StructureDefinition-ahd-signed-binary.html)), or it is signed on paper by the patient or a witness and confirmed by a physician ([signed Bundle](StructureDefinition-ahd-signed-bundle.html)). Each confirmation stores the signature data ([PET signature Provenance](StructureDefinition-ahd-signature-provenance.html)).
4. The patient may get a trusted person: by an invitation ([Task](StructureDefinition-trustee-request-task.html)) that the invited person accepts with a digital signature, or by a paper confirmation of a healthcare worker ([trusted-person signed Bundle](StructureDefinition-ahd-trustee-signed-bundle.html)). The trusted person is a [RelatedPerson](StructureDefinition-ahd-trustee.html) linked to the patient's confirmed PET.

Persons come from MPI and healthcare workers and organisations from SPD; their resources are shown here only as examples.

### Arendusvahendid ja lähtekood

Juhendi lähtekood on [GitHubis](https://github.com/TEHIK-EE/ig-ee-ahd). Juhend on koostatud [FHIR Shorthandi](https://build.fhir.org/ig/HL7/fhir-shorthand) abil.
