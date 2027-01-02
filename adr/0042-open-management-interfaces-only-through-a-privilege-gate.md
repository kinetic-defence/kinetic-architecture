# 42. Open management interfaces only through a privilege gate

Date: 2027-01-02

## Status

Proposed

Takes up the capability of [ADR-0041](0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md), which the maintainer rejected because no edition of its product met both the decision and principle P7. **No product named here has been tested.**

## Context

NetBird carries an administrator to the management entrance, and the entrance asks for a person and a listed device ([ADR-0030](0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md), [ADR-0032](0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)). Three things are still missing behind it:

- **No stored secrets for consoles.** The interface behind the entrance can still rely on accounts and passwords of its own.
- **Access that ends.** An emergency opening should be asked for, approved by a second person, and end by itself.
- **A record of what was done.** The hardware key and the listed device make a stolen session harder to get. They do not show what was done in it ([section 8](../arc42/08-threat-model.md)).

ADR-0041 named a product first, and the product then failed the requirements. [ADR-0035](0035-judge-each-product-by-the-capability-that-it-provides.md#rules) asks for the opposite order, so this record decides the capability and names candidates only.

## Decision

**Every daily session to a management interface goes through a *privilege gate* in the Edge layer, which stores no console password, records the session, ends it, and can ask a second person first. Warpgate is the first candidate. It is chosen only if it passes the trial below.**

1. **The gate stands behind the management entrance.** NetBird carries the path, the entrance checks person and device, and only the gate reaches the interfaces. It opens no path from the internet (EDG-01 still holds).
2. **Sign-in stays with the privileged Keycloak,** over OpenID Connect with hardware keys. The gate has no other way to sign in, except a tested emergency account whose use raises an alert.
3. **The gate keeps no console secret.** Where the interface can take a certificate, OpenBao signs one for each connection. Where it needs a password, the gate reads it from OpenBao when the session opens, and does not save it.
4. **Sessions are recorded and end.** Events go to Telemetry as they happen, and recordings go to a store that administrators cannot change. Each session has a longest duration.
5. **An emergency opening needs a second person.** Nobody can approve their own. The rights to approve and to change what the gate reaches are never held by the same person.
6. **What the gate reaches comes from Git,** through the same gates as every other change ([ADR-0037](0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)).
7. **The out-of-band road is untouched** ([ADR-0034](0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)). When the gate, Keycloak or OpenBao is down, daily administration stops and the repair road still works.
8. **An edition counts as it is.** A candidate must meet all of this in an edition with an OSI-approved licence. A feature that exists only in a paid edition does not count.

```mermaid
flowchart LR
    W["Administrator<br/>workstation"] -- "WireGuard" --> NB["Private access<br/>NetBird"]
    NB --> ME["Management<br/>entrance<br/>Envoy"]
    ME -- "Person and<br/>listed device" --> PG["Privilege gate<br/>Warpgate,<br/>candidate"]
    PG -- "Signs in with" --> KC["Privileged<br/>Keycloak"]
    PG -- "Gets a certificate<br/>or password from" --> OB["OpenBao"]
    PG -- "Sends events and<br/>recordings to" --> TL["Telemetry"]
    PG -- "Opens a recorded<br/>session that ends" --> MI["Management<br/>interfaces"]
    W -. "Only when this<br/>road is down" .-> OOB["Out-of-band road<br/>Guacamole"]
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    class PG k
    class W,NB,ME,KC,OB,TL,MI,OOB n
```

### What the documentation of Warpgate says

Read on 2 January 2027, for version 0.33.0. Documentation makes a candidate and never more.

| Requirement | Finding | What is open |
| :-- | :-- | :-- |
| Licence | Apache-2.0. Its makers sell support, and [no feature is kept for paying users](https://warpgate.null.page/for-business/) | – |
| Sign-in (point 2) | [Any OpenID Connect provider](https://warpgate.null.page/sso/) | Not tried with Keycloak |
| No stored secret (EDG-17) | [Reads secrets from OpenBao for each session, and can have it sign SSH certificates](https://warpgate.null.page/secret-backends/). In [the source](https://github.com/warp-tech/warpgate/blob/v0.33.0/warpgate-secrets-vault/src/lib.rs) they are valid for five minutes | The gate's own credential for OpenBao is stored in its database, unless it runs in Kubernetes |
| Recorded (EDG-18) | [Records sessions](https://warpgate.null.page/recordings/) to a disk or to S3 storage, and [passes its log on](https://warpgate.null.page/log-forwarding/) as JSON over a local socket | A recording reaches S3 only when the session ends. How it reaches Telemetry is not designed |
| Ends (EDG-18) | Certificates and [tickets](https://warpgate.null.page/tickets/) expire | **We found no longest duration for a running session** |
| Second person (EDG-19) | [Approval of each connection](https://warpgate.null.page/approvals/) | **Whoever may edit targets can approve their own session,** and an administrator's API token passes the same check ([source](https://github.com/warp-tech/warpgate/blob/v0.33.0/warpgate-admin/src/approvals.rs)) |
| Reach from Git (point 6) | [Reads targets and access roles from Git](https://warpgate.null.page/gitops/) | Users and administrator roles are not covered |
| Listed device (point 1) | We found no check of its own, so the entrance must do it | Web sessions can pass the entrance. Whether a native SSH client can is not known. Until it is, SSH is used in the browser |

### The trial

On throwaway machines, with Keycloak and OpenBao. One "no" that cannot be solved by configuration sends us to the next candidate.

1. Does sign-in work with the privileged Keycloak only, and is a token of the everyday realm refused?
2. Does an SSH console open with a certificate from OpenBao, and does a search of the gate's database find no console secret?
3. Is a running session cut off at its set time?
4. Does a session leave a record in Telemetry, also when the gate is stopped in the middle of it?
5. Is an administrator refused who tries to approve their own session, with every role and token that we hand out?
6. Does a native SSH client get through the management entrance with a listed device, and not without one?

## Options considered

| Option | For | Against |
| :-- | :-- | :-- |
| **Warpgate** (Apache-2.0) | The only one we found with sign-in, recording and approval in an open-source edition. Works with OpenBao. Written in Rust, as our own code is | Young: [55 security advisories](https://github.com/warp-tech/warpgate/security/advisories) since July 2023, one critical, and 43 of them since 15 September 2026. One person wrote most of it. Open points above |
| The Bastion, by OVHcloud (Apache-2.0). **Next best** | [Records sessions, sends its log to syslog](https://github.com/ovh/the-bastion), and needs no other service. Two advisories | Mainly for SSH. Its README names no OpenID Connect and no approval of a session. Not looked at closely |
| JumpServer (GPL-3.0) | Widely used, records sessions | OpenID Connect and approvals are [only in the paid edition](https://jumpserver.com/pricing) |
| Teleport | Meets the capability in its Enterprise edition | Rejected in [ADR-0041](0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md) |
| HashiCorp Boundary | – | [Archived](https://github.com/hashicorp/boundary), and under the Business Source License |
| Guacamole for daily work too | Already chosen for the out-of-band road | One flaw or outage would then close the daily road and the repair road together, against [ADR-0034](0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md) |
| OpenBao with SSH certificates only | Already chosen, no new part | No recording and no approval |
| Keep the management entrance as the whole answer | Fewest parts | The console password, the missing record and the missing second person stay |

## Consequences

**Easier:** Answering "what did the administrator do?" with a record. Privileged openings that end, with a second person's approval. Exchanging the product, because the requirements do not name it.

**Harder:** One more part in the daily road, which depends on Keycloak and OpenBao. It sits between every administrator and every interface, so a flaw in it touches them all. With Warpgate, security updates must be installed within days, and protocols that nobody uses must stay switched off.

**If this is accepted:** EDG-17 to EDG-20 start to count, the gate of EN4 asks for them, and the C4 model, joints, threats and risks show the privilege gate.

## Verification

Nothing is built or tested. This works when:

1. the six questions of the trial are answered "yes", with evidence and a version;
2. EDG-17 to EDG-20 in [Edge](../layers/edge.md#requirements) pass at the gate of [EN4](../arc42/07-runway.md#en4-let-people-in-one-way);
3. a second person has read the evidence, as ADR-0035 asks.

## Sources

Read on 2 January 2027.

- Warpgate: [repository](https://github.com/warp-tech/warpgate), [single sign-on](https://warpgate.null.page/sso/), [session approvals](https://warpgate.null.page/approvals/), [secret backends](https://warpgate.null.page/secret-backends/), [recordings](https://warpgate.null.page/recordings/), [log forwarding](https://warpgate.null.page/log-forwarding/), [GitOps](https://warpgate.null.page/gitops/), [security advisories](https://github.com/warp-tech/warpgate/security/advisories)
- [The Bastion: README](https://github.com/ovh/the-bastion) and [security advisories](https://github.com/ovh/the-bastion/security/advisories)
- [JumpServer: editions compared](https://jumpserver.com/pricing)
- [HashiCorp Boundary: repository](https://github.com/hashicorp/boundary) and [licence](https://github.com/hashicorp/boundary/blob/main/LICENSE)
