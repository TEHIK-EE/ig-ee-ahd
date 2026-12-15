See leht kirjeldab PET teenuse mitme interaktsiooni ühiseid reegleid: otsingud, keel, kontaktandmed ja allkirjastamine. Leht on osa [PET FHIR API](api.html) kirjeldusest.

<a id="searches"></a>
### Otsingud

Need reeglid kehtivad Observation'i, Task'i, RelatedPerson'i, Provenance'i ja Patient'i otsingutele. PETi otsingul on oma juhtparameetrid, need on loetletud lehel [Ressursid ja interaktsioonid](api-resources.html#questionnaireresponse-pet).

- Juhtparameetritena aktsepteeritakse ainult `_count`, `_page`, `_format` ja `_pretty`. Kui ressurss parameetreid `_sort`, `_summary`, `_elements`, `_contained`, `_containedType`, `_include` ja `_revinclude` ei loetle, vastatakse neile veaga `AHD-007`. Sama veaga vastatakse modifikaatoriga lehitsemisparameetrile (`_count:x`). Kui `_include` või `_revinclude` väärtust ei ole ressursi juures loetletud, vastatakse veaga `AHD-035`.
- Kui `_count` või `_page` on vigane või lubatud vahemikust väljas, vastatakse veaga `AHD-035`; teisele väärtusele vastatakse veaga `AHD-008`. Puuduva kohustusliku parameetri korral vastatakse veaga `AHD-006`.
- Observation'i, RelatedPerson'i ja Patient'i otsingus on `_profile` kohustuslik, ka teenuse otsekasutusel; puuduva `_profile` korral vastatakse veaga `AHD-006`. PETi otsingus on see valikuline, kuid antud väärtusele kehtivad samad reeglid. Veaga `AHD-035` vastatakse järgmistele väärtustele: tühi või versiooniga (`url|version`) `_profile`, komadega eraldatud loend (ka siis, kui selles on õige profiil) ja mõni muu profiil kui see, mida otsing tagastab. Korduvale `_profile` parameetrile vastatakse veaga `AHD-008`. Modifikaatorile, näiteks `_profile:below`, vastatakse veaga `FEST_019`. Päist `Accept-Profile` ei arvestata; kasutage parameetrit `_profile`.
- Kontrollide järjekord: otsitavat patsienti või ressurssi nimetavad parameetrid kontrollitakse enne autoriseerimist. Need on puuduv kohustuslik parameeter (`AHD-006`), keelatud parameeter või modifikaator (`AHD-007`) ning parameetrite `patient`, `patient.identifier` ja `_id` väärtused (`AHD-008`, `AHD-035`, `AHD-036`). PETi, Observation'i ja Patient'i otsingus kontrollitakse teisi parameetreid pärast autoriseerimist: `_count`, `_page`, `status`, `_lastUpdated`, `last`, `_profile` ning PETi otsingus `_sort`, `_summary` ja `_revinclude`. Seega saab pöörduja, kellel ei ole juurdepääsu patsiendile, autoriseerimisvea, mitte parameetri vea. Autoriseerimisviga on `403` `AHD-037` või `404` `AHD-036`, kui autoriseerimine nõuab tuntud patsienti või PETi. Task'i, RelatedPerson'i ja Provenance'i otsingus valivad parameetrid ka pöörduja vaate (kutse saaja, usaldusisik või PETi allkiri). Seetõttu kontrollitakse neid enne autoriseerimist, välja arvatud RelatedPerson'i otsingu `_profile`.
- Otsinguviites on id kujul `ahd-{number}`, nagu parameetris `_id`. See kehtib Provenance'i parameetrile `target`, Task'i parameetrile `requestedperformer-reference` ja RelatedPerson'i parameetri `identifier` kujule `RelatedPerson/{id}`. Kui viide teenuse ressursile (`QuestionnaireResponse`, `RelatedPerson`, `Task`, `Observation`, `Provenance` või `Binary`) või paljas id on muul kujul (näiteks `ahd123`, `xyz123` või `witness-1`), vastatakse veaga `400` `AHD-035`. Kui korrektse kujuga id ei nimeta ühtegi kirjet, on tulemus tühi. MPI id-de, isikukoodide ja muude identifikaatorite kuju ei kontrollita.
- Kui MPI ei tunne parameetri `patient` MPI id-d, vastatakse veaga `404` `AHD-036`. Kui Task'i, RelatedPerson'i ja Provenance'i otsingus ei vasta `patient.identifier` ühelegi patsiendile, on tulemus tühi.
- `total` on kõigi vastete arv. Otsingu tulemuses (searchset) on lingid `self`, `first` ja `last` ning olemasolu korral `previous` ja `next`. Väärtusega `_count=0` linke ei ole. Kaasatud ressursid katavad ainult tagastatud lehe kirjeid.

