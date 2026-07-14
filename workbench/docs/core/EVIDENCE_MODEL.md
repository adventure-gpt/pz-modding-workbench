# Evidence and Knowledge Model

## Evidence Precedence

`runtime observation` and `exact bytecode/source` outrank documentation; exact
installed dependency documentation outranks generic examples; hypotheses never
become facts through repetition.

## Required Labels

- `observation`: directly seen in a log, file, runtime, save, or packet.
- `constraint`: behavior the result must preserve.
- `hypothesis`: falsifiable explanation not yet proved.
- `confirmed`: supported by exact code/runtime evidence and a reproduction.
- `superseded`: formerly useful conclusion replaced by stronger evidence.
- `unknown`: a named gap with a proposed experiment.

## Citation Format

Durable technical notes identify:

- Game/dependency version and SHA-256.
- File/class/method or runtime log/test.
- Client/server/runtime surface.
- Confidence and counterexamples.
- Regression test, if behavior can recur.

## User Feedback

Preserve the original intent, but do not convert a symptom description directly
into an implementation. Record the exact feedback, generalized rule, scope,
exceptions, status, and the evidence that validated the interpretation.
