---
type: note
scope: Architecture
subject: "KINETIC layer 1, Edge: edge and access"
artifact: layer
status: proposed
owner: "@atterdag"
concepts: [defence-in-depth, edge]
tags: [architecture, kinetic]
sources: []
date: 2026-12-24
---

# E — Edge

**Layer 1: Edge and access.** Should this user or request get in?

## Purpose

Expose as little as possible, and verify every user and request that enters.

**New to this?** [The idea explained](../arc42/08-concepts-explained.md#layers-3-4-and-7-of-the-network). **In the design:** [the parts of this layer, drawn](../arc42/05-building-block-view.md#edge).

## Projects

| | Project | Purpose here | Licence | Choice |
| :-: | :-- | :-- | :-- | :-- |
| <a href="https://www.envoyproxy.io/"><img src="../assets/logos/envoy.svg" alt="Envoy logo" height="32"></a> | [Envoy](https://www.envoyproxy.io/) | **Edge gateway:** terminates TLS and limits request rates. **Outbound proxy:** a separate deployment that lets each workload reach only its named destinations ([ADR-0010](../adr/0010-send-outbound-traffic-through-envoy.md)) | Apache-2.0 | Initial |
|  | [Coraza](https://coraza.io/) | Web application firewall inside Envoy, with the OWASP Core Rule Set | Apache-2.0 | Initial |
| <a href="https://www.keycloak.org/"><img src="../assets/logos/keycloak.svg" alt="Keycloak logo" height="32"></a> | [Keycloak](https://www.keycloak.org/) | Signs people in, as two separate installations: one for everyday work, and one for administration with hardware keys ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) | Apache-2.0 | Initial |
|  | [NetBird](https://netbird.io/) | The only daily path towards management interfaces, over WireGuard. It opens none by itself | BSD-3-Clause; AGPL-3.0 for the management, signal and relay services | Added |
|  | [FreeRADIUS](https://www.freeradius.org/) | Admits wired and wireless clients to the network | GPL-2.0 | Initial |
|  | [Apache Guacamole](https://guacamole.apache.org/) | **Out-of-band road:** opens consoles when the identity services are down. Stands on an island of its own, behind its own WireGuard tunnel. Not for daily administration ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)) | Apache-2.0 | Added |
|  | [Teleport](https://goteleport.com/) | **Privilege gate:** the only daily path from the private network to a management interface. Records sessions, ends access by itself, and stores no console password. A candidate under [ADR-0035](../adr/0035-judge-each-product-by-the-capability-that-it-provides.md); its edition is open ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md#still-open-no-edition-meets-both-this-decision-and-p7)) | **AGPL-3.0 for the source. The Community binaries from version 16 are commercial and restricted, and the Enterprise edition is commercial. See ADR-0041** | Added |

Envoy also stands at the **management entrance**. It lets a person through only together with a listed device ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)).

The privileged Keycloak reads its accounts from an **internal directory**. Its product is not chosen. OpenLDAP is the first candidate, and [passed a first test under four rules](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md#what-the-test-showed-on-30-december-2026).

The [project list](README.md) explains the columns and why some logos are missing.

## Requirements

None is implemented yet. EDG-03 was [tried on throwaway machines](../arc42/08-integration.md#what-the-first-test-showed).

| ID | Requirement | How to verify |
| :-- | :-- | :-- |
| EDG-01 | No management interface is reachable from the internet | Scan the public addresses from outside |
| EDG-02 | Every administrator signs in with a phishing-resistant method | Try to sign in with a password only |
| EDG-03 | The WAF blocks, not only logs | Send a harmless test request that matches a rule |
| EDG-04 | Sign-in and costly endpoints have rate limits | Exceed the limit with a test client |
| EDG-05 | Outbound traffic goes only to named destinations | Request a destination that is not listed |
| EDG-06 | A service accepts tokens of one realm only ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) | Offer an everyday token to every management interface, and a privileged one to an application. Then try a management interface from a device that joined with an everyday account |
| EDG-07 | Each of the two Keycloaks works while the other, and the sources of its accounts, are switched off ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) | Stop one side at a time, and sign in on the other |
| EDG-08 | A full administrator of the everyday Keycloak gets no access through the privileged one ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) | Try it with that account |
| EDG-09 | The emergency account of each Keycloak works without any source of accounts, and its use raises an alert ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) | Switch the sources off, and sign in with it |
| EDG-10 | The privileged realm accepts only listed models of hardware keys ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)) | Try to register a virtual security key |
| EDG-11 | An account that is made directly in Keycloak opens nothing, and raises an alert ([ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)) | Make one, and sign in with it |
| EDG-12 | A named person reaches a console from outside while every identity service, Nautobot and Telemetry are switched off ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)) | Switch them off, and do it |
| EDG-13 | The out-of-band road cannot be seen from the internet, and refuses anybody who lacks one of the three proofs ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)) | Scan from outside. Then leave out the key, the password and the code, one at a time |
| EDG-14 | The out-of-band island holds no password of a console, reaches only listed consoles and the receivers of its events, and cannot be reached from any zone ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)) | Search its database and settings, and try connections in both directions |
| EDG-15 | Each connection, sign-in attempt and silence of the island reaches a phone within a minute, over two separate roads, and is repeated until a person confirms ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)) | Cause each of them, also with Telemetry switched off and with a silence set in Alertmanager |
| EDG-16 | A management interface accepts a person only together with a listed device that belongs to them ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)) | Use a valid session from an unlisted device, from somebody else's, and from a suspended one |
| EDG-17 | A management interface opens through the privilege gate with no stored password of the console ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md)) | Search the gate and the interfaces for stored credentials |
| EDG-18 | Every session through the privilege gate is recorded, reaches Telemetry, and ends within its set time ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md)) | Open a session, let it end, and find the record |
| EDG-19 | An emergency opening of a privileged account needs a second person's approval, and ends on its own ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md)) | Ask one, approve it as a second person, and wait for the end |
| EDG-20 | When the privilege gate is down, administration stops but the out-of-band road still works ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md)) | Stop the gate, and use the island |

