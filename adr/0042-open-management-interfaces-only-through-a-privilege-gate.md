# 42. Open management interfaces only through a privilege gate

Date: 2027-01-02

## Status

Proposed

Takes up the capability of [ADR-0041](0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md), which the maintainer rejected because no edition of its product met both the decision and principle P7. **Warpgate has been [tried once](#what-the-trial-showed-on-2-january-2027), on throwaway machines. Nothing is built.**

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

Read on 2 January 2027, for version 0.33.0. Documentation makes a candidate and never more. What we then tried is [below](#what-the-trial-showed-on-2-january-2027).

| Requirement | Finding | What is open |
| :-- | :-- | :-- |
| Licence | Apache-2.0. Its makers sell support, and [no feature is kept for paying users](https://warpgate.null.page/for-business/) | – |
| Sign-in (point 2) | [Any OpenID Connect provider](https://warpgate.null.page/sso/) | Tried with Keycloak: question 1 |
| No stored secret (EDG-17) | [Reads secrets from OpenBao for each session, and can have it sign SSH certificates](https://warpgate.null.page/secret-backends/). In [the source](https://github.com/warp-tech/warpgate/blob/v0.33.0/warpgate-secrets-vault/src/lib.rs) they are valid for five minutes | The gate's own credential for OpenBao is stored in its database, unless it runs in Kubernetes |
| Recorded (EDG-18) | [Records sessions](https://warpgate.null.page/recordings/) to a disk or to S3 storage, and [passes its log on](https://warpgate.null.page/log-forwarding/) as JSON over a local socket | A recording reaches S3 only when the session ends. How it reaches Telemetry is not designed |
| Ends (EDG-18) | Certificates and [tickets](https://warpgate.null.page/tickets/) expire. When a ticket or a time-limited role expires, the gate [closes the sessions that rest on it](https://github.com/warp-tech/warpgate/blob/v0.33.0/warpgate-core/src/services.rs) | **There is no general longest duration.** A session on a role without an end date goes on |
| Second person (EDG-19) | [Approval of each connection](https://warpgate.null.page/approvals/) | **Whoever may edit targets can approve their own session,** and an administrator's API token passes the same check ([source](https://github.com/warp-tech/warpgate/blob/v0.33.0/warpgate-admin/src/approvals.rs)) |
| Reach from Git (point 6) | [Reads targets and access roles from Git](https://warpgate.null.page/gitops/) | Users and administrator roles are not covered |
| Listed device (point 1) | We found no check of its own, so the entrance must do it | Web sessions can pass the entrance. A native SSH client can too, inside a TLS tunnel: question 6 |

### The trial

On throwaway machines, with Keycloak and OpenBao. One "no" that cannot be solved by configuration sends us to the next candidate.

1. Does sign-in work with the privileged Keycloak only, and is a token of the everyday realm refused?
2. Does an SSH console open with a certificate from OpenBao, and does a search of the gate's database find no console secret?
3. Is a running session cut off at its set time?
4. Does a session leave a record in Telemetry, also when the gate is stopped in the middle of it?
5. Is an administrator refused who tries to approve their own session, with every role and token that we hand out?
6. Does a native SSH client get through the management entrance with a listed device, and not without one?

### What the trial showed on 2 January 2027

Tried with Warpgate 0.33.0, Keycloak 26.8.2, OpenBao 2.7.4 and Envoy 1.40.2 in throwaway containers, with invented accounts that signed in with passwords. A simple log receiver stood in for Telemetry.

**Nothing ruled Warpgate out, and it stays the first candidate.** Questions 1, 3 and 5 are answered "yes" only with the conditions below.

| | Result |
| :-: | :-- |
| 1 | **Yes, with conditions.** A login code and tokens of the everyday realm were refused. The built-in administrator could sign in with a password until password sign-in was switched off. A Warpgate ticket opened a console with no sign-in at Keycloak |
| 2 | **Yes.** SSH opened with a certificate from OpenBao, and on another console with a password from OpenBao. That password was in none of the gate's files |
| 3 | **Only if the access has an end date.** Sessions were closed two to five seconds after their ticket or role expired. A session on a role without an end date went on |
| 4 | **Yes for events.** They arrived until the moment the gate was killed, and the recording on its disk was complete up to then. Recordings are not in the stream of events, and no event said that the killed session had ended |
| 5 | **Only with separated rights.** An approver with no other right was refused, also with an API token of their own. An approver who may edit targets approved their own session. One who may create tickets opened a session in another person's name and approved it. One who may manage administrator roles gave themselves the right to edit targets. The global administrator token approved a session too |
| 6 | **Yes.** Through Envoy, web access and native SSH in a TLS tunnel worked with the certificate of a listed device. Both were refused without one, and with one from another authority |

**A sign-out at Keycloak does not end a running SSH session.** It ended the web sign-in only. SSH also went on after the account was disabled and signed out. Removing the person's role in Warpgate closed the session at once.

Seven conditions follow for Warpgate:

1. Every role that opens a console is given with an end date.
2. Password sign-in is off. The emergency account of point 2 needs a tested way in that respects this.
3. Nobody may create tickets in daily work, because a ticket goes around Keycloak.
4. Whoever approves sessions may not edit targets, create tickets or manage administrator roles.
5. The global administrator token is never switched on in operation.
6. The [encryption key](https://warpgate.null.page/encryption/) is set before the first start. Without it, the gate's own credentials for OpenBao and Keycloak were readable in its database.
7. Suspending a person also removes their roles in Warpgate, so that running sessions end ([ADR-0029](0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)).

**Not tried:** hardware keys, the enrolment of a real device, recordings in S3 or in a store that administrators cannot change, the real Telemetry layer, targets from Git, the emergency account, and any protocol other than SSH.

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

Nothing is built. Warpgate has been tried once, and three of the six answers depend on [conditions](#what-the-trial-showed-on-2-january-2027). This works when:

1. the six questions of the trial are answered "yes", with evidence and a version, and the conditions are in place;
2. EDG-17 to EDG-20 in [Edge](../layers/edge.md#requirements) pass at the gate of [EN4](../arc42/07-runway.md#en4-let-people-in-one-way);
3. a second person has read the evidence, as ADR-0035 asks.

## Sources

Read on 2 January 2027.

- Warpgate: [repository](https://github.com/warp-tech/warpgate), [single sign-on](https://warpgate.null.page/sso/), [session approvals](https://warpgate.null.page/approvals/), [secret backends](https://warpgate.null.page/secret-backends/), [recordings](https://warpgate.null.page/recordings/), [log forwarding](https://warpgate.null.page/log-forwarding/), [GitOps](https://warpgate.null.page/gitops/), [encryption](https://warpgate.null.page/encryption/), [security advisories](https://github.com/warp-tech/warpgate/security/advisories)
- [The Bastion: README](https://github.com/ovh/the-bastion) and [security advisories](https://github.com/ovh/the-bastion/security/advisories)
- [JumpServer: editions compared](https://jumpserver.com/pricing)
- [HashiCorp Boundary: repository](https://github.com/hashicorp/boundary) and [licence](https://github.com/hashicorp/boundary/blob/main/LICENSE)
