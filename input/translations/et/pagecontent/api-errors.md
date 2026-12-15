See leht kirjeldab PET teenuse veavastuseid ja veakoode. Leht on osa [PET FHIR API](api.html) kirjeldusest.

<a id="errors"></a>
### Vead

Vigase sisendi ja täitmata äriloogika reegli korral vastatakse `OperationOutcome`'iga. `issue.details.coding.code` on veakood (süsteem `https://ahd.tehik.ee/issue`); kliendid peavad hindama HTTP olekut ja koodi, mitte teksti. Ootamatu vea korral, ka FHIR-i raamistiku sisese vea korral, vastatakse ilma tehniliste üksikasjadeta veaga HTTP 500 `AHD-001`. Partnerteenuse vea korral vastatakse veaga `AHD-003`, mis nimetab partnerteenuse ning olemasolu korral partneri enda veakoodi ja teksti. Selle teksti identifikaatoriparameetrites asendatakse isikukoodid väärtusega `[REMOVED]` ja tekst lühendatakse 500 märgini. `AHD-009` ja `AHD-038` esinevad ka õnnestunud vastuse hoiatustena, vt [Vastuse hoiatused](api-rules.html#response-warnings).

| Kood | HTTP | Tähendus |
| --- | --- | --- |
| `AHD-001` | 500 | Serveri sisemine viga. |
| `AHD-003` | 500 | Partnerteenuse päring ebaõnnestus. |
| `AHD-004` | 400 | Ressursil puudub FHIR-i profiil. |
| `AHD-005` | 400 | Ressursi FHIR-i profiili ei toetata. |
| `AHD-006` | 400 | Kohustuslik parameeter puudub. |
| `AHD-007` | 400 | Parameeter ei ole lubatud. |
| `AHD-008` | 400 | Parameetril võib olla ainult üks väärtus. |
| `AHD-009` | 403 / hoiatus | Patsiendi terviselugu on suletud. Otsingu Bundle'is on see hoiatus. |
| `AHD-010` | 404 | PETi ei leitud. |
| `AHD-011` | 400 | Patsiendil on juba eeltäidetud või kinnitatud PET. |
| `AHD-012` | 400 | PETi olek ei luba muudatust. |
| `AHD-013` | 400 | Positiivset nõustamise otsust ei ole. |
| `AHD-014` | 400 | PET viitab valele küsimustikule. |
| `AHD-015` | 400 | Kehtivat PETi küsimustikku ei ole. |
| `AHD-016` | 400 | Patsient peab olema täisealine. |
| `AHD-017` | 400 | Patsiendi vanus on teadmata. |
| `AHD-018` | 400 | Patsient peab olema täielikult teovõimeline. |
| `AHD-019` | 400 | PETi muutmisel ei tohi patsient muutuda; sama isiku teine MPI kirje (seotud patsient) on lubatud. |
| `AHD-020` | 400 | Provenance'i sihtmärgi viide ei ole kehtiv. |
| `AHD-021` | 400 | Provenance'i patsient erineb PETi patsiendist. |
| `AHD-022` | 400 | Tunnistaja on lubatud ainult siis, kui autor on tervishoiutöötaja. |
| `AHD-023` | 400 | Tunnistaja peab olema täisealine. |
| `AHD-024` | 400 | Tunnistaja peab olema täielikult teovõimeline. |
| `AHD-025` | 400 | Tunnistaja ei saa olla PETi autor. |
| `AHD-026` | 400 | Tunnistaja ei saa olla PETi patsient. |
| `AHD-027` | 400 | Tunnistajat ei leitud. |
| `AHD-028` | 400 | Patsiendil peab olema Eesti isikukood. |
| `AHD-029` | 400 | Patsient ei saa olla tundmatu isik. |
| `AHD-030` | 400 | Kinnitamisel puudub allkirjastamise viis. |
| `AHD-031` | 400 | Autorist tervishoiutöötaja ei tohi valida digitaalset allkirjastamist. |
| `AHD-032` | 400 | Vastus on lühem kui küsimuse `minLength`. |
| `AHD-033` | 400 | PETi olek ei luba kustutamist. |
| `AHD-034` | 404 | Usaldusisikut ei leitud. |
| `AHD-035` | 400 | Parameetri või elemendi väärtus on vigane; tekstis on loetletud lubatud väärtused. |
| `AHD-036` | 404 | Patsienti ei leitud MPI-st. |
| `AHD-037` | 403 | Autoriseerimise viga. |
| `AHD-038` | hoiatus | Tõlge puudub; antakse eestikeelne tekst. |
| `AHD-039` | 400 | Autorist patsient peab valima digitaalse allkirjastamise. |
| `AHD-040` | 400 | Allkirjastamise aeg on nõustamise otsusest varasem. |
| `AHD-041` | 400 | Patsient ei saa olla iseenda usaldusisik. |
| `AHD-042` | 400 | Nõustamise otsuse aeg on tulevikus. |
| `AHD-043` | 400 | PETi olek ei luba tühistamist. |
| `AHD-044` | 400 | Positiivne nõustamise otsus on juba olemas. |
| `AHD-045` | 400 | Kutse saajat ei leitud. |
| `AHD-046` | 400 | Allkirja patsient erineb usaldusisiku patsiendist. |
| `AHD-047` | 404 | Nõustamise otsust ei leitud. |
| `AHD-048` | 400 | Vastus ei vasta küsimustiku struktuurile. |
| `AHD-049` | 400 | Küsimus ei luba mitut vastust. |
| `AHD-050` | 400 | Kirjutuskaitstud vastust ei saa muuta ega kustutada. |
| `AHD-051` | 400 | Vastus ei vasta küsimustiku väärtuste kogumile. |
| `AHD-052` | 400 | Vastus ei vasta küsimustiku väärtuse tüübile. |
| `AHD-053` | 400 | Küsimuse `enableWhen` tingimus ei ole täidetud. |
| `AHD-054` | 400 | Kohustuslik vastus puudub. |
| `AHD-055` | 400 | Allkiri puudub või on kehtetu. |
| `AHD-056` | 400 | Viimane nõustamise otsus ei ole positiivne. |
| `AHD-057` | 400 | Nõustamise otsuse olek ei luba tühistamist. |
| `AHD-058` | 400 | Nõustamise otsus on seotud PETiga. |
| `AHD-059` | 403 | Nõustamise otsuse registreeris teine asutus. |
| `AHD-060` | 400 | Allkirjastaja ei ole lubatud isik. |
| `AHD-061` | 400 | `onBehalfOf` viide puudub või on kehtetu. |
| `AHD-062` | 400 | Patsiendil ei ole kinnitatud PETi. |
| `AHD-063` | 400 | Patsiendil on juba usaldusisik. |
| `AHD-064` | 400 | Ootel kutse on juba olemas. |
| `AHD-065` | 400 | Usaldusisik ei vasta nõuetele. |
| `AHD-066` | 400 | Usaldusisikut ei leitud MPI-st. |
| `AHD-067` | 400 | Usaldusisik peab olema täisealine. |
| `AHD-068` | 400 | Kutse olek ei luba kustutamist. |
| `AHD-069` | 400 | Usaldusisikul ei ole telefoninumbrit ega e-posti aadressi. |
| `AHD-070` | 404 | Kutset ei leitud. |
| `AHD-071` | 400 | Usaldusisik erineb kutses ja RelatedPerson'is. |
| `AHD-072` | 400 | Encounter'it ei leitud. |
| `AHD-073` | 400 | Usaldusisiku allkirja andmed puuduvad. |
| `AHD-074` | 400 | Operatsiooni kohustuslik parameeter puudub. |
| `AHD-075` | 400 | Anda tuleb täpselt üks operatsiooni kahest parameetrist. |
| `AHD-076` | 400 | Nõustamise otsuse põhjus puudub (eitav otsus) või on liiga lühike. |
| `AHD-077` | 400 | Olemas on hilisem eitav nõustamise otsus. |
| `AHD-078` | 400 | Digitaalne allkirjastaja ei ole PETi patsient. |
| `AHD-079` | 400 | Digitaalne allkirjastaja ei ole usaldusisik. |
| `AHD-080` | 404 | Tunnistajat ei leitud. |
| `AHD-081` | 400 | Tunnistaja kuulub teisele patsiendile. |
| `AHD-082` | 400 | Kinnituse avaldus ei ole kinnitatud. |
| `AHD-083` | 400 | Patsienti ei saa MPI-s isikukoodiks lahendada. |
| `AHD-084` | 400 | Tekstivastus on pikem kui küsimuse `maxLength`. |
| `AHD-085` | 400 | Allkirjastatud PETis on arvutatud allkirjastamise tähtaeg. |
| `AHD-086` | 403 | Patsiendi terviselugu on suletud: tervishoiutöötaja ei saa PETi luua, muuta, kustutada ega kinnitada. |
| `AHD-087` | 405 | API ei toeta teed või interaktsiooni. |
| `AHD-088` | 400 | Paberil allkirjastamise aeg on tulevikus (serveri kellast rohkem kui 10 sekundit ees). |
| `AHD-089` | 400 | Usaldusisiku PETi viide puudub või ei nimeta patsiendi kehtivat kinnitatud PETi (vastuvõtmisel kutse PETi). |
| `AHD-090` | 400 | Nõustamise otsuse põhjus on pikem kui seadistatud vabateksti piirang. |
| `AHD-091` | 400 | Kinnitamise bundle'is või konteineris puudub PETi id või see erineb URL-i id-st. |
| `AHD-092` | 400 | Kehtiv nõustamise otsus takistab uut otsust (`AHD-044` või `AHD-077`), kuid pöörduja ei tohi seda lugeda: tervishoiutöötaja, kui patsiendi terviselugu on suletud. Tekst ei nimeta otsust. |
| `AHD-093` | 400 | Patsient on MPI andmetel surnud (versioonile 1.0.0 järgnevast väljalaskest): PETi ei saa luua, muuta, kinnitada ega salvestamata muudatustega trükkida (`$pdf`) ega nõustamise otsust registreerida. `$validate` annab selle teatena oma HTTP 200 vastuses. |
| `TERM-004` | 500 | PETi vastusel ei ole kuvateksti üheski keeles (lugemine, `$pdf`). |
| `TERM-008` | viga otsingu Bundle'is | Vastuse koodi ei leitud TERM-ist; PETi otsing jätab seda koodi sisaldavad PETid välja. |