## When it fails

| Failure | Effect and response |
| :-- | :-- |
| Edge gateway is down | Nothing gets in. Run at least two |
| Everyday Keycloak is down | New sign-ins to applications stop, and no new device joins the private network |
| Privileged Keycloak or its directory is down | Administration stops, and applications continue. The emergency account repairs a Keycloak that runs. The out-of-band road repairs one that does not |
| Management entrance is down | Administration stops. Run at least two |
| Outbound proxy is down | Nothing gets out. Run at least two |
| NetBird is down | Remote administration stops. Named people use the out-of-band road |
| The out-of-band road is down | Nobody notices in daily work, so its silence raises an alert |
| The privilege gate is down | Administration stops. Named people use the out-of-band road ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md)) |

## Limits

- Both sign-in chains use the same product, so a flaw in Keycloak is in both.
- The one-time code of the out-of-band road can be phished. The key of its tunnel makes up for it.
- Coraza's plug-in for Envoy has had no release that we found since July 2025, and its notes advise extensive testing. Our own light test passed ([finding 7](../arc42/08-integration.md#7-the-web-firewall-needs-a-trial)).
- A WAF reduces known attack patterns. It does not fix a vulnerable application.
- The outbound proxy knows names, not intentions. Data can still leave through a destination that is allowed.
- A proxy that resolves names must refuse private and metadata addresses after resolving. This is configuration that we must test.
- The privilege gate joins the parts whose flaw would touch the privileged chain: it sits between every administrator and every management interface ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md)).

## Open questions

- Which edition of Teleport, if any? The open-source one cannot sign in through Keycloak or ask for a second person, and the commercial one does not meet P7 ([ADR-0041](../adr/0041-let-teleport-carry-the-daily-privileged-access-under-the-privilege-gate.md#still-open-no-edition-meets-both-this-decision-and-p7)).
- Does the privilege gate stand behind the management entrance, or take its place?
- Is network access control needed in the first version?
