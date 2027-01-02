# 41. Let Teleport carry the daily privileged access, under the privilege gate

Date: 2027-01-01

## Status

Accepted

## Context

The Edge layer lets an administrator in two ways: NetBird opens the daily path to the management interfaces, and Guacamole is the out-of-band road for the day when the identity services are down ([ADR-0030](0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md), [ADR-0034](0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)). Neither gives a **privileged access management** product a place. A request to add one to the Edge layer opened this question.

What such a product must give the design, beyond what the three trust chains already give:

- **No stored secrets for consoles.** The design holds privileged accounts in a directory, and says nothing about how a console is actually opened. NetBird carries the administrator, but the interface behind it still relies on its own accounts and passwords.
- **Access that ends.** A session should expire, and an emergency opening should be asked for and approved, not taken for granted.
- **A record of what was done.** Threats of a stolen administrator account or session ([section 8](../arc42/08-threat-model.md)) are met by the hardware key and the listed device, but the session itself is not recorded or reviewable.

ADR-0035 already defines the capability "**Reach management interfaces**", with NetBird and an SSH jump host as the fallback. This record adds to that capability. It does not replace NetBird, which carries the network path, and not Guacamole, which must work when the identity services are down.

**The licence decides the product.** Teleport Community Edition binaries are under a commercial licence from version 16: a company may use them only below 100 employees and below $10M annual revenue ([Gravitational, March 2024](https://goteleport.com/blog/teleport-community-license/)). The source repository is AGPL-3.0, which the Open Source Initiative approves. It allows selling, but whoever offers a modified version over a network must offer its source as well. Built from that source, Teleport meets principle P7. The restricted binaries and the commercial edition need a written exception, as GitLab Premium already does ([ADR-0020](0020-allow-gitlab-in-place-of-forgejo.md)). The alternatives with an OSI-approved licence are OpenBao plus SSH certificates, or an SSH jump host. None of them records sessions or gives requests and approvals.

## Decision

**Teleport is the product for the capability "reach management interfaces with no stored secret, a recorded session, and access that ends". It sits in the Edge layer as the *privilege gate*: the only daily path from NetBird to a management interface. It is a candidate under [ADR-0035](0035-judge-each-product-by-the-capability-that-it-provides.md), and nothing is built until the gates below pass.**

1. **The privilege gate stands where the interfaces are.** An administrator reaches NetBird as before, and the management interface behind it only through Teleport. NetBird alone no longer reaches a management interface. The gate opens no path from the internet (EDG-01 still holds).
2. **Sign-in stays with the privileged chain.** Teleport trusts the privileged Keycloak over OpenID Connect with hardware keys ([ADR-0030](0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)), and accepts the device proof of [ADR-0032](0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md). Teleport holds no accounts of its own and stores no console password.
3. **Sessions are recorded and expire.** Every session to a management interface is recorded and sent to Telemetry. Every certificate expires within the time that ADR-0014 sets for workloads. A session that outlives its role raises an alert, as [ADR-0038](0038-trust-nothing-by-itself-and-act-when-anything-leaves-its-declared-role.md) requires.
4. **Emergency openings are asked for.** Opening a privileged account or a standing role is an access request that a second person approves, and the opening ends on its own. This serves the two-person rule of [ADR-0031](0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md) for privileged accounts.
5. **The licence question is answered first.** KINETIC uses the Community Edition built from source under AGPL-3.0, or the commercial edition, and the maintainer records the exception to P7 in this record before any build. Where the licence cannot be accepted, the fallback is an SSH jump host, the "next best" of the capability register.
6. **The out-of-band road is untouched.** Guacamole stays as it is ([ADR-0034](0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)). Teleport is a daily part, and its failure stops administration but never the repair road.

```mermaid
flowchart LR
    W["Administrator<br/>workstation"] -- "WireGuard" --> NB["Private access<br/>NetBird"]
    NB -- "Only daily path" --> PG["Privilege gate<br/>Teleport,<br/>candidate"]
    PG -- "Signs in with" --> KC["Privileged realm<br/>Keycloak"]
    PG -- "Records sessions to" --> TL["Telemetry"]
    PG -- "Opens, with a recorded<br/>and expiring session" --> MI["Management<br/>interfaces"]
    W -. "Only when identity<br/>services are down" -.-> OOB["Out-of-band road<br/>Guacamole"]
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    class PG,KC k
    class NB,MI,TL n
```

### Still open: no edition meets both this decision and P7

The maintainer accepted this record on 2 January 2027 with the licence still open. The maker's [feature matrix](https://goteleport.com/docs/feature-matrix/), read on the same day, shows that the licence also decides what the gate can do. Nothing here has been tested.

| This decision needs | Community Edition | Enterprise, on our own machines |
| :-- | :-- | :-- |
| Sign-in through the privileged Keycloak, over OpenID Connect (point 2) | **No.** GitHub is the only outside sign-in | Yes |
| Proof of the device (point 2) | **No** Device Trust | Yes |
| Recorded sessions, and certificates that end (point 3) | Yes | Yes |
| A request that a second person approves (point 4) | **No** dual authorisation. Roles can only be requested on the command line | Yes, in the separate product Identity Governance |
| Licence | AGPL-3.0 when built from source: meets P7 | Commercial: needs the written exception of point 5 |

So the open-source edition cannot pass EDG-19, nor the sign-in of point 2, and the commercial edition does not meet P7, which [ADR-0035](0035-judge-each-product-by-the-capability-that-it-provides.md#rules) says can never be traded away. **No edition is chosen, and nothing is built, until the maintainer settles this.** If neither is acceptable, point 5 names the fallback.

This record also does not say how the gate and the management entrance of [ADR-0032](0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md) share the path: one behind the other, or one in place of the other.

## Options considered

| Option | For | Against |
| :-- | :-- | :-- |
| **Teleport as the privilege gate** | One product for certificates, session recording, requests and approvals. Short-lived certificates, no stored secrets. Fits the Edge layer | The open-source edition lacks the sign-in and the approvals, and the commercial one needs an exception to P7. One more part that can stop administration |
| OpenBao with SSH certificates | OpenBao is already chosen for secrets, and the licence is MPL-2.0. Issues short-lived certificates | No session recording, no access requests, no approvals. The design would still miss the record |
| An SSH jump host | Simple, and the licence of the tools is free | No recording, no expiring access, no approval flow. This is the "next best" of the register |
| Keep NetBird as the whole answer | Fewest parts | The interface behind it keeps its own accounts and passwords. The stored secret stays, which is what P2 works against |
| Buy a commercial PAM | Recording and approvals, with support | Cost, and a product outside Git and policy as code. Against P7 and P8 |

## Consequences

**Easier:** Answering "what did the administrator do?" with a record instead of logs. Privileged openings that end by themselves, with a second person's approval. One place where the daily privileged path is decided, which the gates of [ADR-0037](0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md) can check.

**Harder:** One more part between the administrator and the interfaces: when it is down, administration stops, and the response is the out-of-band road. The licence exception must be written and kept true at every review of [ADR-0035](0035-judge-each-product-by-the-capability-that-it-provides.md). Teleport joins Keycloak and SPIRE as a part whose flaw would touch the privileged chain, and the shared-product limit of [ADR-0030](0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md) grows by one.

## Verification

Nothing is built yet. The gates are EDG-17 to EDG-20 in [Edge](../layers/edge.md#requirements), and the runway judges them where the privileged road is built ([EN4](../arc42/07-runway.md#en4-let-people-in-one-way)).

| Check | How |
| :-- | :-- |
| The licence exception is written | This record, accepted by the maintainer, names the edition and the terms |
| A console opens with no stored password | Search Teleport and the interfaces for stored credentials (EDG-17) |
| A session is recorded and expires | Open a session, let it end, and find the record in Telemetry (EDG-18) |
| An emergency opening needs a second person and ends | Ask one, approve it as a second person, and wait for the end (EDG-19) |
| The gate refuses without the privileged chain | Stop the privileged Keycloak: administration stops, the out-of-band road still works (EDG-20) |

## Sources

- [Gravitational: Teleport Community Edition will restrict commercial usage starting with version 16](https://goteleport.com/blog/teleport-community-license/), March 2024. The repository stays AGPL-3.0; binaries from version 16 take a commercial licence.
- [Teleport repository, README](https://github.com/gravitational/teleport): the API module is Apache-2.0, the rest AGPL-3.0, and the README answers "Is Teleport a PAM solution?" with strong authentication, session recording, policy-based access and JIT elevation.
- [Teleport feature matrix](https://goteleport.com/docs/feature-matrix/), read on 2 January 2027: which edition has single sign-on, Device Trust, access requests, dual authorisation and session recording.
- [GNU Affero General Public License, version 3](https://www.gnu.org/licenses/agpl-3.0.en.html), section 13: source must be offered to users who reach a modified version over a network.