`TERM-004` ja `TERM-008` on terminoloogiakliendi koodid, mitte PET teenuse veakataloogi koodid. Teenus tagastab need väljal `issue.details.coding.code` sama süsteemiga `https://ahd.tehik.ee/issue`. `TERM-004` tagastatakse vea OperationOutcome'is (raskusaste `error`, kood `exception`). `TERM-008` tagastatakse ainult päringule `GET /QuestionnaireResponse`, HTTP 200 otsingu Bundle'i OperationOutcome'is `issues` (raskusaste `error`, kood `not-found`); vt [Vastuse hoiatused](api-rules.html#response-warnings).

Raamistiku koodid `FEST_019` (modifikaator, mida parameeter ei toeta) ja `FEST_021` (keha ei saa parsida) tagastatakse koodiga HTTP 400. Kui CapabilityStatement ei deklareeri ressursi jaoks otsinguparameetrit, lükkab raamistik selle tagasi enne teenuse enda kontrolle, samuti koodiga HTTP 400. Kui sellise nimega otsinguparameetrit ressursil ei ole, vastatakse veaga `FEST_024`. Kui see on olemas, kuid deklareerimata, vastatakse veaga `FEST_018`.

#### Päringute piirang

Ühe autenditud kasutaja päringuid piiratakse teenuse igas instantsis, vaikimisi 100 päringuni sekundis kaitstud teedel. Mitme instantsi korral on koondpiirang seega sama mitu korda suurem. Avalikke teid `metadata` ja `OperationDefinition` ei piirata. Ajaaken on fikseeritud: piirang kehtib ühele aknale, nii et akna vahetusel võib lühikese aja jooksul läbi minna kuni kahekordne piirang. Piirangut ületavat päringut ei töödelda. Sellele vastatakse koodiga HTTP 429, päisega `Retry-After` (täissekundid piirangu lähtestamiseni, vähemalt 1) ja `OperationOutcome`'iga, milles on `issue.code` `throttled` ja AHD veakoodi ei ole; vt [näidet](api-examples.html#example-throttled). Klient ootab enne päringu kordamist `Retry-After` aja ära. FIS edastab koodi 429 ja selle päise `Retry-After` kliendile. Kui ressurss kirjutatakse FIS-i kaudu, loeb FIS sama kasutaja nimel AHD-st iga selle viite. Kui piirang keeldub sellisest viite kontrollist, saab klient samuti koodi 429. Iga muu vastuse kui 200 viite kontrollile muudab FIS koodiks 404 (`Referential constraint validation error`). FIS-i kaudu võib üks kliendi päring tekitada sama kasutaja nimel mitu AHD päringut (viidete kontrollid, `_include`, lehed); piirang peab sellega arvestama. Ilma tõendita päringuid ei loeta.
