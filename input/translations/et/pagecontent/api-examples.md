See leht seob kliendirakenduse kasutatavad otspunktid nende päringu- ja vastusenäidetega ning sisaldab näiteid, mis ei ole seotud ühe ressursiga. `GET /metadata` ja Integrity teenuse versioonide lugemise kohta näidet ei ole. Leht on osa [PET FHIR API](api.html) kirjeldusest.

<a id="endpoint-to-example-map"></a>
### Otspunktide ja näidete vastavus

| Otspunkt | Päringu näide | Õnnestunud vastus | Oluline reegel |
| --- | --- | --- | --- |
| `GET /QuestionnaireResponse/{id}` | [Lugemise päring](api-examples-pet.html#example-read) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Kehtiv versioon. |
| `GET /QuestionnaireResponse/{id}/_history/{versionId}` | [Versiooni lugemise päring](api-examples-pet.html#example-vread) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Mõlemad id-d on nõutud. |
| `POST /QuestionnaireResponse` | [PETi loomine](api-examples-pet.html#example-qr-write) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Loob ainult `in-progress` PETi. |
| `PUT /QuestionnaireResponse/{id}` | [PETi muutmine](api-examples-pet.html#example-qr-write) | [QuestionnaireResponse](api-examples-pet.html#example-qr-resource) | Tee ja keha id-d peavad kattuma. |
| `DELETE /QuestionnaireResponse/{id}` | [Kustutamise päring](api-examples-pet.html#example-delete) | [Sisuta vastus](api-examples-pet.html#example-no-content) | Ainult eeltäidetud PET. |
| `GET /QuestionnaireResponse` | [PETi otsing](api-examples-pet.html#example-qr-search) | [Otsingu Bundle](api-examples-pet.html#example-qr-search-result) | Nõuab parameetrit `patient` või `_id`. |
| `POST /QuestionnaireResponse/$complete` | [Paberkinnitus](api-examples-pet.html#example-paper-complete) | [Paberkinnituse Parameters](api-examples-pet.html#example-qr-paper-complete-result) | Uus PET; täpselt üks `bundle` või `signedBinary`. |
| `POST /QuestionnaireResponse/{id}/$complete` | [Digitaalne kinnitus](api-examples-pet.html#example-digital-complete) | [Digitaalse kinnituse Parameters](api-examples-pet.html#example-qr-digital-complete-result) | Olemasolev PET; täpselt üks `bundle` või `signedBinary`; PETil on URL-i `id`. |
| `GET /QuestionnaireResponse/$pdf` | [PDF-i päring](api-examples-pet.html#example-pdf) | [PDF Binary](api-examples-pet.html#example-pdf-result) | Täpselt üks parameetritest `_id`, `patient` või `patient.identifier`. |
| `POST /QuestionnaireResponse/$pdf` | [PDF-i päring Parameters-kehaga](api-examples-pet.html#example-pdf-post) | [PDF Binary](api-examples-pet.html#example-pdf-result) | Ainult see kuju võtab parameetri `questionnaireResponse`. |
| `POST /QuestionnaireResponse/$validate` | [PETi valideerimine](#example-validate) | [Valideerimise tulemus](#example-validate-result) | HTTP 200 ka siis, kui sisukontroll ebaõnnestub. |
| `POST /QuestionnaireResponse/{id}/$cancel` | [Tühistamise päring](api-examples-pet.html#example-cancel) | [Tühi õnnestunud vastus](api-examples-pet.html#example-empty-success) | Sisendparameetreid ei ole; iga parameeter annab vea `AHD-007`. |
| `POST /Observation` | [Otsuse loomine](api-examples-other.html#example-observation-write) | [Observation](api-examples-other.html#example-observation-resource) | Ainult arst. |
| `GET /Observation` | [Otsuste otsing](api-examples-other.html#example-observation-search) | [Observation'i Bundle](api-examples-other.html#example-observation-search-result) | `patient` ja `_profile` on kohustuslikud. |
| `POST /Observation/{id}/$cancel` | [Tühistamise päring](api-examples-pet.html#example-cancel) | [Tühi õnnestunud vastus](api-examples-pet.html#example-empty-success) | Sisendparameetreid ei ole; iga parameeter annab vea `AHD-007`. |
| `POST /Task` | [Kutse loomine](api-examples-other.html#example-task-write) | [Task](api-examples-other.html#example-task-resource) | Patsient ja kutse saaja isikukood on nõutud. |
| `GET /Task` | [Kutsete otsing](api-examples-other.html#example-task-search) | [Task'i Bundle](api-examples-other.html#example-task-search-result) | Nõutud parameetrid sõltuvad pöördujast. |
| `DELETE /Task/{id}` | [Kustutamise päring](api-examples-pet.html#example-delete) | [Sisuta vastus](api-examples-pet.html#example-no-content) | Ainult `requested` kutse. |
| `POST /Task/{id}/$complete` | [Kutse vastuvõtmine](api-examples-other.html#example-task-complete) | [Vastuvõtmise Parameters](api-examples-other.html#example-task-complete-result) | Allkirjastaja peab olema kutse saaja; allkirjastatud RelatedPerson nimetab kutse PETi. |
| `POST /Task/{id}/$reject` | [Kutsest keeldumine](api-examples-other.html#example-task-reject) | [Keeldumise Parameters](api-examples-other.html#example-task-reject-result) | Sisendparameetreid ei ole; iga parameeter annab vea `AHD-007`. |
| `GET /RelatedPerson/{id}` | [Usaldusisiku lugemine](api-examples-other.html#example-related-person-read) | [RelatedPerson](api-examples-other.html#example-related-person-resource) | Pöördujal peab olema õigus patsiendi andmetele. |
| `GET /RelatedPerson` | [Usaldusisikute otsing](api-examples-other.html#example-related-person-search) | [RelatedPerson'i Bundle](api-examples-other.html#example-related-person-search-result) | `_profile` on kohustuslik; teised nõutud parameetrid sõltuvad pöördujast. |
| `GET /RelatedPerson/{witness id}` | [Tunnistaja lugemine](api-examples-other.html#example-witness-read) | [RelatedPerson](api-examples-other.html#example-witness-resource) | Versiooni lugemist ei ole. |
| `DELETE /RelatedPerson/{id}` | [Kustutamise päring](api-examples-pet.html#example-delete) | [Sisuta vastus](api-examples-pet.html#example-no-content) | Kehtivad PETi ja autoriseerimise reeglid. |
| `POST /RelatedPerson/$confirm` | [Paberkinnitus](api-examples-other.html#example-related-person-confirm) | [Kinnituse Parameters](api-examples-other.html#example-related-person-confirm-result) | Arst, hambaarst, õde või ämmaemand; täpselt üks `bundle`. |
| `GET /Patient?_id={id}`, `GET /Patient/{id}` | [Patsiendi lugemine](api-examples-other.html#example-patient-read) | [Patient](api-examples-other.html#example-patient-resource) | PET peab olemas olema; pöördujal peab olema õigus patsiendi andmetele. Otsing nõuab parameetreid `_id` ja `_profile` ning tagastab sama Patient'i ainsa kirjena. |
| `GET /Provenance` | [Provenance'i otsing](api-examples-other.html#example-provenance-search) | [Provenance'i Bundle](api-examples-other.html#example-provenance-search-result) | Nõuab parameetrit `target` või `_id`. |
| `GET /OperationDefinition` | [Operatsioonide definitsioonide otsing](#example-operation-definition-search) | [OperationDefinition'i Bundle](#example-operation-definition-search-result) | Tõendit ei nõuta. |
| `GET /OperationDefinition/{id}` | [Operatsiooni definitsiooni lugemine](#example-operation-definition-read) | [OperationDefinition](#example-operation-definition-resource) | Tõendit ei nõuta; ainult versioon 1. |
| Iga ebaõnnestunud päring | – | [Veavastus](#example-operation-outcome) | Hinnake HTTP olekut ja välja `issue.details.coding`. |
| Iga päringute piirangut ületav päring | – | [Päringute piirang ületatud](#example-throttled) | HTTP 429; oodake `Retry-After` aeg ära. |

### Päringu- ja vastusenäited

JSON-näited on täielikud FHIR-i ressursid, mis täidavad PETi profiilide kohustuslikud elemendid. Vastused (`item`) on välja jäetud. Identifikaatorid ja päised on illustreerivad.

Juhendi näidisinstantsid näitavad samu ressursse koos vastustega: [digitaalselt allkirjastatud PET](QuestionnaireResponse-ahd-questionnaire-response-example.html), [eeltäidetud PET allkirjastamise tähtajaga](QuestionnaireResponse-ahd-questionnaire-response-prefilled-example.html), [paberkinnituse päring tunnistajaga](Parameters-ahd-complete-paper-request-example.html), [digitaalse allkirja Provenance](Provenance-ahd-signature-provenance-example.html), [nõustamise otsused](Observation-ahd-counseling-positive-result-example.html), [kutse](Task-ahd-trustee-request-task-example.html), [usaldusisik](RelatedPerson-ahd-trustee-example.html), [usaldusisiku paberkinnituse päring](Parameters-ahd-trustee-confirm-request-example.html) ja [tunnistaja](RelatedPerson-witness-example.html).

<a id="example-operation-definition-search"></a>
#### Operatsioonide definitsioonide lugemine

Mõlemale päringule vastatakse ilma tõendita.

```http
GET /ahd/fhir/OperationDefinition?_id=ahd-observation-cancel HTTP/1.1
Accept: application/fhir+json
```

<a id="example-operation-definition-search-result"></a>
Ilma parameetrita `_id` on Bundle'is kõik definitsioonid; `description` on siin lühendatud:

```json
{
  "resourceType": "Bundle",
  "type": "searchset",
  "total": 1,
  "entry": [{
    "resource": {
      "resourceType": "OperationDefinition",
      "id": "ahd-observation-cancel",
      "url": "https://fhir.ee/ahd/OperationDefinition/ahd-observation-cancel",
      "version": "0.1.0",
      "name": "AHDObservationCancel",
      "title": "Counseling decision cancellation ($cancel)",
      "status": "active",
      "kind": "operation",
      "experimental": false,
      "publisher": "TEHIK",
      "description": "UC-AHD-069: cancels a mistakenly registered counseling decision.",
      "affectsState": true,
      "code": "cancel",
      "resource": ["Observation"],
      "system": false,
      "type": false,
      "instance": true
    },
    "search": { "mode": "match" }
  }]
}
```

<a id="example-operation-definition-read"></a>
```http
GET /ahd/fhir/OperationDefinition/ahd-observation-cancel HTTP/1.1
Accept: application/fhir+json
```

<a id="example-operation-definition-resource"></a>
Vastuses HTTP 200 on definitsioon (`description` on siin lühendatud):

```json
{
  "resourceType": "OperationDefinition",
  "id": "ahd-observation-cancel",
  "url": "https://fhir.ee/ahd/OperationDefinition/ahd-observation-cancel",
  "version": "0.1.0",
  "name": "AHDObservationCancel",
  "title": "Counseling decision cancellation ($cancel)",
  "status": "active",
  "kind": "operation",
  "experimental": false,
  "publisher": "TEHIK",
  "description": "UC-AHD-069: cancels a mistakenly registered counseling decision.",
  "affectsState": true,
  "code": "cancel",
  "resource": ["Observation"],
  "system": false,
  "type": false,
  "instance": true
}
```

<a id="example-validate"></a>
#### PETi valideerimine enne allkirjastamist

`POST /ahd/fhir/QuestionnaireResponse/$validate`, PET päringu kehana. PETil on selle salvestatud PETi id, mille see kinnitab; ilma id-ta valideeritakse see uue PETina.

```json
{
  "resourceType": "QuestionnaireResponse",
  "id": "ahd-123",
  "meta": { "profile": ["https://fhir.ee/ahd/StructureDefinition/ahd-content"] },
  "extension": [{
    "url": "https://fhir.ee/ahd/StructureDefinition/ahd-signed-digitally",
    "valueBoolean": true
  }],
  "questionnaire": "https://fhir.ee/qre/Questionnaire-AHD|1.1.0",
  "status": "completed",
  "subject": { "reference": "Patient/123" },
  "author": { "reference": "Patient/123" },
  "language": "et"
}
```

<a id="example-validate-result"></a>
Kontrolli läbinud PETi korral tagastatakse information-teade. Kui sisukontroll ebaõnnestub, vastatakse koodiga HTTP 200 ja veateatega, mis on [veavastuse](#example-operation-outcome) kujul.

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "information",
    "code": "informational",
    "details": { "text": "All OK" }
  }]
}
```

<a id="example-operation-outcome"></a>
#### Veavastus

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "error",
    "code": "invalid",
    "details": {
      "coding": [{ "system": "https://ahd.tehik.ee/issue", "code": "AHD-035" }],
      "text": "Invalid 'status' parameter value, allowed values: in-progress, completed"
    }
  }]
}
```

<a id="example-throttled"></a>
#### Päringute piirang ületatud

```http
HTTP/1.1 429 Too Many Requests
Retry-After: 1
```

```json
{
  "resourceType": "OperationOutcome",
  "issue": [{
    "severity": "error",
    "code": "throttled",
    "details": { "text": "Too many requests, try again later" }
  }]
}
```
