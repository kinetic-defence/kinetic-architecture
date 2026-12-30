# 30. Separate everyday, privileged and root access into three trust chains

Date: 2026-12-30

## Status

Proposed

## Context

[ADR-0014](0014-one-spiffe-trust-domain-per-environment.md) says how a *program* proves who it is. For *people*, KINETIC says only that Keycloak signs them in with a method that cannot be phished. It does not say where the accounts come from, or whether an administrator uses the same account for daily work and for changing the platform.

A **trust chain** is the row of things that must all be right before access is given: the source of the account, the proof that the person gives, the system that issues the token, and the service that accepts it. If everybody shares one chain, one stolen daily account or one broken sign-in service opens the management systems too. That is against principle P4.

A **realm** in Keycloak is a closed set of users, credentials, roles and clients. Keycloak describes realms as isolated from one another.

This record is about *access* management. Who exists and what they are entitled to is decided elsewhere ([ADR-0033](0033-separate-identity-management-from-access-management.md)).

## Decision

**Access of people is split into three realms. Each has its own source of accounts, its own proof and its own list of services. No service accepts tokens of two realms.**

```mermaid
flowchart LR
    subgraph C1["Everyday chain"]
        A1["Sign-in service of<br/>the organisation"] --> A2["Everyday<br/>realm"] --> A3["Applications,<br/>joining the<br/>private network"]
    end
    subgraph C2["Privileged chain"]
        B1["Internal directory,<br/>separate accounts"] --> B2["Privileged<br/>realm"] --> B3["Management<br/>interfaces"]
    end
    subgraph C3["Root chain"]
        D1["Emergency account,<br/>kept offline"] --> D2["Master<br/>realm"] --> D3["Keycloak<br/>itself"]
    end
    B2 -. "named administrators,<br/>limited roles" .-> D2
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    class A1,A2,A3 n
    class B1,B2,B3 k
    class D1,D2,D3 d
```

| | Everyday realm | Privileged realm | Master realm |
| :-- | :-- | :-- | :-- |
| **For** | Daily work | Changing or watching the platform | Changing Keycloak itself |
| **Accounts come from** | The sign-in service that the organisation already has, over OpenID Connect | An internal directory (LDAP), with separate accounts under other names | One local emergency account, and named administrators from the privileged realm |
| **Proof** | A passkey at that service. Keycloak checks that the token says so | A hardware security key, registered in this realm, and only from listed networks | A hardware security key. The emergency account has its own, kept offline |
| **Opens** | Applications, and joining the private network | Forgejo, Nautobot, clusters, OpenBao, Perses, and the administration of NetBird | Realms and sign-in sources |
| **If its source fails** | Nobody new signs in to applications. Administration continues | Administration stops. Applications continue | The emergency account still works |

1. **Nothing passes from the everyday chain to the others.** The privileged realm does not know the everyday sign-in service, not even as an option on its page.
2. **An administrator needs two chains.** The everyday chain lets a device join the private network. That opens no management interface: each one asks for the privileged chain.
3. **A service names one issuer.** Envoy checks the issuer and the audience of each token, and refuses a valid token from another realm.
4. **Whatever can change policy is privileged.** Forgejo and Nautobot are, because what is approved there reaches every layer. The maintainer decided on 2026-12-30 that this includes engineers who only propose: a second way in for proposals would make these services accept two realms.
5. **Programs stay outside.** Their chain is SPIRE, as in ADR-0014. No realm issues an identity to a workload.
6. **Realms, their services and their rules are in Git.** Accounts are not.

## Where the chains still touch

Separate realms are not separate systems. This is what they share:

| Shared | What could fail together | What limits it |
| :-- | :-- | :-- |
| One Keycloak, with one database | A flaw or an outage hits all three. Running sessions and the emergency account do not help if the program is down | Fast updates, two copies, and the [local way in](../arc42/07-runway.md#en4-let-people-in-one-way), which must not need Keycloak ([ADR-0034](0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md), proposed) |
| The master realm | Whoever controls it controls the other two | Few named administrators, limited roles, and an alert on each use |
| The privileged realm feeds the master realm | A stolen privileged account may become root | Only listed accounts are passed on, and they cannot manage sign-in sources or users of the master realm |
| A system that creates accounts in both sources | A stolen one opens both chains | Separate credentials for each source, and a second person to open privileged accounts ([ADR-0031](0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md), proposed) |
| The person's own computer | Both sign-ins happen on the same machine | A hardware key asks for a touch each time. [ADR-0032](0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md) proposes that the machine proves itself too |

## Options considered

| Option | For | Against |
| :-- | :-- | :-- |
| **Three realms in one Keycloak** | Separate sources, proofs and tokens, with one product to run | They share a program, a database and a root |
| One realm, with roles | Simplest. One account for each person | One stolen account or source opens everything. Against P4 |
| A second Keycloak for privileged access | Also separates the program and the root. The strongest of these | Two installations to run and update. Adds to risk R1 |
| Everyday accounts, with a stronger proof for management | No second account | The *source* is still shared: whoever controls the everyday sign-in service controls administrators |

A second Keycloak is the next step if the first row of the table above is not acceptable. The realms can move there one at a time, because no service depends on two.

## Consequences

**Easier:** Saying what a stolen account can reach. Closing one chain without the others. Changing the everyday sign-in service without touching administration.

**Harder:**

- Engineers and administrators have two accounts and at least one hardware key each.
- An account must be closed in each chain when a person leaves. Nothing in KINETIC does this yet; ADR-0031 proposes it.
- An internal directory is one more system to run and back up. Its product is not chosen.

**Not solved:**

- **Who creates and removes accounts, and who reviews them,** also for AI agents. ADR-0031 proposes an answer.
- **NetBird's own password sign-in.** Its documentation says that signing in with an e-mail address and password is always offered beside other services. It must be shown that this can be closed, or EDG-02 fails.

**Used by [ADR-0029](0029-suspend-a-suspect-identity-until-it-is-reauthorised.md):** a suspect identity is suspended in one chain or in all of them, depending on the violation.

**Would change if accepted:** the Edge layer, sections 3 and 5 to 8, joints J19, J22 and J43 to J45, a new risk for the shared Keycloak, EN4 of the runway, and the C4 model. None of these has been changed yet.

## Verification

Nothing has been built or tested. Before this counts as working, show that:

1. a valid token of the everyday realm is refused by every management interface, and one of the privileged realm by an application;
2. a device that has joined the private network with an everyday account opens no management interface;
3. with the everyday sign-in service switched off, an administrator who is already on the private network can still sign in to Forgejo;
4. an everyday sign-in without a passkey is refused by Keycloak, not only by the service before it;
5. a privileged account that is not listed cannot reach the master realm, and a listed one cannot add a sign-in source there;
6. the emergency account works while both sources are switched off, and its use raises an alert;
7. NetBird accepts no password.

Checks 1 to 3 and 6 become numbered requirements if this record is accepted.

## Sources

Read on 2026-12-30.

- [Keycloak: realms, the master realm, sign-in through another service, and LDAP](https://www.keycloak.org/docs/latest/server_admin/index.html)
- [NetBird: sign-in services, several at once, and its own accounts](https://docs.netbird.io/selfhosted/identity-providers)
- [Envoy: checking issuer and audience of a token](https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_filters/jwt_authn_filter)
- The three chains, what they share, and the comparison of the options are our own assessment.
