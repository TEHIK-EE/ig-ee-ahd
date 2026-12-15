Invariant: ahd-provenance-entity-absent
Description: "A Provenance submitted as signature metadata SHALL NOT reference a digital container – the entity element must be absent."
Severity: #error
Expression: "entry.resource.ofType(Provenance).entity.empty()"
