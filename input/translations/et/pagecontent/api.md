See leht kirjeldab PET (patsiendi elulõpu tahteavaldus) teenuse avalikku FHIR R5 liidest. Paigaldatud keskkonnas on määrav teenuse vastus päringule `GET /ahd/fhir/metadata`.

Leht kirjeldab teenuse versiooni 0.1.7. Keskkonnas, kus töötab veel versioon 0.1.6, ei ole veel keeldumist `AHD-092` (varjatud nõustamise otsus), tervishoiutöötaja rolli viidete kuju `PractitionerRole/spd-{number}` ega küsimustiku versiooni kontrolli, millest tuleb `AHD-014`. Keeldumine `AHD-093` (surnud patsient) ja `$validate` operatsiooni terviseloo kontroll (`AHD-086`) lisanduvad versioonile 1.0.0 järgneva väljalaskega.

### Kirjelduse lehed

- See leht: baas-URL ja päised, autoriseerimine, üldreeglid ja liidese sünkroniseerimine.
- [Ressursid ja interaktsioonid](api-resources.html): kõik toetatud ressursid ja interaktsioonid koos reeglitega.
- [Otsingud, keel ja allkirjastamine](api-rules.html): otsingud, keel ja koodide kuvatekstid, kontaktandmed, paberil ja digitaalne allkirjastamine.
- [Vead](api-errors.html): veavastused, veakoodid ja päringute piirang.
- [Näited](api-examples.html): otspunktide ja näidete vastavus ning üldised näited.
- [PETi näited](api-examples-pet.html): PETi interaktsioonide päringud ja vastused.
- [Muud näited](api-examples-other.html): nõustamise otsus, kutse, usaldusisik, tunnistaja, patsient ja allkirja andmed.

### Baas-URL ja päised

FHIR-i otspunkt asub teenuse kontekstitee all:

```text
https://{environment-host}/ahd/fhir
```

Päringutes ja vastustes kasutatakse vormingut `application/fhir+json`. Bundle'i interaktsioone transaction ja batch ei toetata (`405` `AHD-087`).

Pöördumisi kaitseb upTIS-i turvakiht. Pöördumises peavad olema keskkonna nõutud autoriseerimise ja X-tee jälituse päised.