<a id="language-and-code-displays"></a>
### Keel ja koodide kuvatekstid

PETi lugemisele, otsingule ja `$pdf` päringule vastatakse päises `Accept-Language` antud keeles. `QuestionnaireResponse.language` seatakse sellele keelele ja kodeeritud vastuste kuvatekstid lahendatakse selles keeles. Iga küsimuse tekst (`item.text`) on küsimuse koodi TERM-i kuvatekst. Kui küsimusel ei ole koodi või TERM-i kuvateksti, antakse küsimustiku tekst. Kui küsimustikku ei saa laadida, antakse lugemisel ja otsingul salvestatud tekstid. Versiooniga kodeeringud säilitavad salvestatud kuvatekstid. `_summary=true` korral kuvatekste ei lahendata.

RelatedPerson'i lugemisel ja otsingul ning `_include=Provenance:target:RelatedPerson` kirjetes on `relationship.coding.display` samas keeles. Kuvatekst tuleb väärtuste kogumist `https://fhir.ee/ValueSet/isiku-seos-patsiendiga`; muus osas tagastatakse salvestatud kodeering muutmata. Provenance'i allkirjastaja roll (`agent.role`) tagastatakse ainult süsteemi ja koodiga.

Tõlge puudub, kui TERM-is ei ole koodi nimetust küsitud keeles. Sel juhul:

- antakse eestikeelne kuvatekst koos hoiatusega `AHD-038`. Sama kehtib siis, kui TERM-i päring inglise või vene keeles ebaõnnestub;
- kui ka eestikeelset kuvateksti ei saa või eesti keele päring ebaõnnestub, vastatakse veaga `AHD-003` (HTTP 500);
- kui PETi vastusel ei ole kuvateksti üheski keeles, jäetakse lugemisel ja `$pdf` päringus alles salvestatud kuvatekst, kui see on olemas; muul juhul vastatakse veaga `TERM-004`. Otsingus jäetakse selline PET välja ja antakse viga `TERM-008` (vt allpool). Kui seose koodil ei ole eestikeelset kuvateksti, tagastatakse see ilma kuvatekstita.

`$pdf` asendab eestikeelse kuvateksti samamoodi, kuid hoiatusi selles olla ei saa.

<a id="response-warnings"></a>
#### Vastuse hoiatused

`AHD-038` raskusaste on `warning`, kood `informational` ja tekst „Translation for code {code} is missing; the Estonian text is returned in {id}". `{code}` on kujul `system|code`. `{id}` loetleb ressursid, milles kood on, näiteks `QuestionnaireResponse/{id}` või `RelatedPerson/{id}`. Iga koodi kohta antakse vastuses üks hoiatus.

