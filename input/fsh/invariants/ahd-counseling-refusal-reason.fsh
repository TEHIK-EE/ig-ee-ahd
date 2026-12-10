Invariant: ahd-counseling-reason
Description: "A negative decision (valueBoolean = false) must carry the reason (note). A positive decision needs no reason, but may carry one."
Severity: #error
Expression: "(value.ofType(boolean) = false implies note.exists())"
