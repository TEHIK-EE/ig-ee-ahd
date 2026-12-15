> **NB!** See on arendusversioon ja seda tuleb käsitada pooleliolevana. See ei ole veel ametlik väljalase.

See rakendusjuhend kirjeldab patsiendi elulõpu tahteavalduse (PET) teenust, mida haldab Tervise ja Heaolu Infosüsteemide Keskus (TEHIK). Juhend on inglise ja eesti keeles; Eesti väärtuste kogumite ja koodisüsteemide nimed ja kuvatekstid ning näidete vastused on eesti keeles.

Juhend kirjeldab PET teenuse versiooni 1.0.0.

### Sissejuhatus

PET on patsiendi eelnevalt antud tahteavaldus elulõpu kohta: inimene otsustab ette, milliseid ravivõtteid ta soovib või millest keeldub ajaks, mil ta ise enam otsustada ei saa.

### Sisu

- [PET FHIR API](api.html): otspunktid, autoriseerimine, äriloogika reeglid, veakoodid ning päringute ja vastuste näited.
- [Artefaktid](artifacts.html): profiilid, laiendid, väärtuste kogumid, operatsioonid, otsinguparameetrid ja näited.

Põhivoog:

1. Tervishoiutöötaja või patsient eeltäidab PETi ([AHD sisu](StructureDefinition-ahd-content.html), olek `in-progress`). Vastused järgivad QRE-s avaldatud PETi küsimustikku.
2. Arst registreerib nõustamise otsuse ([AHD nõustamise tulemus](StructureDefinition-ahd-counseling-result.html)).
3. PET kinnitatakse: patsient allkirjastab selle digitaalselt ([allkirjastatud Binary](StructureDefinition-ahd-signed-binary.html)) või patsient või tunnistaja allkirjastab selle paberil ja arst kinnitab ([allkirjastatud Bundle](StructureDefinition-ahd-signed-bundle.html)). Iga kinnitamisega salvestatakse allkirja andmed ([PETi allkirja Provenance](StructureDefinition-ahd-signature-provenance.html)).
4. Patsient võib saada usaldusisiku: kutsega ([Task](StructureDefinition-trustee-request-task.html)), mille kutsutu võtab vastu digitaalse allkirjaga, või tervishoiutöötaja paberkinnitusega ([usaldusisiku allkirjastatud Bundle](StructureDefinition-ahd-trustee-signed-bundle.html)). Usaldusisik on [RelatedPerson](StructureDefinition-ahd-trustee.html), mis on seotud patsiendi kinnitatud PETiga.

Isikud tulevad MPI-st ning tervishoiutöötajad ja asutused SPD-st; nende ressursse näidatakse siin ainult näidetena.

### Lähtekood ja tööriistad

Juhendi lähtekood on [GitHubis](https://github.com/TEHIK-EE/ig-ee-ahd). Juhend on kirjutatud keeles [FHIR Shorthand](https://build.fhir.org/ig/HL7/fhir-shorthand).