- Otsingutes (`GET /QuestionnaireResponse`, `GET /RelatedPerson`, `GET /Provenance`, ka kaasatud kirjed) antakse hoiatused otsingu Bundle'i OperationOutcome'is `issues`. Samamoodi antakse teised Bundle'i hoiatused, näiteks `GET /Observation` hoiatus `AHD-009`. Vt [näidet](api-examples-pet.html#example-search-warnings).
- Id järgi lugemisel (`GET /QuestionnaireResponse/{id}`, `GET /QuestionnaireResponse/{id}/_history/{versionId}`, `GET /RelatedPerson/{id}`) antakse ressurss ilma hoiatusteta. Päisega `Prefer: return=OperationOutcome` on HTTP 200 vastuse kehas hoopis OperationOutcome; `return` peab olema esimese `Prefer` päise ainus eelistus. Selle `id` on loetud ressursi id. Selle teated on hoiatused `AHD-038` või üks `information` teade tekstiga `All OK`. Sellel vastusel ei ole päiseid `ETag`, `Last-Modified` ega `Content-Location` ja sellel on päis `Vary: Prefer, Accept-Language`. Kui on vaja nii ressurssi kui ka hoiatusi, tehke kaks päringut. Vt [näidet](api-examples-pet.html#example-read-warnings).

PETi otsingus antakse ka viga `TERM-008` iga vastuse koodi kohta, mida TERM eesti keeles ei tunne, mis tahes päringu keeles. Sellise koodiga PETid jäetakse kirjetest välja ja `_revinclude=Provenance:target` ei anna nende allkirju. Seetõttu võib lehel olla vähem kirjeid kui `_count`, kuid `total` loeb kõik vasted. Mis tahes muu TERM-i vea korral lõpetatakse otsing veaga `AHD-003`.

<a id="trusted-person-contact-details"></a>
### Usaldusisiku kontaktandmed

`RelatedPerson/$confirm` päringus ja kutse vastuvõtmisel (`Task/{id}/$complete`) ei arvesta teenus RelatedPerson'is saadetud nime, telefoninumbrit ega e-posti aadressi ega salvesta neid eraldi. Allkirjakonteiner salvestatakse muutmata, nii et selles olevad andmed jäävad sinna. Nimi ja kontaktid loetakse MPI-st. Kui MPI-s ei ole usaldusisiku telefoninumbrit ega e-posti aadressi, vastatakse veaga `AHD-069`, ka siis, kui päringus see oli. Salvestage kontaktandmed MPI-sse enne päringu saatmist.

<a id="paper-signing"></a>
### Paberil allkirjastamine

`$complete` ja `$confirm` parameeter `bundle` on collection-tüüpi Bundle kahe kirjega: allkirjastatud ressurss ja selle allkirja Provenance.

- Bundle deklareerib PETi puhul profiili [`ahd-signed-bundle`](StructureDefinition-ahd-signed-bundle.html) või usaldusisiku puhul profiili [`ahd-trustee-signed-bundle`](StructureDefinition-ahd-trustee-signed-bundle.html). Kui profiil puudub, vastatakse veaga `AHD-004`; kui profiil on muu, vastatakse veaga `AHD-005`. Deklareeritud profiil nõuab välja `timestamp` ja täpselt kahte allpool kirjeldatud kirjet. Kui kirje puudub või ei vasta oma lõigule (slice), on see profiili rikkumine (HTTP 400).
- Provenance deklareerib täpselt ühe profiili: PETi puhul `https://fhir.ee/ahd/StructureDefinition/ahd-signature-provenance` (puudumisel `AHD-004`) või usaldusisiku puhul `ahd-trustee-signature-provenance`.
- Keha valideeritakse deklareeritud profiilide vastu enne operatsiooni käivitamist. Profiili rikkumisele, ka muule deklareeritud Provenance'i profiilile, vastatakse koodiga HTTP 400 ja valideerimise teadetega. Profiil nõuab ühte `target`, ühte `agent`, `patient` ja `occurred[x]` elementi. `agent.role` nõuab ühte kodeeringut väärtuste kogumist [`ahd-signer-role-vs`](ValueSet-ahd-signer-role-vs.html) (`datasubject` või `legal`). Profiiliga välistatud elemendid, näiteks `recorded`, `signature` ja `agent.type`, peavad puuduma.
- `target` peab viitama allkirjastatud ressursile (`AHD-020`). Provenance'i patsient peab olema PETi patsient (`AHD-021`) või usaldusisiku patsient (`AHD-046`).
- `agent.who` peab olema lubatud allkirjastaja (`AHD-060`). Tunnistajata PETi allkirjastab ainult patsient rolliga `datasubject`. Tunnistajaga PETi allkirjastab ainult PETis nimetatud tunnistaja; `onBehalfOf` väärtus on patsient (`AHD-061`) ja roll `legal`. Kui sellise PETi allkirjastab patsient, vastatakse veaga `AHD-060`. Usaldusisiku puhul allkirjastab usaldusisik.
- `occurredDateTime` on allkirjastamise aeg, mille määrab kliendi süsteem. Profiilid nõuavad seda, nii et puuduv aeg on profiili rikkumine (HTTP 400). Kui PETi puhul on antud kuupäev, ajavööndi nihketa aeg või nõustamise otsusest varasem aeg, vastatakse veaga `AHD-040`. Kui aeg on serveri kellast rohkem kui 10 sekundit ees, vastatakse mõlemal teel veaga `AHD-088`, seega peab kliendi süsteemi kell olema sünkroniseeritud. `Bundle.timestamp` on profiiliga nõutud, kuid muuks ei kasutata.
- Paberil allkirjastatud PETis on `ahd-signed-digitally` = `false` ja autor on tervishoiutöötaja; vt [PETi kinnitamine](api-resources.html#pet-confirmation).

<a id="digital-signing"></a>
### Digitaalne allkirjastamine

PETi digitaalsel kinnitamisel ja kutse vastuvõtmisel antakse parameetris `signedBinary` ASiC-E konteiner. Binary deklareerib PETi puhul profiili [`ahd-signed-binary`](StructureDefinition-ahd-signed-binary.html) või usaldusisiku puhul profiili [`ahd-trustee-signed-binary`](StructureDefinition-ahd-trustee-signed-binary.html) (puudumisel `AHD-004`, muu profiili korral `AHD-005`). `Binary.contentType` peab olema `application/vnd.etsi.asic-e+zip`. Profiil fikseerib väärtuse, seega on muu väärtus profiili rikkumine (HTTP 400). Teenus kontrollib konteineri allkirju upTIS-i allkirjade valideerimise teenusega. Kui valideerimisteenus ei ole kättesaadav või annab vea, vastatakse veaga `AHD-003`.

Kui konteineris ei ole allkirja või allkiri on kehtetu või kontrollimatu, vastatakse veaga `AHD-055`. Sama veaga vastatakse, kui konteinerit ei saa lugeda, see on suurem kui 10 MiB või selles on rohkem kui 100 zip-kirjet. Sama veaga vastatakse ka siis, kui selles ei ole täpselt oodatud ressurss ja kõige rohkem üks PDF. Andmefail, mis ei ole PDF, on allkirjastatud ressurss (QuestionnaireResponse või RelatedPerson). Valikuline PDF on kujutis, mille isik allkirjastas; see salvestatakse koos konteineriga, kuid seda ei tõlgendata.

Iga allkirjastaja peab olema isik ise: PETi puhul PETi patsient (`AHD-078`) ja kutse puhul kutsutud usaldusisik (`AHD-079`). Allkirjastaja tuvastatakse sertifikaadi subjekti väljal `serialNumber` oleva Eesti isikukoodi järgi (`PNOEE-{code}`), mida võrreldakse isiku MPI-s seotud identiteetidega. Kui kaasallkirjastaja on keegi teine või sertifikaadis ei ole Eesti isikukoodi, reegel ei ole täidetud. Kui allkirja sertifikaadil ei ole subjekti välja `serialNumber` (e-tempel), seda allkirja ei kontrollita. Kui konteineri ainsad allkirjad on e-templid, vastatakse veaga `AHD-003`.

Allkirjastatud ressurss peab deklareerima oma profiili (`ahd-content` või `ahd-trustee`; puudumisel `AHD-004`, muu profiili korral `AHD-005`) ja see valideeritakse selle vastu (HTTP 400 koos valideerimise teadetega). Allkirjastatud PETis peab olema `ahd-signed-digitally` = `true` (muul juhul `AHD-055`) ja `status` `in-progress` või `completed` (muul juhul `AHD-035`). Selles ei tohi olla arvutatud laiendit [`ahd-signature-deadline`](api-resources.html#signature-deadline) (`AHD-085`). Konteiner lükatakse tagasi, mitte ei puhastata, sest see salvestatakse muutmata. Allkirjastatud usaldusisikus peab olema kutse PETi viide (muul juhul `AHD-089`). Vastuvõtmine seab selle olekuks `completed` ja välja `active` väärtuseks `true`.

Allkirjastamise aeg võetakse allkirjast (usaldusväärne OCSP või ajatempli aeg, muul juhul väidetud aeg) ja sellest saab loodud Provenance'i `occurredDateTime`. PETi puhul ei tohi see olla nõustamise otsusest varasem (`AHD-040`, ka siis, kui allkirjal aega ei ole). Kui kutse allkirjal aega ei ole, kasutatakse serveri aega. Kui kontrollitud konteineri salvestamine ebaõnnestub, vastatakse veaga `AHD-003` ja midagi ei kinnitata.
