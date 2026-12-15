See leht loetleb PET teenuse ressursid ja interaktsioonid koos reeglitega. Leht on osa [PET FHIR API](api.html) kirjeldusest.

### Toetatud ressursid ja interaktsioonid

#### QuestionnaireResponse (PET)

Profiil: [AHD sisu](StructureDefinition-ahd-content.html)

PET nimetab väljal `questionnaire` PETi küsimustiku koos selle äriversiooniga, näiteks `https://fhir.ee/qre/Questionnaire-AHD|1.1.0`. Profiil versiooni ei fikseeri: teenus aktsepteerib versiooni, mis kehtib QRE-s päringu ajal. Igale muule versioonile vastatakse veaga `400` `AHD-014`, mis nimetab kehtiva versiooni; `$validate` annab selle `AHD-014` teatena oma HTTP 200 vastuses. Kui QRE-s hakkab kehtima küsimustiku uus versioon, saadavad kliendid alates sellest hetkest uut versiooni. Varasema versiooniga eeltäidetud PET saadetakse uuesti uue versiooniga, enne kui seda saab salvestada või kinnitada. Varasemate versioonidega salvestatud PETid jäävad loetavaks.

Küsimustikku, profiile ja seda juhendit versioonitakse eraldi. Küsimustiku uus versioon ei nõua profiili muudatust ega teenuse uut väljalaset; küsimustik avaldatakse küsimustike registris (QRE), mitte selles juhendis. Muudetud profiil tuleb koos teenuse uue väljalaskega ja vähemalt juhendi uue alamversiooniga (minor); ühilduvust rikkuv muudatus tõstab põhiversiooni (major).

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `GET /QuestionnaireResponse/{id}` | PETi kehtiva versiooni lugemine (UC-AHD-052). | Tundmatu id: `404` `AHD-010`. Teise patsiendi PET: `403` `AHD-037`. Kui tervishoiutöötaja loeb tühistatud (`entered-in-error`) PETi, vastatakse veaga `403` `AHD-037`. Kui tervishoiutöötaja loeb eeltäidetud PETi patsiendil, kelle terviselugu on suletud, vastatakse veaga `403` `AHD-009`. |
| `GET /QuestionnaireResponse/{id}/_history/{versionId}` | PETi kindla versiooni lugemine (UC-AHD-052). | Mõlemad id-d on kohustuslikud. Tundmatu või kustutatud PET või versioon: `404` `AHD-010`. Integrity teenus loeb salvestatud versiooni, vt [Versioonide lugemine](api.html#version-reads). |
| `POST /QuestionnaireResponse` | Eeltäidetud PETi loomine (UC-AHD-050). | `status` peab olema `in-progress`. Keha valideeritakse deklareeritud profiili vastu (`400` koos valideerimise teadetega). Seejärel kontrollitakse patsiendi ulatust (`AHD-037`), olekut (`AHD-035`), profiili (`AHD-004`, `AHD-005`), küsimustikku (`AHD-014`, `AHD-015`), tervishoiutöötaja patsiendi terviselugu (`403` `AHD-086`, kui see on suletud) ja sisu. Kui patsiendil või temaga seotud isikul on juba eeltäidetud või kinnitatud PET, vastatakse veaga `AHD-011`. Kui patsient on MPI andmetel surnud, vastatakse veaga `AHD-093` (versioonile 1.0.0 järgnevast väljalaskest). |
| `PUT /QuestionnaireResponse/{id}` | Eeltäidetud PETi muutmine (UC-AHD-050). | Tee id ja keha `id` peavad kattuma. Tundmatu või kustutatud id: `404` `AHD-010`. Teise patsiendi PET: `403` `AHD-037`. Muuta saab ainult PETi, mille viimane versioon on `in-progress` (`AHD-012`). Patsient peab jääma samaks isikuks: kui patsient ei ole salvestatud patsient ega sellega MPI-s seotud, vastatakse veaga `AHD-019`. Muud kontrollid on samad mis loomisel. Vt [PETi patsient](#patient-of-a-pet). Kui patsient on MPI andmetel surnud, vastatakse veaga `AHD-093` (versioonile 1.0.0 järgnevast väljalaskest). |
| `DELETE /QuestionnaireResponse/{id}` | Eeltäidetud PETi kustutamine (UC-AHD-051). | Tervishoiutöötaja ei saa kustutada PETi patsiendil, kelle terviselugu on suletud (`403` `AHD-086`). Kustutada saab ainult `in-progress` PETi (`AHD-033`). HTTP 204. |
| `GET /QuestionnaireResponse` | PETide otsing (UC-AHD-052). | Nõutud on `patient` või `_id` (`AHD-006`). |
| `POST /QuestionnaireResponse/$complete` | Uue PETi kinnitamine (UC-AHD-055). | Vt [PETi kinnitamine](#pet-confirmation). |
| `POST /QuestionnaireResponse/{id}/$complete` | Olemasoleva PETi kinnitamine või kinnitatud PETi muutmine (UC-AHD-055). | Vt [PETi kinnitamine](#pet-confirmation). |
| `GET /QuestionnaireResponse/$pdf` | Viimase eeltäidetud või kinnitatud PETi esitamine PDF-ina (UC-AHD-052). | Täpselt üks parameetritest `_id`, `patient` või `patient.identifier`. Tagastatakse `Binary`, mille `contentType` on `application/pdf`, päises `Accept-Language` antud keeles. Valija puudumisel: `AHD-006`; mitme valija korral: `AHD-008`; kui `_id` ei ole kujul `ahd-{number}`: `AHD-035`. Sobivat PETi ei ole: `404` `AHD-010`. Tundmatu patsient: `404` `AHD-036`. Kui tervishoiutöötaja küsib eeltäidetud PETi patsiendil, kelle terviselugu on suletud, vastatakse veaga `403` `AHD-009`. `forSigning` (`PAPER` või `DIGITAL`) küsib allkirjastatavat väljatrükki, vt [PETi väljatrükid allkirjastamiseks](#pet-printouts-for-signing). |
| `POST /QuestionnaireResponse/$pdf` | Sama, parameetritega `Parameters`-kehas. Ainult see kuju võtab vastu PETi salvestamata muudatused (`questionnaireResponse`). | Nagu `GET /QuestionnaireResponse/$pdf`, samade rollidega. Vt [PETi väljatrükid allkirjastamiseks](#pet-printouts-for-signing). |
| `POST /QuestionnaireResponse/$validate` | PETi valideerimine kinnitamiseks ilma salvestamata (UC-AHD-068). | Vt [PETi valideerimine](#pet-validation). |
| `POST /QuestionnaireResponse/{id}/$cancel` | Kinnitatud PETi tühistamine (UC-AHD-056). | Tundmatu id: `404` `AHD-010`. Ainult `completed` PET (`AHD-043`). Esindajale vastatakse veaga `403` `AHD-037`. Sisendparameetreid ei ole: igale parameetrile vastatakse enne PETi kontrolle veaga `AHD-007`; tühi `Parameters`-keha aktsepteeritakse. Luuakse `entered-in-error` versioon ja vastatakse koodiga HTTP 200 ja tühja kehaga. Samas transaktsioonis kustutatakse PETiga seotud ootel kutse koos usaldusisiku kirjega ja PETi kehtiv usaldusisik saab uue versiooni olekuga `cancelled`. |

Operatsioonid: [PETi kinnitamine](OperationDefinition-ahd-complete.html), [PETi tühistamine](OperationDefinition-ahd-cancel.html), [PETi PDF-i päring](OperationDefinition-ahd-pdf.html) ja [PETi valideerimine](OperationDefinition-ahd-validate.html).

Otsinguparameetrid:

| Parameeter | Kardinaalsus | Kirjeldus |
| --- | --- | --- |
| `patient` | `0..1` | MPI id kujul `123` või `Patient/123`; toetatud on ahelparameeter `patient.identifier`. Nõutud, kui `_id` puudub. Tundmatule patsiendile vastatakse veaga `404` `AHD-036`. |
| `status` | `0..*` | Komadega eraldatud. Tervishoiutöötaja võib küsida väärtusi `in-progress` ja `completed`, patsient ja esindajad ka `entered-in-error`, usaldusisik ainult `completed`. Muule väärtusele vastatakse veaga `AHD-035`. Ilma parameetrita `status` otsitakse kõigi pöördujale lubatud väärtustega. |
| `_id` | `0..1` | PETi loogiline id, näiteks `ahd-123`. Nõutud, kui `patient` puudub. |
| `_count` | `0..1` | Lehe suurus; vaikimisi 10, maksimaalselt 200 (sellest suurema väärtuse korral `AHD-035`). `_count=0` tagastab ainult koguarvu. |
| `_page` | `0..1` | Lehe number, alates ühest. |
| `_summary` | `0..1` | `true` või `false`. Väärtuse `true` korral jäetakse välja vastused ja laiendid, ka `ahd-signed-digitally` ja tunnistaja viide, ning iga kirje märgistatakse märgisega `SUBSETTED`; lisatakse ainult [allkirjastamise tähtaeg](#signature-deadline). |
| `_sort` | `0..1` | `_lastUpdated` (sünonüüm `date`) ja `_id`; komadega eraldatud võtmed; `-` valib kahaneva järjestuse. |
| `_revinclude` | `0..1` | Ainult `Provenance:target`: lisab iga tagastatud PETi viimase allkirjastatud versiooni allkirja. |
| `_profile` | `0..1` | Valikuline. Üks profiili URL ilma versioonita: `https://fhir.ee/ahd/StructureDefinition/ahd-content`, iga tagastatud PETi profiil. Reeglid on samad mis teistes otsingutes (vt [Otsingud](api-rules.html#searches)), välja arvatud see, et puuduv `_profile` on lubatud. |

QuestionnaireResponse ei toeta filtreerimist parameetriga `_lastUpdated`; see on ainult sortimisvõti. Vormingu parameetrid `_format` ja `_pretty` aktsepteeritakse. Igale muule parameetrile või modifikaatorile, ka `_include`, `_elements`, `_contained` ja `_containedType`, vastatakse veaga `AHD-007`. Erand on otsinguparameeter, mida CapabilityStatement ressursi jaoks ei deklareeri: selle lükkab esimesena tagasi raamistik (`FEST_024` või `FEST_018`, vt [Vead](api-errors.html#errors)). Kui `_revinclude` väärtus ei ole `Provenance:target`, vastatakse veaga `AHD-035`. Kui ühe väärtusega parameetril on teine väärtus, vastatakse veaga `AHD-008`. Kui tervishoiutöötaja otsib PETe patsiendil, kelle terviselugu on suletud, jäetakse eeltäidetud PETid välja ja Bundle'is on hoiatus `AHD-009`.

<a id="pet-printouts-for-signing"></a>
##### PETi väljatrükid allkirjastamiseks

`GET /QuestionnaireResponse/$pdf` (või `POST` koos `Parameters`-kehaga) võtab veel kaks parameetrit ja `POST` kolmanda (UC-AHD-052 3.1, 3.2):

| Parameeter | Väärtus | PETi olek | Kes | Tulemus |
| --- | --- | --- | --- | --- |
| `forSigning=DIGITAL` | | `in-progress` | patsient | PDF allkirjakonteineri jaoks: eeltäidetud PETi märget ei ole, allkirjastamise viis on digitaalne ja allkirjastaja on patsient. |
| `forSigning=PAPER` | | `in-progress` | tervishoiutöötaja | Käsitsi allkirjastatav PDF: eeltäidetud PETi märget ei ole, allkirjaosa on PETi tunnistajale või tunnistaja puudumisel patsiendile. |
| `forSigning=PAPER` ja `trusteeIdentifier` | `system\|value` | `in-progress` | arst, hambaarst, õde või ämmaemand | Nagu eespool, lisaks usaldusisiku andmed ja allkiri. |
| `forSigning=PAPER` ja `trusteeIdentifier` | `system\|value` | `completed` | arst, hambaarst, õde või ämmaemand | Kinnitatud PET, milles allkirjastaja on patsient, ka siis, kui PET kinnitati paberil; allkirjaosa lisab ainult usaldusisiku andmed ja allkirja. |
| `forSigning=PAPER` ja `questionnaireResponse` (ainult `POST`) | salvestamata muudatustega PET | `in-progress`, `completed` | tervishoiutöötaja, kes tohib PETi eeltäita; `completed` PETi korral arst, hambaarst, õde või ämmaemand | Salvestamata muudatustest koostatud käsitsi allkirjastatav PDF, ka kinnitatud PETi kohta; vt [Salvestamata muudatused](#unsaved-changes). |
| `forSigning=DIGITAL` ja `questionnaireResponse` (ainult `POST`) | salvestamata muudatustega PET | `in-progress`, `completed` | patsient | Salvestamata muudatustest koostatud PDF allkirjakonteineri jaoks, ka kinnitatud PETi kohta; vt [Salvestamata muudatused](#unsaved-changes). |

Vead:

- Kui `forSigning` on muu väärtusega või `trusteeIdentifier` ei ole kujul `system|value`, vastatakse veaga `400` `AHD-035`.
- Kui `POST`-kehas on `_id`, `patient`, `patient.identifier`, `forSigning` või `trusteeIdentifier` antud muul kujul kui lihtväärtusena (näiteks `valueIdentifier` või `valueReference`, ressurss või osad), vastatakse veaga `400` `AHD-035`. Seega ei jäeta saadetud parameetrit kunagi välja.
- Kui `trusteeIdentifier` on antud ilma väärtuseta `forSigning=PAPER`, vastatakse veaga `400` `AHD-007`.
- Kui `forSigning=PAPER` saadab keegi muu kui tervishoiutöötaja, vastatakse veaga `403` `AHD-037` enne patsiendi või PETi otsimist.
- Kui `trusteeIdentifier` saadab tervishoiutöötaja, kes ei tohi usaldusisikut kinnitada (tohivad ainult arst, hambaarst, õde või ämmaemand), vastatakse veaga `403` `AHD-037` enne patsiendi, PETi või usaldusisiku otsimist.
- Kui `forSigning=DIGITAL` saadab keegi muu kui patsient, näiteks esindaja või tervishoiutöötaja, vastatakse veaga `403` `AHD-037` enne patsiendi või PETi otsimist.
- `forSigning` peab vastama väljatrükitava PETi (salvestatud PETi või parameetris `questionnaireResponse` oleva PETi) laiendis [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html) antud allkirjastamise viisile; kasutatakse kinnitamise koode. Kui `forSigning=DIGITAL` on antud PETile märkega `false`, vastatakse veaga `400` `AHD-039`. Kui `forSigning=PAPER` on antud PETile märkega `true`, vastatakse veaga `400` `AHD-031`. Laiendi puudumisel otsustab `forSigning`. Kinnitatud PETi väljatrükki usaldusisiku lisamiseks ei kontrollita, sest selle allkirjastab ainult usaldusisik.
- Kui `completed` PETi korral on antud `forSigning=DIGITAL` ilma parameetrita `questionnaireResponse`, vastatakse veaga `400` `AHD-035`. Kui on antud `forSigning=PAPER` ilma parameetrita `trusteeIdentifier`, vastatakse veaga `400` `AHD-006`.
- Kui usaldusisik ei vasta UC-AHD-058 tingimustele, vastatakse samade vigadega mis usaldusisiku kinnitamisel ja PDF-i ei anta. Tundmatu isiku korral vastatakse veaga `AHD-066`. Kui isik on patsient või temaga seotud isik, vastatakse veaga `AHD-041`. Kui isikul on surmaandmed või ta ei ole teovõimeline, vastatakse veaga `AHD-065`. Kui isik on alaealine või tema sünniaeg on teadmata, vastatakse veaga `AHD-067`.

<a id="unsaved-changes"></a>
###### Salvestamata muudatused

`questionnaireResponse` sisaldab eeltäidetud või kinnitatud PETi, mis on vähemalt korra salvestatud, koos veel salvestamata muudatustega ja salvestatud PETi `id`-ga. PDF on alati allkirjastatav väljatrükk, sest muudetud kinnitatud PET allkirjastatakse uuesti, ja selles ei ole eeltäidetud PETi märget. Väärtusega `forSigning=PAPER` on selles allkirjaosa antud PETi tunnistajale või tunnistaja puudumisel patsiendile ning parameetriga `trusteeIdentifier` ka usaldusisikule. Väärtusega `forSigning=DIGITAL` on see PDF allkirjakonteineri jaoks, digitaalse allkirjastamise viisiga ja patsiendiga allkirjastajana; klient paneb konteinerisse JSON-kujul sama salvestamata QuestionnaireResponse'i. PDF-is on antud PETi vastused, patsient ja tunnistaja ning jaluses salvestatud PETi id; PETi ennast ei salvestata. Parameeter nimetab PETi, seega parameetreid `_id`, `patient` ja `patient.identifier` sellega koos ei anta.

Keha valideeritakse enne operatsiooni deklareeritud profiili vastu (`400` koos valideerimise teadetega, parsimatu keha korral `FEST_021`). Seejärel leitakse ja autoriseeritakse salvestatud PET nagu parameetri `_id` korral. Väärtusega `forSigning=PAPER` trükitakse `completed` PETi muudatused ainult arstile, hambaarstile, õele või ämmaemandale (`403` `AHD-037`). Muudatusi kontrollitakse nagu eeltäidetud PETi muutmisel, kuid kohustuslikke vastuseid ei nõuta. Kontrollitakse patsiendi ulatust (`AHD-037`), välja `status` väärtust `in-progress` või `completed` (`AHD-035`), profiili (`AHD-004`, `AHD-005`), küsimustikku (`AHD-014`, `AHD-015`) ja PETi sisureegleid, sh tunnistajat (vt [Tunnistaja viide](#witness-reference)). Kui patsient on MPI andmetel surnud, vastatakse veaga `AHD-093` (versioonile 1.0.0 järgnevast väljalaskest).

Vead pärast keha profiilivalideerimist ja enne PETi otsimist:

- Kui `questionnaireResponse` on antud ilma parameetrita `forSigning` või koos parameetriga `_id`, `patient` või `patient.identifier`, vastatakse veaga `400` `AHD-007`.
- Kui väärtus ei ole QuestionnaireResponse, vastatakse veaga `400` `AHD-035`. Teisele väärtusele vastatakse veaga `400` `AHD-008`. Väärtusele ilma `id`-ta vastatakse veaga `400` `AHD-006`.
- Kui väärtusega `forSigning=PAPER` pöördub tervishoiutöötaja, kes ei tohi PETi eeltäita, või väärtusega `forSigning=DIGITAL` patsient, kes ei tohi oma PETi eeltäita, vastatakse veaga `403` `AHD-037`.

Kui PET on tundmatu või kustutatud, ei ole eeltäidetud ega kinnitatud või `id` ei ole PETi id, vastatakse veaga `404` `AHD-010`.

<a id="pet-confirmation"></a>
##### PETi kinnitamine

`$complete` võtab täpselt ühe kahest sisendparameetrist (muul juhul `AHD-075`; korduva parameetri korral `AHD-008`, mis tahes muu parameetri korral `AHD-007`):

- `bundle`: paberil allkirjastamine. Collection-tüüpi Bundle, mis deklareerib profiili [`ahd-signed-bundle`](StructureDefinition-ahd-signed-bundle.html) ja milles on PET ja selle allkirja Provenance; vt [Paberil allkirjastamine](api-rules.html#paper-signing).
- `signedBinary`: digitaalne allkirjastamine. ASiC-E konteiner, mis deklareerib profiili [`ahd-signed-binary`](StructureDefinition-ahd-signed-binary.html); vt [Digitaalne allkirjastamine](api-rules.html#digital-signing).

Väljund on `Parameters`-ressurss viidetega `questionnaireResponse` ja `provenance` ning digitaalse allkirjastamise korral ka `signedBinary`. Tüübi tasandi pöördumine loob uue PETi; instantsi tasandi pöördumine loob olemasoleva PETi järgmise versiooni (tundmatu id korral `404` `AHD-010`). Instantsi tasandi pöördumisel peab bundle'is või konteineris oleval PETil olema URL-i `id`. Kui `id` on muu või puudub, vastatakse veaga `400` `AHD-091`; seda kontrollitakse pärast pöörduja rolli ja digitaalse allkirjastamise korral pärast konteineri allkirja (`AHD-055`). Kinnitatud PETi muudetakse nii, et see kinnitatakse instantsi tasandil uuesti; iga kinnitamine allkirjastab PETi uue versiooni.

Pöörduja on patsient või arst. Kui digitaalselt allkirjastatuks märgitud PET saadetakse paberi teel või märkimata PET digitaalsel teel, vastatakse veaga `AHD-055`. Kui digitaalselt allkirjastatud PETis on arvutatud allkirjastamise tähtaeg, vastatakse veaga `AHD-085` (vt [Allkirjastamise tähtaeg](#signature-deadline)). Seejärel kontrollitakse järgmist:

- küsimustik (`AHD-014`, `AHD-015`), `status` ja `language` (`AHD-035`);
- arst kinnitab ainult siis, kui patsiendi terviselugu on avatud (`403` `AHD-086`), ka kinnitatud PETi muutmisel;
- salvestatud PETi olek (`AHD-012`);
- patsiendi ja temaga seotud isikute nõustamise otsus: kui kehtivat positiivset otsust ei ole, vastatakse veaga `AHD-013`; kui on hilisem eitav otsus, vastatakse veaga `AHD-056`;
- digitaalne allkirjastamine: allkirjastaja peab olema PETi patsient (`AHD-078`); allkirjastamise aeg ei tohi olla nõustamise otsusest varasem (`AHD-040`);
- paberil allkirjastamine: allkirja Provenance (vt [Paberil allkirjastamine](api-rules.html#paper-signing)); selle allkirjastamise aeg ei tohi olla nõustamise otsusest varasem (`AHD-040`) ega tulevikus (`AHD-088`);
- PETi sisureeglid, sh tunnistaja (vt [Tunnistaja viide](#witness-reference)). Kui patsient on MPI andmetel surnud, vastatakse mõlemal allkirjastamise teel veaga `AHD-093` (versioonile 1.0.0 järgnevast väljalaskest). Viimasena kontrollitakse laiendis [`ahd-signed-digitally`](StructureDefinition-ahd-signed-digitally.html) antud allkirjastamise viisi (`AHD-030`): autorist patsient allkirjastab digitaalselt (`AHD-039`), autorist tervishoiutöötaja paberil (`AHD-031`).

Nõustamise otsust kontrollitakse uuesti salvestamise transaktsioonis, nii et samaaegne otsuse registreerimine või tühistamine annab samad koodid.

<a id="pet-validation"></a>
##### PETi valideerimine

`POST /QuestionnaireResponse/$validate` võtab PETi päringu kehana või parameetrina `resource`. Id-ga PET valideeritakse selle salvestatud PETi järgmise versioonina, id-ta PET uue PETina. Operatsioon teeb kinnitamise kontrollid samas järjekorras, ka allkirjastamise viisi kontrolli, kuid ilma allkirja kontrollideta. Tervishoiutöötajast autor ei pea olema seansi tervishoiutöötaja; patsiendist autor peab olema seansi patsient.

Vastatakse koodiga HTTP 200 ja `OperationOutcome`'iga. Kui PET läbib kontrollid, on selles üks `information` teade. Muul juhul on selles PETi enda esimese ebaõnnestunud kontrolli veateade kinnitamise koodiga. Näiteks on see `AHD-054`, vigase `status` või `language` korral `AHD-035`, `AHD-013` või MPI andmetel surnud patsiendi korral `AHD-093` (versioonile 1.0.0 järgnevast väljalaskest). Profiili rikkuvale PETile vastatakse veaga `400`. Oma HTTP oleku säilitavad järgmised vead: vigane päring (`AHD-006`, `AHD-007`, `AHD-008` või `AHD-035`, kui `resource` ei ole QuestionnaireResponse), patsiendi ulatus (`403` `AHD-037`), tervishoiutöötajale suletud terviselugu (`403` `AHD-086`, versioonile 1.0.0 järgnevast väljalaskest), tundmatu PET (`404` `AHD-010`), puuduv küsimustik (`AHD-015`) ja süsteemivead.

<a id="signature-deadline"></a>
##### Allkirjastamise tähtaeg

Lugemisel (`GET /QuestionnaireResponse/{id}`) ja otsingul, ka `_summary=true` korral, tagastatakse eeltäidetud (`in-progress`) PET laiendiga [`ahd-signature-deadline`](StructureDefinition-ahd-signature-deadline.html) (`valueDate`), kui PETi saab veel allkirjastada kuni teadaoleva kuupäevani (UC-AHD-052, UC-AHD-063 reegel 1):

- patsiendi või temaga seotud identiteedi viimane kehtiv nõustamise otsus on positiivne ja
- selle kuupäev on PETi loomise kuupäev või hilisem, mõlemad kuupäevad Europe/Tallinn aja järgi.

Tähtaeg on otsuse kuupäev pluss seadistatud arv päevi. PETi saab allkirjastada kogu tähtpäeva jooksul; automaatne puhastus kustutab allkirjastamata PETi pärast seda kuupäeva lõpetavat Tallinna keskööd. Kui sellist perioodi ei ole seadistatud, tähtaega ei tagastata. Kinnitatud või tühistatud PETis, versiooni lugemisel (`_history/{versionId}`), PDF-is ja `$validate` vastuses tähtaega ei ole.

Tähtaeg arvutatakse iga vastuse jaoks ja seda ei salvestata kunagi. Kui päringu kehas (loomine, muutmine, `$complete` paberi bundle, `$validate`, `$pdf`) on `ahd-signature-deadline`, eemaldatakse see enne profiilivalideerimist, nii et API-st loetud PETi saab muutmata tagasi saata. Digitaalselt allkirjastatud PETis ei tohi seda olla: allkirjastatud sisu peab vastama salvestatud PETile. Seetõttu eemaldab klient laiendi enne konteineri koostamist. Kui konteineris oleval PETil see laiend on, vastatakse veaga `AHD-085` (vt [Digitaalne allkirjastamine](api-rules.html#digital-signing)).

<a id="witness-reference"></a>
##### Tunnistaja viide

Laiend [`ahd-witness-reference`](StructureDefinition-ahd-witness-reference.html) nimetab PETi tunnistaja (UC-AHD-055, UC-AHD-068) ühel kahest kujust:

- `identifier` Eesti isikukoodiga (süsteem `urn:oid:1.3.6.1.4.1.28284.6.2.2.1`; ilma süsteemita 11-kohalist väärtust loetakse isikukoodiks). Isik peab olema MPI-s registreeritud, muul juhul vastatakse veaga `AHD-027`.
- `RelatedPerson/{witness id}`, sama patsiendi või temaga seotud identiteedi tunnistaja id, näiteks `witness-123`. Tundmatu id korral vastatakse veaga `AHD-027`. Teise patsiendi tunnistaja id korral vastatakse veaga `AHD-081`. Aktsepteeritakse ka viidet `RelatedPerson/{MPI Patient id}` sama patsiendi või temaga seotud identiteedi kohta.

Teenus salvestab tunnistaja kujul `RelatedPerson/{witness id}`, üks id iga patsiendi ja tunnistaja kohta; seotud identiteete loetakse samaks patsiendiks. Isikukoodi ei salvestata. Tunnistaja vanus (`AHD-023`) ja teovõime (`AHD-024`) loetakse tunnistaja MPI primaarkirjest. Tunnistaja ei tohi olla autor (`AHD-025`) ega patsient (`AHD-026`) ja tunnistaja on lubatud ainult siis, kui autor on tervishoiutöötaja (`AHD-022`). Kinnitamisel peab tunnistajast allkirjastaja (`Provenance.agent.who`) olema tunnistaja kas samal kujul või sama MPI isikuna (`AHD-060`).

<a id="patient-of-a-pet"></a>
##### PETi patsient

PET kuulub oma viimase versiooni patsiendile. Muutmisel või kinnitamisel võib nimetada sama isiku teise MPI kirje, see tähendab patsiendi, kes on salvestatud patsiendiga MPI-s seotud; sellest alates kuulub PET sellele patsiendile. Enne sellist salvestamist küsib teenus MPI-lt uuesti, kas need kaks on endiselt seotud (muul juhul `AHD-019`) ja kas uuel patsiendil või temaga seotud isikul on juba teine eeltäidetud või kinnitatud PET (`AHD-011`). Kui isikute seos MPI-s hiljem lõpetatakse, jääb PET patsiendile, kelle jaoks see viimati salvestati.

#### Observation (nõustamise otsus)

Profiil: [AHD nõustamise tulemus](StructureDefinition-ahd-counseling-result.html)

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `POST /Observation` | Nõustamise otsuse registreerimine (UC-AHD-053). | Ainult arst. Kõigepealt valideeritakse keha deklareeritud profiili vastu (`400` koos valideerimise teadetega, näiteks puuduva `effectiveInstant` korral). Seejärel kontrollitakse profiili (`AHD-004`, `AHD-005`) ja allpool olevaid reegleid. Seansi patsient peab olema otsuse patsient või sellega seotud (`AHD-037`). Arst, kes on otsuse patsient, ka MPI-s seotud isikukirje kaudu, ei tohi otsust registreerida (`403` `AHD-037`). Otsuse aeg ei tohi olla tulevikus (`AHD-042`). Viimane kehtiv otsus ei tohi olla positiivne (`AHD-044`) ja positiivne otsus ei tohi olla hilisemast eitavast otsusest varasem (`AHD-077`). Kui patsiendi terviselugu on arstile suletud, vastatakse kummalgi juhul veaga `AHD-092`, mis otsust ei nimeta. `status` peab olema `final` (`AHD-035`). `performer` on seansi arsti `PractitionerRole` seansi asutuses (`AHD-037`). `encounter` ei ole toetatud (`AHD-072`). Patsient peab olema täisealine (`AHD-016`, teadmata vanuse korral `AHD-017`) ega tohi olla MPI andmetel surnud (`AHD-093`, versioonile 1.0.0 järgnevast väljalaskest). Eitav otsus nõuab põhjust. Mis tahes otsuse põhjuses peab olema seadistatud minimaalne arv tähti (`AHD-076`) ja see ei tohi olla pikem kui seadistatud vabateksti piirang, vaikimisi 1000 märki, kus arvesse lähevad kõik märgid (`AHD-090`). |
| `GET /Observation` | Nõustamise otsuste otsing (UC-AHD-054). | `patient` on kohustuslik. Tagastatakse ainult otsused, mille viimane versioon on `final`, viimane otsus esimesena. Kui tervishoiutöötaja otsib patsiendi kohta, kelle terviselugu on suletud, vastatakse tühja Bundle'iga ja hoiatusega `AHD-009`. |
| `POST /Observation/{id}/$cancel` | Nõustamise otsuse tühistamine (UC-AHD-069). | Ainult registreerinud asutuse arst (`403` `AHD-059`). Tundmatu id: `404` `AHD-047`. Arst, kes on otsuse patsient, ka seotud isikukirje kaudu, ei tohi seda tühistada (`403` `AHD-037`, enne oleku ja seose kontrolli). Otsus peab olema `final` (`AHD-057`) ja see ei tohi olla seotud ühegi PETiga (`AHD-058`). Sisendparameetreid ei ole: igale parameetrile vastatakse veaga `AHD-007` pärast otsuse leidmist ja enne oma otsuse kontrolli; tühi `Parameters`-keha aktsepteeritakse. Luuakse `entered-in-error` versioon ja vastatakse koodiga HTTP 200 ja tühja kehaga. |
| `GET /Observation/{id}/_history/{versionId}` | Nõustamise otsuse versiooni lugemine Integrity valideerimiseks. | Ainult Integrity teenus, vt [Versioonide lugemine](api.html#version-reads). Tühistatud otsus säilitab oma `final` versiooni 1; tühistamine on versioon 2 (`entered-in-error`). Tundmatu otsus või versioon: `404` `AHD-047`. |

Operatsioon: [Nõustamise otsuse tühistamine](OperationDefinition-ahd-observation-cancel.html).

Otsinguparameetrid:

| Parameeter | Kardinaalsus | Kirjeldus |
| --- | --- | --- |
| `patient` | `1..1` | MPI id või ahelparameeter `patient.identifier`. Tundmatule patsiendile vastatakse veaga `404` `AHD-036`; väärtusele `patient=Patient/` ilma id-ta veaga `AHD-035`. |
| `_lastUpdated` | `0..1` | Registreerimise aeg eesliitega `ge` või `gt`, näiteks `_lastUpdated=ge2026-05-01`. Ilma kellaajata kuupäev algab Eesti aja järgi keskööl. |
| `last` | `0..1` | `last=true` tagastab ainult viimase kehtiva otsuse. Vt [AHD viimane nõustamise otsus](SearchParameter-ahd-counseling-last.html). |
| `_profile` | `1..1` | Üks profiili URL ilma versioonita: `https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result`. Puudumisel: `AHD-006`; mis tahes muu profiili või komadega eraldatud loendi korral: `AHD-035`. |
| `_count` | `0..1` | Lehe suurus; vaikimisi 10, maksimaalselt 200. `_count=0` tagastab ainult koguarvu. |
| `_page` | `0..1` | Lehe number, alates ühest. |

Viimane otsus on see, mille `effectiveInstant` on kõige hilisem; sama ajaga otsustest hiljem registreeritud otsus. Sama reegel kehtib registreerimisel, PETi kinnitamisel ja otsingul.

`_profile` on FHIR-i standardne otsinguparameeter elemendil `Resource.meta.profile`. See on kohustuslik, ka teenuse otsekasutusel; reeglid on loetletud jaotises [Otsingud](api-rules.html#searches). FIS-i lüüsi kaudu valib see ka teenuse: FIS teenindab Observation'it ja RelatedPerson'it mitmest teenusest ja suunab need kaks otsingut profiili järgi PET teenusesse.

```http
GET /ahd/fhir/Observation?patient=Patient/123&last=true&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-counseling-result HTTP/1.1
Accept: application/fhir+json
```

#### Task (usaldusisiku kutse)

Profiil: [Usaldusisiku taotluse Task](StructureDefinition-trustee-request-task.html)

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `POST /Task` | Usaldusisiku kutse loomine (UC-AHD-057). | `status` peab olema `requested`. `for` nimetab patsiendi, kellel peab olema kinnitatud PET (`AHD-062`). Kutse saaja antakse Eesti isikukoodiga väljal `requestedPerformer.reference.identifier` või `focus.identifier` (puudumisel või kui isikut MPI-s ei ole, `AHD-045`). Profiil nõuab mõlemat elementi; kui mõlemas on isikukood, peavad koodid olema samad (`AHD-035`). Teenus loob usaldusisiku kirje ja tagastab selle väljadel `focus` ja `requestedPerformer` (päisega `Prefer: return=representation` vastuse kehas). `requester` on patsient või seansi tervishoiutöötaja ja asutuse `PractitionerRole` (`AHD-037`). Tervishoiutöötajast taotleja peab olema arst, hambaarst, õde või ämmaemand (`AHD-037`). Kutse saaja peab olema täisealine (`AHD-067`, ka teadmata sünniaja korral), ei tohi olla patsient (`AHD-041`), tal ei tohi olla surmaandmeid ja ta peab olema teovõimeline (`AHD-065`). Kontaktandmeid ei kontrollita siin, vaid vastuvõtmisel. Patsiendil ei tohi juba olla usaldusisikut (`AHD-063`) ega ootel kutset (`AHD-064`). |
| `GET /Task` | Kutsete otsing (UC-AHD-059). | Nõutud parameetrid sõltuvad pöördujast; vt allpool. |
| `DELETE /Task/{id}` | Kutse kustutamine (UC-AHD-072). | Tundmatu id: `404` `AHD-070`. Kustutada saab ainult `requested` kutset (`AHD-068`). HTTP 204. |
| `GET /Task/{id}/_history/{versionId}` | Kutse versiooni lugemine Integrity valideerimiseks. | Ainult Integrity teenus, vt [Versioonide lugemine](api.html#version-reads). Tundmatu või kustutatud kutse või versioon: `404` `AHD-070`. |
| `POST /Task/{id}/$complete` | Kutse vastuvõtmine (UC-AHD-060). | Üks parameeter `signedBinary` (puudumisel `AHD-074`, kordumisel `AHD-008`; mis tahes muu parameetri korral `AHD-007`), mis deklareerib profiili [`ahd-trustee-signed-binary`](StructureDefinition-ahd-trustee-signed-binary.html) (puudumisel `AHD-004`, muu profiili korral `AHD-005`); vt [Digitaalne allkirjastamine](api-rules.html#digital-signing). Allkirjastaja peab olema kutsutu (`AHD-079`). Tundmatu id või kutse, mis ei ole ootel või ei ole adresseeritud pöördujale: `404` `AHD-070`. Allkirjastatud usaldusisik peab nimetama kutsutu ja kutse patsiendi (`AHD-071`) ning laiendis [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html) PETi, millega kutse on seotud, kujul `QuestionnaireResponse/{id}`, valikuliselt koos osaga `/_history/{versionId}` (puudumisel või muu viite korral `AHD-089`). Kutse saajal peab MPI-s olema telefoninumber või e-posti aadress (`AHD-069`), vt [Usaldusisiku kontaktandmed](api-rules.html#trusted-person-contact-details). Vastuvõtmine seab usaldusisiku olekuks `completed` ja välja `active` väärtuseks `true`. |
| `POST /Task/{id}/$reject` | Kutsest keeldumine (UC-AHD-060). | Sisendparameetreid ei ole: igale parameetrile vastatakse veaga `AHD-007`; tühi `Parameters`-keha aktsepteeritakse. Tundmatu, mitte ootel või teisele isikule adresseeritud kutse: `404` `AHD-070`. |

Operatsioonid: [Kutse vastuvõtmine](OperationDefinition-ahd-task-complete.html) ja [Kutsest keeldumine](OperationDefinition-ahd-task-reject.html).

Otsinguparameetrid:

| Parameeter | Kardinaalsus | Kirjeldus |
| --- | --- | --- |
| `patient` | `0..1` | MPI id või ahelparameeter `patient.identifier`. Nõutud patsiendi, esindaja või tervishoiutöötaja päringus, kui `ahd-questionnaire-response-id` puudub. |
| `status` | `0..*` | `requested`, `completed` või `rejected`; komadega eraldatud. |
| `requestedperformer-reference` | `0..1` | Kutse saaja kujul `RelatedPerson/{id}` või ahelparameetrina `.identifier`; nõutud, kui kutse saaja küsib oma kutseid. |
| `ahd-questionnaire-response-id` | `0..1` | PETi id. Vt [AHD QuestionnaireResponse id](SearchParameter-ahd-questionnaire-response-id.html). |
| `_lastUpdated` | `0..1` | Eesliide `ge` või `gt`. |
| `_count` | `0..1` | Lehe suurus; vaikimisi 10, maksimaalselt 200. `_count=0` tagastab ainult koguarvu. |
| `_page` | `0..1` | Lehe number, alates ühest. |

Kirjed järjestatakse välja `meta.lastUpdated` järgi, vanim esimesena, seejärel id järgi. Patsiendi rollis on kutse saaja enda päring selline, kus `requestedperformer-reference` nimetab seansi kasutaja enda usaldusisiku kirjet (või temaga seotud isiku kirjet) või kus `requestedperformer-reference.identifier` sisaldab kasutaja enda isikukoodi. Kui parameetri `patient` korral on antud mis tahes muu korrektse kujuga väärtus, on see tavaline filter. Ilma parameetrita `patient` vastatakse sellele veaga `403` `AHD-037`; vastus ei näita, kas viidatud kirje on olemas. Esindajatele ja tervishoiutöötajatele on see parameeter alati tavaline filter.

#### RelatedPerson (usaldusisik)

Profiil: [AHD usaldusisik](StructureDefinition-ahd-trustee.html)

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `GET /RelatedPerson/{id}` | Usaldusisiku lugemine (UC-AHD-061). | Pöördujal peab olema õigus patsiendi andmetele. Tundmatu id: `404` `AHD-034`. Tervishoiutöötaja loeb ainult kehtivat usaldusisikut (muul juhul `403` `AHD-037`). |
| `GET /RelatedPerson/{id}/_history/{versionId}` | Usaldusisiku versiooni lugemine Integrity valideerimiseks. | Ainult Integrity teenus, vt [Versioonide lugemine](api.html#version-reads). Versioonis on ainult teenuse salvestatud andmed: MPI identifikaatoreid, nime, kontakte ega seose kuvateksti ei ole. Tundmatu või kustutatud usaldusisik või versioon: `404` `AHD-034`. |
| `GET /RelatedPerson` | Usaldusisikute otsing (UC-AHD-061). | Nõutud parameetrid sõltuvad pöördujast; vt allpool. |
| `DELETE /RelatedPerson/{id}` | Usaldusisiku eemaldamine (UC-AHD-062). | Eemaldada saab ainult kehtiva (`completed`) usaldusisiku. Tundmatu, kustutatud, ootel või lõppenud usaldusisiku korral vastatakse veaga `404` `AHD-034`. Lubatud patsiendile, usaldusisikule endale ning arstile, hambaarstile, õele või ämmaemandale; esindajale vastatakse veaga `403` `AHD-037`. Kui usaldusisik lisati kutsega, kustutatakse kutse koos sellega. HTTP 204. |
| `POST /RelatedPerson/$confirm` | Paberil allkirjastanud usaldusisiku kinnitamine (UC-AHD-058). | Arst, hambaarst, õde või ämmaemand. Üks parameeter `bundle` (puudumisel `AHD-074`, kordumisel `AHD-008`; mis tahes muu parameetri korral `AHD-007`), mis deklareerib profiili [`ahd-trustee-signed-bundle`](StructureDefinition-ahd-trustee-signed-bundle.html) (puudumisel `AHD-004`, muu profiili korral `AHD-005`) ja milles on RelatedPerson ja selle allkirja Provenance; vt [Paberil allkirjastamine](api-rules.html#paper-signing). Kui seansi patsiendi kontekst ei ole usaldusisiku patsient ega temaga seotud, vastatakse veaga `AHD-071`. Patsiendil või temaga seotud isikul peab olema kinnitatud PET (`AHD-062`) ning tal ei tohi olla usaldusisikut ega ootel kutset (`AHD-063`, `AHD-064`). Usaldusisik peab olema MPI-s teada (`AHD-066`), ei tohi olla patsient (`AHD-041`), peab olema täisealine (`AHD-067`, ka teadmata sünniaja korral), tal ei tohi olla surmaandmeid ja ta peab olema teovõimeline (`AHD-065`) ning tal peab MPI-s olema telefoninumber või e-posti aadress (`AHD-069`), vt [Usaldusisiku kontaktandmed](api-rules.html#trusted-person-contact-details). RelatedPerson'i laiendis [`ahd-questionnaire-response-reference`](StructureDefinition-ahd-questionnaire-response-reference.html) peab olema viide patsiendi kehtivale kinnitatud PETile kujul `QuestionnaireResponse/ahd-{number}`, valikuliselt koos osaga `/_history/{versionId}`; usaldusisik seotakse selle PETiga. Profiil nõuab laiendit, seega on puuduv viide profiili rikkumine (HTTP 400). Kui viide on absoluutne URL või nimetab muud PETi või ressurssi, vastatakse veaga `AHD-089`. Seda kontrollitakse pärast kinnitatud PETi kontrolli (`AHD-062`) ja enne usaldusisiku ja kutse kontrolle (`AHD-063`, `AHD-064`). Saadetud [`ahd-trustee-status`](StructureDefinition-ahd-trustee-status.html) peab olema `completed` (`AHD-035`). Profiil nõuab välja `active`; teenus saadetud väärtust ei salvesta ja tagastab `active` usaldusisiku oleku järgi. Salvestatud usaldusisiku id määrab teenus: päring tuvastab RelatedPerson'i selle Bundle'i kirje `fullUrl` järgi ning Provenance'i `target` ja `agent.who` viitavad sellele `fullUrl`-ile. |

Operatsioon: [Usaldusisiku kinnitamine](OperationDefinition-ahd-trustee-confirm.html).

Otsinguparameetrid:

| Parameeter | Kardinaalsus | Kirjeldus |
| --- | --- | --- |
| `patient` | `0..1` | Patsiendi MPI id või ahelparameeter `patient.identifier`; nõutud patsiendi, esindaja või tervishoiutöötaja otsingus, kui `ahd-questionnaire-response-id` puudub. |
| `identifier` | `0..1` | Isikukood või `RelatedPerson/{id}`; nõutud, kui usaldusisik otsib iseennast. |
| `active` | `0..1` | `true` (kehtiv, olek `completed`) või `false` (mis tahes muu olek). Tervishoiutöötaja võib küsida ainult `active=true` (muul juhul `AHD-035`) ja saab ka ilma parameetrita `active` ainult kehtivaid usaldusisikuid. |
| `status` | `0..*` | Usaldusisiku olek: `requested`, `completed`, `rejected` või `cancelled`; komadega eraldatud, näiteks `status=requested,completed`. Vt [AHD usaldusisiku olek](SearchParameter-ahd-trustee-status.html). Muu väärtus: `AHD-035`. Tervishoiutöötaja võib küsida ainult `completed` (muul juhul `AHD-035`). Kui see on antud koos parameetriga `active`, kehtivad mõlemad tingimused. |
| `ahd-questionnaire-response-id` | `0..1` | PETi id. |
| `_revinclude` | `0..1` | Ainult `Provenance:target`. |
| `_profile` | `1..1` | Üks profiili URL ilma versioonita: `https://fhir.ee/ahd/StructureDefinition/ahd-trustee`; otsing tagastab ainult usaldusisikuid. Puudumisel: `AHD-006`; mis tahes muu profiili, ka tunnistaja profiili, või komadega eraldatud loendi korral: `AHD-035`. |
| `_count` | `0..1` | Lehe suurus; vaikimisi 10, maksimaalselt 200. `_count=0` tagastab ainult koguarvu. |
| `_page` | `0..1` | Lehe number, alates ühest. |

Kirjed järjestatakse id järgi. Patsiendi rollis on usaldusisiku enda päring selline, kus `identifier` nimetab seansi kasutaja enda usaldusisiku kirjet (või temaga seotud isiku kirjet) või kasutaja enda isikukoodi. Kui parameetri `patient` korral on antud mis tahes muu korrektse kujuga väärtus, on see tavaline filter. Ilma parameetrita `patient` vastatakse sellele veaga `403` `AHD-037`. Esindajatele ja tervishoiutöötajatele on see parameeter alati tavaline filter.

`_profile` on kohustuslik nagu Observation'i otsingus; reeglid on loetletud jaotises [Otsingud](api-rules.html#searches). FIS-i lüüsi kaudu RelatedPerson'i otsing ilma parameetrita `_profile` ei ebaõnnestu: sellele vastab teine teenus tühja Bundle'iga, mis näeb välja nii, nagu patsiendil ei oleks usaldusisikuid.

#### RelatedPerson (PETi tunnistaja)

Profiil: [AHD tunnistaja](StructureDefinition-ahd-witness.html)

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `GET /RelatedPerson/{witness id}` | PETi tunnistaja lugemine (UC-AHD-085); tunnistaja id on kujul `witness-123`. | Tervishoiutöötaja: seansi patsient, kui see on olemas, peab olema tunnistaja patsient või sellega seotud. Patsient ja esindajad: ainult oma PETi tunnistaja. Ootel või kehtiv usaldusisik: ainult oma patsiendi PETi tunnistaja. Muul juhul `403` `AHD-037`. |

`patient` on selle viimase kustutamata PETi patsient, mis tunnistajat nimetab. Laiend [`ahd-witness-identity`](StructureDefinition-ahd-witness-identity.html) nimetab tunnistaja enda MPI Patient'i. Identifikaatorid, nimi ja `active` tulevad MPI-st. Tundmatu tunnistaja id korral vastatakse veaga `404` `AHD-080` ainult tervishoiutöötajale, kellel ei ole seansi patsienti; kõigile teistele pöördujatele vastatakse veaga `403` `AHD-037`. Versiooni lugemist ei toetata.

#### Patient (PETi patsient)

Profiil: [AHD patsient usaldusisikule](StructureDefinition-ahd-patient-for-trustee.html)

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `GET /Patient?_id={id}&_profile=…` | PETi patsiendi otsing MPI Patient'i id järgi (UC-AHD-091). | Samad rollid, kontrollid ja vead mis lugemisel; keeldumisel vastatakse lugemise veaga, mitte tühja Bundle'iga. Otsingu tulemuses (searchset) on lugemise Patient ainsa kirjena (`total` 1). |
| `GET /Patient/{id}` | PETi patsiendi lugemine (UC-AHD-091); `id` on MPI Patient'i id. Kättesaadav ainult teenuse otsekasutusel, vt allpool. | Tervishoiutöötaja: seansi patsient, kui see on olemas, peab olema see patsient või temaga seotud. Patsient ja esindajad: ainult see patsient või temaga seotud isik. Ootel või kehtiv usaldusisik: ainult patsient, kelle usaldusisik ta on, ka seotud isikud. Muul juhul `403` `AHD-037`. Seejärel peab patsiendil või temaga seotud isikul olema kustutamata PET (eeltäidetud või kinnitatud), muul juhul `404` `AHD-036`. Alles siis loetakse patsient MPI-st. |

Otsinguparameetrid:

| Parameeter | Kardinaalsus | Kirjeldus |
| --- | --- | --- |
| `_id` | `1..1` | MPI Patient'i id. Puudumisel või tühja väärtuse korral: `AHD-006`; mitme väärtuse korral: `AHD-008`; kui see ei ole FHIR-i id: `AHD-035`. |
| `_profile` | `1..1` | Üks profiili URL ilma versioonita: `https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee`. Puudumisel: `AHD-006`; mis tahes muu profiili või komadega eraldatud loendi korral: `AHD-035`. |
| `_count` | `0..1` | Lehe suurus; vaikimisi 10, maksimaalselt 200. `_count=0` tagastab ainult koguarvu. |
| `_page` | `0..1` | Lehe number, alates ühest. |

Vastuses on ainult MPI Patient'i id, `meta.versionId` ja `meta.lastUpdated`, MPI identifikaatoritest Eesti isikukood ja välisriigi isikukoodid (tüüp `ni`) ning MPI esimene nimi. Muid MPI identifikaatoreid (ka välisriigi passi, kodakondsuskaardi ega juhiloa numbrit) ega elemente (kontaktid, aadress, sünniaeg, lingid) ei tagastata.

Pöörduja seost kontrollitakse enne PETi, nii et seoseta pöördujale vastatakse veaga `403` `AHD-037` ka siis, kui patsiendil PETi ei ole. Kui MPI id-d ei tunne, vastatakse seoseta pöördujale veaga `403` `AHD-037` ja seansi patsiendita tervishoiutöötajale veaga `404` `AHD-036`. Kui PETiga patsienti MPI ei tagasta või tal ei ole MPI-s Eesti isikukoodi ega välisriigi isikukoodi, vastatakse veaga `400` `AHD-083`. Versiooni lugemist ja ajalugu ei toetata: päringutele `GET /Patient/{id}/_history` ja `GET /Patient/{id}/_history/{vid}` vastatakse nagu igale muule API-s puuduvale teele veaga `405` `AHD-087`, sõltumata pöörduja õigustest ja enne MPI päringut. Kui id või `_id` ei ole FHIR-i id, näiteks `_history` päringus `GET /Patient/_history`, vastatakse enne MPI päringut veaga `400` `AHD-035`. Õnnestunud lugemine kantakse patsiendi andmejälgijasse.

Teenus ei anna Patient'ile oma id-sid; Patient on MPI Patient. CapabilityStatement'is olev Patient'i otsinguparameeter `identifier` on olemas ainult teiste ressursside ahelotsingute `patient.identifier` lahendamiseks; Patient'i otsing ise vastab sellele veaga `AHD-007`. Muid Patient'i interaktsioone ei ole.

FIS-i lüüsi kaudu kasutage otsingut ja saatke `_profile`: FIS suunab Patient'i otsingu profiili järgi PET teenusesse, id järgi lugemise aga MPI-sse. `_profile` on Patient'i otsingus kohustuslik ka teenuse otsekasutusel; reeglid on loetletud jaotises [Otsingud](api-rules.html#searches).

```http
GET /ahd/fhir/Patient?_id=123&_profile=https://fhir.ee/ahd/StructureDefinition/ahd-patient-for-trustee HTTP/1.1
Accept: application/fhir+json
```

#### Provenance (allkirja andmed)

Profiilid: [Usaldusisiku allkirja Provenance](StructureDefinition-ahd-trustee-signature-provenance.html) ja [PETi allkirja Provenance](StructureDefinition-ahd-signature-provenance.html)

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `GET /Provenance` | PETi või usaldusisiku allkirja andmete otsing (UC-AHD-052 ja UC-AHD-061). | Nõutud on `target` või `_id` (`AHD-006`). Teise patsiendi PETi allkiri: `403` `AHD-037`. |

Otsinguparameetrid:

| Parameeter | Kardinaalsus | Kirjeldus |
| --- | --- | --- |
| `target` | `0..1` | Allkirjastatud `QuestionnaireResponse/{id}` või `RelatedPerson/{id}`. Usaldusisiku allkirjade jaoks on toetatud ahelparameetrid `target:RelatedPerson.identifier`, `target:RelatedPerson.patient` (ka `.identifier`) ja `target:RelatedPerson.active`. |
| `_id` | `0..1` | Provenance'i loogiline id; nõutud, kui `target` puudub. Tagastab nimetatud allkirja, ka PETi varasema versiooni allkirja. |
| `_include` | `0..*` | `Provenance:entity:Binary` mõlema sihtmärgi tüübi korral; `Provenance:target:RelatedPerson` usaldusisiku allkirjade korral. |
| `_count` | `0..1` | Lehe suurus; vaikimisi 10, maksimaalselt 200. `_count=0` tagastab ainult koguarvu. |
| `_page` | `0..1` | Lehe number, alates ühest. |

Iga PETi kinnitamine, ka uuesti kinnitamine, allkirjastab PETi uue versiooni oma allkirja ja allkirjastatud Binary'ga. Otsing `target=QuestionnaireResponse/{id}` tagastab ainult PETi viimase allkirjastatud versiooni allkirja ja `_include=Provenance:entity:Binary` ainult selle Binary. Kui PET tühistati, tagastatakse selle viimane allkiri patsiendile ja esindajatele; tervishoiutöötaja `entered-in-error` PETi allkirja ei näe. PETi allkirja otsingule kehtivad PETi juurdepääsureeglid: teise patsiendi PETi korral vastatakse nagu selle lugemisel veaga `403` `AHD-037`, tundmatu PETi id korral on tulemus tühi.

Kirjed järjestatakse id järgi. Patsiendi rollis on usaldusisiku enda päring selline usaldusisiku allkirja otsing, mille isikufilter (`target=RelatedPerson/{id}` või `target:RelatedPerson.identifier`) nimetab seansi kasutaja enda kirjet või isikukoodi. Kui parameetri `target:RelatedPerson.patient` korral on antud mis tahes muu korrektse kujuga väärtus, on see tavaline filter. Ilma selle parameetrita vastatakse sellele veaga `403` `AHD-037`. Kui `_id` nimetab usaldusisiku allkirja, mida kasutaja näha ei tohi, on tulemus sama tühi nagu tundmatu id korral. Kui `_id` nimetab teise patsiendi PETi allkirja, vastatakse nagu selle PETi `target`-otsingule veaga `403` `AHD-037`.

<a id="operationdefinition-operation-contracts"></a>
#### OperationDefinition (operatsioonide lepingud)

Teenus annab oma operatsioonide definitsioonid: `ahd-complete`, `ahd-cancel`, `ahd-pdf`, `ahd-validate`, `ahd-task-complete`, `ahd-task-reject`, `ahd-trustee-confirm` ja `ahd-observation-cancel`. Mõlemad interaktsioonid on avalikud nagu `GET /metadata`.

| Meetod ja tee | Kirjeldus | Peamised äriloogika reeglid |
| --- | --- | --- |
| `GET /OperationDefinition` | Operatsioonide definitsioonide loetelu. | Valikuline `_id` (üks või mitu id-d); `_count` siin ei piirata. |
| `GET /OperationDefinition/{id}` | Ühe operatsiooni definitsiooni lugemine, näiteks `ahd-complete`. | Antakse versioonina 1; ajalugu ei ole. |
