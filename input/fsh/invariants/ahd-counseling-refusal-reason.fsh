Invariant: ahd-counseling-reason
Description: "Negatiivse otsuse (valueBoolean = false) korral peab põhjus (note) olema esitatud. Positiivse otsuse korral põhjendust vaja ei ole, kuid see on lubatud."
Severity: #error
Expression: "(value.ofType(boolean) = false implies note.exists())"
