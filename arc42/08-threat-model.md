---
type: architecture
scope: Architecture
subject: "What KINETIC defends against, and which layer answers each technique"
artifact: arc42-08-threat-model
status: draft
owner: "@atterdag"
concepts: [arc42, threat-model, agentic-attacks]
tags: [architecture, kinetic, arc42]
sources:
  - "[FBI FLASH-20261113-001, ARTEX](https://www.ic3.gov/csa/2026/261113.pdf)"
  - "[Cyllex: ARTEX intrusions](https://cyllex.io/blog/posts/artex-agentic-intrusion-framework.html)"
date: 2026-12-24
---

# 8. Threat model

Part of the [arc42 documentation](README.md).

**You learn here:** whom we expect as an attacker, what they do, and which layer answers. A **threat model** is a list of what can go wrong, made before it does.

## The reference threat

An attacker who uses AI agents to scan, exploit and move at machine speed. ARTEX is the documented example. The FBI alert says that it:

- has been used maliciously since at least August 2026, across many sectors;
- is good at finding neglected systems, such as partner portals and legacy services;
- is noisy, but leaves little time to respond.

The design must not depend on recognising one tool, because copies and variants circulate.

## Techniques and layers

Read a row from left to right: who stops it first, who is next, and who sees it.

![Which layer answers which attack](../assets/diagrams/threats-by-layer.svg)

A row with only one "First" and one "Next" is where the design is thin.