| Päis | Kasutus |
| --- | --- |
| `Authorization: Bearer {token}` | upTIS-i autoriseerimisteenuse juurdepääsutõend. Nõutud igal teel peale `GET /metadata`, `GET /OperationDefinition` ja `GET /OperationDefinition/{id}`. Masinatevahelise (teenuse) tõendiga keeldutakse kõigil teistel teedel, välja arvatud Integrity teenuse versioonide lugemisel (vt [Versioonide lugemine](#version-reads)). Kui seanss on aegunud või tundmatu, vastatakse koodiga HTTP 401. Kui autoriseerimisteenus ei vasta või annab vea, vastatakse koodiga HTTP 500 `AHD-003`. |
| `Accept-Language` | Kuvatekstide ja küsimuste tekstide keel: `et` (`et-EE`), `en` (`en-US`, `en-GB`) või `ru` (`ru-RU`). Kehtib esimene toetatud keelesilt, muul juhul eesti keel. Vt [Keel ja koodide kuvatekstid](api-rules.html#language-and-code-displays). |
| `Prefer: return=OperationOutcome` | Id järgi lugemisel antakse ressursi asemel vastuse hoiatused. Vt [Vastuse hoiatused](api-rules.html#response-warnings). |
| `Prefer: return=representation` | Loomisel ja muutmisel antakse vastuse kehas salvestatud ressurss; ilma selleta on keha tühi. Vt [Loomise ja muutmise vastused](#create-and-update-responses). |

<a id="create-and-update-responses"></a>
#### Loomise ja muutmise vastused

`POST` ja `PUT` annavad vastuse keha ainult siis, kui päring küsib seda päisega `Prefer`:

- Ilma päiseta `Prefer` (või väärtusega `return=minimal`) on keha tühi. Id ja versioon on päistes: `Location` (loomine, HTTP 201) või `Content-Location` (muutmine, HTTP 200) sisaldab kuju `{type}/{id}/_history/{version}` ja `ETag` sisaldab versiooni kujul `W/"{version}"`; saadetakse ka `Last-Modified`.
- `Prefer: return=representation` annab salvestatud ressursi koos määratud `id` ja `meta.versionId` väärtusega.
- `Prefer: return=OperationOutcome` annab OperationOutcome'i ilma teadeteta.

Nagu lugemisel, peab `return` olema esimese `Prefer` päise ainus eelistus. Kui pärast koma on veel mõni eelistus (`return=representation, handling=strict`), väärtust ei tunta ära. Operatsioonid (`$complete`, `$confirm`, `$cancel`, `$reject`, `$validate`, `$pdf`) päist `Prefer` ei kasuta; igaühele vastatakse koodiga HTTP 200 ja selle operatsiooni juures kirjeldatud väljundiga.

### Autoriseerimine

Iga interaktsioon autoriseeritakse pöörduja rolli järgi; keeldumisel vastatakse koodiga HTTP 403 `AHD-037`. Seejärel rakendab teenus igale pöördumisele oma patsiendi ulatuse ja äriloogika reegleid, nii et ühele pöördujale nähtav ressurss ei ole automaatselt nähtav teisele.

- **Patsient**: inimene ise, kõigi MPI-s seotud identiteetide kaudu.
- **Esindaja**: patsiendi seaduslik esindaja; ainult lugemisõigus.
- **Tervishoiutöötaja**: arst, hambaarst, õde või ämmaemand.
- **Arst**: arsti kvalifikatsiooniga tervishoiutöötaja. Märkega *arst* interaktsioonides keeldutakse kõigist teistest tervishoiutöötajatest, ka hambaarstist.
- **Usaldusisik** ja **kutse saaja**: autendivad end patsiendi rollis. Teenus otsustab oma usaldusisikute andmete järgi, kas pöörduja on mõne teise patsiendi usaldusisik või kutsutu.

| Interaktsioon | Patsient | Esindaja | Tervishoiutöötaja | Usaldusisik, kutse saaja |
| --- | --- | --- | --- | --- |
| `GET /QuestionnaireResponse/{id}`, `GET /QuestionnaireResponse/{id}/_history/{versionId}`, `GET /QuestionnaireResponse` | jah | jah | jah | oma patsiendi kinnitatud PET |
| `GET /QuestionnaireResponse/$pdf`, `POST /QuestionnaireResponse/$pdf` | jah | jah | jah | oma patsiendi kinnitatud PET |
| `POST /QuestionnaireResponse`, `PUT /QuestionnaireResponse/{id}`, `POST /QuestionnaireResponse/$validate` | jah | – | jah | – |
| `DELETE /QuestionnaireResponse/{id}` | jah | – | jah | – |
| `POST /QuestionnaireResponse/$complete`, `POST /QuestionnaireResponse/{id}/$complete` | jah | – | *arst* | – |
| `POST /QuestionnaireResponse/{id}/$cancel` | jah | – | *arst* | – |
| `POST /Observation` | – | – | *arst* | – |
| `GET /Observation` | jah | jah | jah | – |
| `POST /Observation/{id}/$cancel` | – | – | registreerinud asutuse *arst* | – |
| `POST /Task`, `DELETE /Task/{id}` | jah | – | arst, hambaarst, õde või ämmaemand | – |
| `GET /Task` | jah | jah | jah | oma kutsed |
| `POST /Task/{id}/$complete`, `POST /Task/{id}/$reject` | – | – | – | kutsutu |
| `GET /RelatedPerson`, `GET /RelatedPerson/{id}` (usaldusisik) | jah | jah | jah | oma kirje |
| `DELETE /RelatedPerson/{id}` | jah | – | arst, hambaarst, õde või ämmaemand | iseenda |
| `POST /RelatedPerson/$confirm` | – | – | arst, hambaarst, õde või ämmaemand | – |
| `GET /RelatedPerson/{witness id}` | jah | jah | jah | oma patsiendi PETi tunnistaja |
| `GET /Patient/{id}`, `GET /Patient` | jah | jah | jah | oma patsient |
| `GET /Provenance` | jah | jah | jah | oma usaldusisiku allkiri; oma patsiendi kinnitatud PETi allkiri |
| `GET /metadata`, `GET /OperationDefinition`, `GET /OperationDefinition/{id}` | tõendit ei nõuta | | | |

„Jah" patsiendi ja esindaja veerus tähendab patsiendi enda või esindatava patsiendi andmeid; päringu keha ei saa anda juurdepääsu teise patsiendi andmetele (`AHD-037`). Operatsioone peale `$pdf` meetodiga `GET` ei pakuta (`405` `AHD-087`).

Kui teed või interaktsiooni ei ole tabelis, vastatakse koodiga HTTP 405 `AHD-087` (`issue.code` `not-supported`) sõltumata pöörduja õigustest. Selline on näiteks id järgi lugemine, mida API ei paku, Patient'i ajalugu, operatsioon meetodiga `GET`, kirjutamine ressursile, millel seda ei ole, tundmatu ressursitüüp või Bundle'i päring `POST /`. Sellist päringut ei töödelda ega logita. QuestionnaireResponse'i ajalugu samuti ei pakuta, kuid selle teed kuuluvad ressursi lugemisõiguse alla. Kui pöördujal seda õigust ei ole, vastatakse koodiga `403` `AHD-037`; kui õigus on, vastatakse „ei toetata" vastusega ilma koodita `AHD-087`. RelatedPerson'i ajaloo päringule (`GET /RelatedPerson/{id}/_history`) vastatakse koodiga `405` `AHD-087`. FIS-i lüüsi kaudu selline päring teenuseni ei jõua: kui interaktsiooni ei ole teenuse CapabilityStatement'is, vastab FIS ise koodiga HTTP 406 `FEST_020`. Ilma tõendita vastatakse koodiga HTTP 401. Masinatevahelise tõendiga vastatakse kõigil teedel koodiga `403` `AHD-037`, välja arvatud avalikel teedel ja Integrity teenuse versioonide lugemisel.

<a id="version-reads"></a>
#### Versioonide lugemine

`GET /QuestionnaireResponse/{id}/_history/{versionId}` on kättesaadav ülaltoodud tabeli kasutajatele. Versioonide lugemine `GET /Task/{id}/_history/{versionId}`, `GET /RelatedPerson/{id}/_history/{versionId}` (usaldusisik) ja `GET /Observation/{id}/_history/{versionId}` on kättesaadav ainult Integrity teenusele, mis valideerib registreeritud versioone. Kõigile teistele pöördujatele, ka mis tahes õigustega kasutajale, vastatakse koodiga `405` `AHD-087`. Integrity teenus loeb ka PETi versioone. Selle seansis peavad olema ainult teenuse roll ja Integrity õigus. Kui teenuse seansis õigust ei ole, vastatakse koodiga `405` `AHD-087`. Kui seansis on teenuse roll koos mõne teise rolliga, vastatakse koodiga `403` `AHD-037`. Integrity teenus saab versiooni nii, nagu see salvestati: ilma tõlgete, hoiatuste ja allkirjastamise tähtajata ning ilma patsiendi ulatuse kontrollita. Usaldusisiku versioonis ei ole MPI identifikaatoreid, nime, kontakte ega seose kuvateksti. Tundmatu versiooni korral vastatakse ressursi „ei leitud" koodiga (`AHD-010`, `AHD-070`, `AHD-034`, `AHD-047`). `GET /Task/{id}` ja `GET /Observation/{id}` ei pakuta (`405` `AHD-087`), kuigi CapabilityStatement deklareerib nende tüüpide jaoks interaktsiooni `read`.

### Üldreeglid

- Lugemine, otsing, loomine, muutmine, kustutamine ja operatsioonid autoriseeritakse eraldi. Ühele pöördujale nähtav ressurss ei ole automaatselt nähtav teisele.
- Päringuparameetrite nimed ja väärtused peavad olema korrektselt protsendikodeeritud UTF-8. Märk `%` saadetakse kujul `%25`. Kui päringustringi ei saa dekodeerida (`%` järel ei ole kahte kuueteistkümnendnumbrit või baidid ei ole UTF-8), vastatakse igas otspunktis pärast autoriseerimist veaga `400` `AHD-035`, mis nimetab parameetri. Sellist parameetrit ei jäeta kunagi tähelepanuta.
- Patsiendi viited lahendatakse pöörduja seansi ja MPI identiteetide järgi, ka seotud identiteetide järgi. Päringu keha ei saa anda juurdepääsu teise patsiendi andmetele (`AHD-037`).
- Kui tervishoiutöötaja seansis on patsiendi kontekst (seansis avatud patsient), loeb, otsib, kustutab ja tühistab ta ainult selle patsiendi andmeid, sh MPI-s patsiendiga seotud isikute kaudu. Need andmed on PET, nõustamise otsused, kutsed, usaldusisikud, tunnistaja ja allkirja andmed. Teise patsiendi andmete korral vastatakse nagu kirjutamisel veaga `403` `AHD-037`, välja arvatud `RelatedPerson/$confirm`, millele vastatakse veaga `AHD-071`. Patsiendi kontekstita tervishoiutöötaja seansi korral võrdlust ei tehta.
- PETi patsiendi, tunnistaja ja kutse saaja isikutüüp, vanus ja teovõime loetakse isiku MPI primaarkirjest. Kui isikul on seotud identiteedid ja MPI ei nimeta ühte primaarkirjet, vastatakse veaga `AHD-003` ja midagi ei salvestata. Tühja teovõime vastuse korral loetakse isik täielikult teovõimeliseks.
- Tervishoiutöötajast autor salvestatakse ja tagastatakse koos PractitionerRole'i versiooniga: `QuestionnaireResponse.author`, `Observation.performer` ja `Task.requester` tagastatakse kujul `PractitionerRole/{id}/_history/{version}`, ka siis, kui päringus versiooni ei olnud. Päringus nimetatud versioon salvestatakse muutmata, muul juhul salvestatakse rolli kehtiv SPD versioon. Ilma versioonita salvestatud viide tagastatakse nii, nagu see salvestati. See kehtib päringutele POST ja PUT `QuestionnaireResponse`, `$complete`, `$validate`, POST `Observation` ja POST `Task`:
  - kui `_history` osa ei ole täisarv või versioon ei ole vahemikus 1–32767, vastatakse veaga `AHD-035`;
  - patsiendi viites ei tohi olla `_history` osa (`AHD-035`);
  - kui SPD ei anna rolli kohta numbrilist versiooni, vastatakse veaga `AHD-003`.
- Kinnitamine ja tühistamine loovad uued versioonid; allkirjastatud versioone kunagi üle ei kirjutata.
- Õnnestunud loomisele vastatakse koodiga HTTP 201 ja päisega `Location`, muutmisele ja lugemisele koodiga HTTP 200. Loomise ja muutmise vastuses on salvestatud ressurss ainult päise `Prefer: return=representation` korral, vt [Loomise ja muutmise vastused](#create-and-update-responses). Tingimuslikku loomist ei toetata: kui päringus `POST /QuestionnaireResponse`, `POST /Observation` või `POST /Task` on päis `If-None-Exist`, vastatakse veaga `AHD-007`. Õnnestunud kustutamisele vastatakse koodiga HTTP 204 ilma kehata, õnnestunud `$cancel` päringule koodiga HTTP 200 ilma kehata.
- Kui päringus nimetatud patsienti ei saa MPI-s lahendada Eesti ega välisriigi isikukoodiks, vastatakse veaga `AHD-083`.
- Vastus tüübiga `string` või `text` ei tohi olla pikem kui küsimuse `maxLength` (`AHD-084`). See kehtib loomisel, muutmisel, `$complete` ja `$validate` päringus ning `$pdf` päringus parameetriga `questionnaireResponse`. Arvesse lähevad kõik märgid, ka tühikud ja reavahetused; kui küsimusel ei ole `maxLength` väärtust, ülempiiri ei ole. Minimaalses pikkuses (`AHD-032`, laiend `minLength`) loetakse ainult tähti ja seda kontrollitakse `$complete` ja `$validate` päringus.
- Küsimuse tasandi PETi vigades (`AHD-032`, `AHD-048` kuni `AHD-054`, `AHD-082`, `AHD-084`) on `issue.expression` küsimuse FHIRPath-avaldisega, näiteks `QuestionnaireResponse.repeat(item | answer.item).where(linkId='pet-indication')`. Ülakoma ja kurakaldkriips väärtuses `linkId` märgistatakse kurakaldkriipsuga. Puuduva kohustusliku vastuse korral (`AHD-054`) küsimust vastuses ei ole, nii et klient kasutab avaldises olevat `linkId` väärtust.
- Kui küsimus asub vastuse all ja selle `enableWhen` viitab ülemküsimusele, hinnatakse küsimust ainult selle vastuse suhtes. Seega kuulub vabateksti vastus „muu" ainult valikule „muu". Teise vastuse all vastatakse sellele veaga `AHD-053`. Kui alamküsimus on kohustuslik ja valikul „muu" vabateksti vastust ei ole, vastatakse kinnitamisel ja `$validate` päringule veaga `AHD-054`.

### Liidese sünkroniseerimine

PET teenus ja see rakendusjuhend avaldavad samad profiilid, laiendid ja kanoonilised definitsioonid. Ressursid:

- PET: [AHD sisu](StructureDefinition-ahd-content.html), laienditega [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html), [`ahd-signature-deadline`](StructureDefinition-ahd-signature-deadline.html) ja [`ahd-witness-reference`](StructureDefinition-ahd-witness-reference.html)
- Nõustamise otsus: [AHD nõustamise tulemus](StructureDefinition-ahd-counseling-result.html)
- Usaldusisiku kutse: [Usaldusisiku taotluse Task](StructureDefinition-trustee-request-task.html)
- Usaldusisik: [AHD usaldusisik](StructureDefinition-ahd-trustee.html), laienditega [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html) ja [`ahd-trustee-status`](StructureDefinition-ahd-trustee-status.html)
- PETi tunnistaja: [AHD tunnistaja](StructureDefinition-ahd-witness.html), laiendiga [`ahd-witness-identity`](StructureDefinition-ahd-witness-identity.html)
- PETi patsient: [AHD patsient usaldusisikule](StructureDefinition-ahd-patient-for-trustee.html)
- Allkirjad: [PETi allkirja Provenance](StructureDefinition-ahd-signature-provenance.html), [Usaldusisiku allkirja Provenance](StructureDefinition-ahd-trustee-signature-provenance.html), [PETi allkirjastatud Bundle](StructureDefinition-ahd-signed-bundle.html), [Usaldusisiku allkirjastatud Bundle](StructureDefinition-ahd-trustee-signed-bundle.html), [PETi allkirjastatud Binary](StructureDefinition-ahd-signed-binary.html), [Usaldusisiku allkirjastatud Binary](StructureDefinition-ahd-trustee-signed-binary.html) ja allkirjastaja rolli väärtuste kogum [`ahd-signer-role-vs`](ValueSet-ahd-signer-role-vs.html)

Operatsioonid ja kohandatud otsinguparameetrid:

- [PETi kinnitamine](OperationDefinition-ahd-complete.html)
- [PETi tühistamine](OperationDefinition-ahd-cancel.html)
- [PETi PDF-i päring](OperationDefinition-ahd-pdf.html)
- [PETi valideerimine](OperationDefinition-ahd-validate.html)
- [Nõustamise otsuse tühistamine](OperationDefinition-ahd-observation-cancel.html)
- [Usaldusisiku kutse vastuvõtmine](OperationDefinition-ahd-task-complete.html)
- [Usaldusisiku kutsest keeldumine](OperationDefinition-ahd-task-reject.html)
- [Usaldusisiku kinnitamine](OperationDefinition-ahd-trustee-confirm.html)
- [Viimane nõustamise otsus](SearchParameter-ahd-counseling-last.html)
- [Otsing PETi id järgi](SearchParameter-ahd-questionnaire-response-id.html)
- [Usaldusisikud oleku järgi](SearchParameter-ahd-trustee-status.html)

Teenus annab samad kaheksa operatsiooni definitsiooni ka päringuga [`GET /OperationDefinition`](api-resources.html#operationdefinition-operation-contracts).

Iga muudatus teenuse `CapabilityStatement`'is, nendes vastavusressurssides, otspunktide reeglites või näidetes tuleb kajastada nendel lehtedel ja avaldada juhendis uuesti.
