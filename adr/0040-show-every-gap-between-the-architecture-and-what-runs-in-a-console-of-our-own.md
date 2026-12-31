# 40. Show every gap between the architecture and what runs in a console of our own

Date: 2026-12-31

## Status

Accepted

## Context

KINETIC has 93 requirements, and each names a way to verify it. Nothing yet says, for one real environment, which of them are met, which are not, and which nobody has looked at.

[Perses](0027-show-telemetry-with-perses-and-alert-with-vmalert.md) does not answer this. It is a general tool for dashboards: it draws what is in the stores. A dashboard has no view on what *should* be there. A control that was never installed sends nothing, so it leaves an empty place on a dashboard, or none at all.

The maintainer decided on 2026-12-31 what is wanted instead: a console with one purpose, which is to monitor and evaluate the gaps in an implementation of KINETIC.

[ADR-0006](0006-reuse-open-source-projects-and-write-mainly-glue-code.md) allows a program of our own that judges only with an ADR of its own, which says what was examined and why it does not fit. This is that record.

## Decision

**A console of our own compares the requirements of the architecture with what runs, and shows every gap. Perses shows measurements, vmalert warns, and the console does neither.**

| Question | Answered by |
| :-- | :-- |
| What is happening? | Perses |
| Must a person act now? | vmalert, Alertmanager and ntfy |
| **Is what we built what we designed, and what is missing?** | **The console** |

```mermaid
flowchart LR
    R["Requirements<br/>and runway<br/>in Git"] --> C["<b>Console</b><br/>compares"]
    D["Exceptions<br/>in Git"] --> C
    T["Results of tests<br/>from the log store"] --> C
    S["Settings and states<br/>of what runs"] --> C
    C --> G["Every requirement,<br/>with its answer"] --> H["A person<br/>decides"]
    H -- "a change,<br/>through the gates" --> R
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef h fill:#0F766E,stroke:#162436,color:#FFFFFF
    class R,D,T,S k
    class C,G d
    class H h
```

### Five answers

Each requirement has exactly one:

| Answer | Meaning |
| :-- | :-- |
| **Shown** | The test that the requirement names has passed, with a date and a version, and is not too old |
| **Sign only** | Settings or states look right. The test has not been run |
| **Gap** | A test failed, or a setting contradicts the requirement |
| **Not known** | Nobody looked, or the evidence could not be read |
| **Not its turn** | The enabler that brings it has not begun |

A gap may carry an exception with a reason, an owner and an end date. It stays a gap, and shows the exception beside it.

### Rules

1. **The architecture is the yardstick.** The list of requirements comes from this repository, in a version that the console names. A requirement that the console cannot check is on the list too, as "Not known".
2. **"Not known" never counts as met,** and neither does "Sign only".
3. **It judges no test.** The result of a test comes from the log store, as [ADR-0022](0022-test-every-layer-continuously-in-three-ways.md) decided.
4. **It only reads.** It repairs nothing and holds no credential that can change anything. Only systems deploy ([ADR-0037](0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)).
5. **Nothing depends on it.** If it stops, every control and every alert continues.
6. **Exceptions are in Git,** and a second person approves them. On a single computer without the platform, a local file may take that place, and the console says so.
7. **It grows with the runway.** A layer is connected when its enabler begins, and not before. The console can then help to judge the gate of that enabler.
8. **It is a map of weaknesses.** It is reached like every management interface, and its content is never public.

It belongs to the Intent layer, because it compares intent with reality. It also shows the register of products of [ADR-0035](0035-judge-each-product-by-the-capability-that-it-provides.md) once that exists, and does not keep a second one.

## Options considered

Compared from documentation on 2026-12-31. None was installed or tested.

| Option | For | Against |
| :-- | :-- | :-- |
| **A console of our own** | Knows requirements, enablers and gates. Works on one computer before the platform exists. Small, and only reads | Our own code to maintain, and it can be wrong like any other |
| Perses | Already in the design | Shows what is measured. Does not know what is missing |
| [CISO Assistant](https://github.com/intuitem/ciso-assistant-community), community edition | Accepts frameworks of our own, manages evidence, and has an API. AGPL-3.0 | Made for risk, audits and compliance of an organisation. Reading settings from hosts and knowing the runway would still be our code. An enterprise part has another licence |
| [OSCAL Compass](https://github.com/oscal-compass) | Turns requirements in the OSCAL format of NIST into policy, and collects results from Kyverno. Apache-2.0, a CNCF Sandbox project | Has plug-ins for few policy engines, and none is documented for most of our controls. Our requirements would have to be kept in OSCAL |
| A page in Git, filled in by hand | No code | Old after a week, and nobody sees it |

**OSCAL is worth a second look** as the format in which the console writes its result, so that other tools can read it. This is open.

## Consequences

**Easier:** Answering "how far are we?" for each layer. Seeing what nobody has looked at. Preparing a gate. Telling a sign from proof.

**Harder:** Requirements need a form that a program can read. Each check has to be kept in step with its requirement. A console that shows much green invites trust that it has not earned, so rule 2 matters most.

**Follows from this decision, and not done yet:** the project table of the Intent layer, the list of our own code in section 8, the building blocks and the C4 model, a place on the runway, and a joint for each source that the console reads.

## Verification

This works when:

1. the console lists every requirement of the version that it names, and a requirement added in this repository appears without a change to the program;
2. a control that is switched off on purpose becomes a gap, and one whose evidence cannot be read becomes "Not known";
3. a check of settings alone never leads to "Shown";
4. the account of the console is refused when it tries to change something;
5. the console is stopped, and an alert still reaches a person.

Nothing has been tested.

## Open

- How old may evidence be before "Shown" becomes "Not known"? The register of ADR-0035 needs the same answer.
- Is there one console for each environment, or one for all? An administrator's computer can use it alone.
- Who may see it? The privileged realm is the first candidate.

## Sources

- [CISO Assistant, README](https://github.com/intuitem/ciso-assistant-community/blob/main/README.md): custom frameworks, evidence, API
- [OSCAL Compass, Compliance-to-Policy](https://github.com/oscal-compass/compliance-to-policy-go/blob/main/README.md): results from policy engines, supported engines
- [Perses, README](https://github.com/perses/perses/blob/main/README.md): "first and foremost a dashboard tool"
- The five answers and the rules are our own.