| Technique | In plain words | First barrier | If that fails |
| :-- | :-- | :-- | :-- |
| Exploiting a public application | Using a flaw in something that faces the internet | [Edge](../layers/edge.md) | [Kernel](../layers/kernel.md), [Network](../layers/network.md) |
| [Web shell](https://attack.mitre.org/techniques/T1505/003/) | Leaving a small page on a web server that runs commands | [Kernel](../layers/kernel.md) | [Network](../layers/network.md), [Telemetry](../layers/telemetry.md) |
| Leaked or hard-coded credentials | Finding a password in source code | [Kernel](../layers/kernel.md), before merge | [Identity](../layers/identity.md), [Edge](../layers/edge.md) |
| [Password spraying](https://owasp.org/www-community/attacks/Password_Spraying_Attack) | Trying one common password on many accounts | [Edge](../layers/edge.md) | [Telemetry](../layers/telemetry.md) |
| [Cloud metadata abuse](https://attack.mitre.org/techniques/T1552/005/) | Asking the cloud's internal address for the machine's own credentials | [Network](../layers/network.md) | [Identity](../layers/identity.md) |
| Supply-chain compromise | Hiding harmful code in something we install, or in a change that we are asked to accept | [Kernel](../layers/kernel.md), before merge and at admission | [Intent](../layers/intent.md): a second person, and runners that open one target each. [Network](../layers/network.md) |
| [Pass-the-ticket, pass-the-hash](https://attack.mitre.org/techniques/T1550/) | Using a stolen proof of sign-in instead of the password | [Control](../layers/control.md): a proof opens one service only | [Network](../layers/network.md), [Telemetry](../layers/telemetry.md) |
| Forgotten or legacy systems | Entering through what nobody looks after | [Intent](../layers/intent.md) | [Network](../layers/network.md) |
| Misuse of a valid service identity | Asking for things in the name of a stolen service | [Control](../layers/control.md): the called service decides | [Network](../layers/network.md), [Telemetry](../layers/telemetry.md) |
| Sending data out | Copying what was found to the attacker | [Edge](../layers/edge.md), outbound | [Network](../layers/network.md) |
| Stolen administrator account or session | Working as somebody who may change the platform | [Edge](../layers/edge.md): hardware key and listed device | [Control](../layers/control.md), [Intent](../layers/intent.md): a second person |
| Takeover of a service that decides about access | Using Keycloak, SPIRE, OPA or midPoint against us | [Kernel](../layers/kernel.md): its declared role | [Network](../layers/network.md), [Control](../layers/control.md) |
| Misuse of an AI agent | Tricking or stealing an agent that works for a person | [Control](../layers/control.md): agent and person must both be allowed | [Edge](../layers/edge.md), outbound. [Telemetry](../layers/telemetry.md) |
| Attack on the out-of-band road | Coming in where only repairers should | [Edge](../layers/edge.md): listed computer, password, code | [Telemetry](../layers/telemetry.md) |

The techniques come from the FBI alert, except password spraying (Cyllex) and the last six rows, which are our additions. The mapping to layers is our own assessment and has not been tested.

Three things to know about the table:

- **It shows the finished design.** The device check comes with EN17 of the [runway](07-runway.md#six-more-enablers), and automatic suspension with EN16. Until then a person suspends by hand, and those rows are thinner.
- **Telemetry is "next" where it can lead to a suspension** ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)). It records first, and the refusal happens at the next request.
- **A service that decides about access can lie inside its role.** A stolen Keycloak that signs a wrong token does what it always does. Only a second look elsewhere helps, for example at OPA ([ADR-0038](../adr/0038-trust-nothing-by-itself-and-act-when-anything-leaves-its-declared-role.md)).

## Four times

A barrier falls one day. What counts then is time ([ADR-0036](../adr/0036-slow-watch-and-steer-an-intruder-instead-of-only-refusing.md)):

| Time | Question | What makes it better |
| :-- | :-- | :-- |
| **To the goal** | How long does an attacker need to reach what matters? | Five zones, a proof for each call, decoys |
| **To notice** | How long until we know? | Alerts, decoys, declared roles |
| **To decide** | How long until a person knows what to do? | Three practised levels of suspension |
| **To close** | How long until the chain is closed? | One signed list that every entrance asks |

```mermaid
flowchart LR
    N["To notice"] --> D["To decide"] --> C["To close"] --> Q{"Together shorter than<br/>the time to the goal?"}
    Q -- yes --> H["The design holds"]
    Q -- no --> G["Slow the attacker,<br/>or close sooner"]
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef h fill:#0F766E,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    class N,D,C k
    class Q d
    class H h
    class G n
```

None of the four has been measured. The closed range is the place to do it. **A decoy is not in the table above, on purpose:** it gives time and knowledge, and stops nobody.

## How each row is tested

A table like this is a promise. [ADR-0022](../adr/0022-test-every-layer-continuously-in-three-ways.md) decides how it is checked, again and again:

```mermaid
flowchart LR
    A["1. Attack with<br/>every layer in place"] --> B{"Stopped by the<br/>first barrier,<br/>and seen?"}
    B -- yes --> C["2. Switch off the<br/>first barrier"]
    C --> D["3. Same attack<br/>again"]
    D --> E{"Stopped by the<br/>next layer, or<br/>a person told?"}
    E -- yes --> F["The row holds"]
    B -- no --> G["A gap to repair"]
    E -- no --> G
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef h fill:#0F766E,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    class A,C,D k
    class B,E d
    class F h
    class G n
```

"Seen" means that Telemetry has the event. What the attack tool reports does not count. In two rows, password spraying and the out-of-band road, Telemetry is itself the only next layer. It stops nothing, so those rows hold only when a person is told in time. In the closed range, the four times are written down as well.

An attacker with AI agents then looks for ways in that are *not* in the table, in a closed copy of the environment. What it finds becomes a new row. The idea is explained in [testing the layers](08-concepts-explained.md#testing-the-layers).

## Not covered yet

- Two insiders who work together, or a reviewer who does not see it. One person alone cannot approve their own change or open their own access.
- Harmful software in an administrator's own session. It can use both identities while the person works, on that computer only. Harmful changes still need a second person.
- SSH and other access without HTTP. Nothing asks there whether an identity is suspended.
- Calls between services in one cluster, until EN9: the called service does not check its caller yet.
- Attacks on the hardware or firmware.
- Denial of service larger than the internet connection.
- Windows endpoints and Active Directory hardening.
