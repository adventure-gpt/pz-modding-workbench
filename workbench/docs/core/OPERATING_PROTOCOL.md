# Operating Protocol

## Intake

1. Start a workbench turn before editing.
2. Capture exact environment, process, repository, install, and dependency state.
3. Restate the requested outcome as observable behavior.
4. Separate observations, constraints, assumptions, and proposed explanations.
5. Identify every runtime and authority boundary involved.

## Research

1. Trace the complete vanilla path for the affected interaction.
2. Inspect every existing mod wrapper, event listener, patch, and transport layer.
3. Verify Java methods and Lua globals against exact Build 42.19 artifacts.
4. Search comparable installed mods when the problem is already solved elsewhere.
5. Record competing hypotheses and evidence capable of disproving each one.

## Design

1. Write invariants before code. Examples: one physical owner per item ID; one
   authoritative transaction; no helper containers serialized over the network.
2. Choose the smallest architecture that satisfies the entire behavioral path.
3. Specify rollback, cancellation, retry, migration, compatibility, and logging.
4. Select tests from the risk matrix before implementation.

## Implementation

1. Preserve vanilla behavior when the mod is not needed.
2. Keep client presentation and server authority separate.
3. Add bounded diagnostics at uncertain boundaries, not high-frequency spam.
4. Update architecture, incident, and contract documentation with the code.

## Verification

1. Run static and contract checks.
2. Run every real runtime required by the risk matrix.
3. Compare source, built artifact, installed copy, and upload package.
4. Verify logs contain neither new errors nor hidden fallback behavior.
5. Give the author an exact, short in-game test checklist.

## Retrospective

Every turn records the initial model, disproven assumptions, decisive evidence,
generalized feedback, missing resources, regression coverage, uncertainty, and
documentation changes. Promote only reviewed durable lessons.
