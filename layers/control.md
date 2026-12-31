---
type: note
scope: Architecture
subject: "KINETIC layer 3, Control: service authorisation"
artifact: layer
status: proposed
owner: "@atterdag"
concepts: [defence-in-depth, control]
tags: [architecture, kinetic]
sources:
  - "[Cilium 1.20.6: Mutual Authentication, deprecated](https://github.com/cilium/cilium/blob/v1.20.6/Documentation/network/servicemesh/mutual-authentication/mutual-authentication.rst)"
  - "[Cilium 1.20.6: ztunnel encryption, beta](https://github.com/cilium/cilium/blob/v1.20.6/Documentation/security/network/encryption-ztunnel.rst)"
  - "[Cilium 1.20.6: Layer 7 policies](https://github.com/cilium/cilium/blob/v1.20.6/Documentation/security/policy/layer7.rst)"
date: 2026-12-24
---

# C — Control

**Layer 3: Service authorisation.** May this service or user do this?

## Purpose

Check every request between services, so that a valid identity can do only what it should.

**New to this?** [The idea explained](../arc42/08-concepts-explained.md#authentication-and-authorisation). **In the design:** [the parts of this layer, drawn](../arc42/05-building-block-view.md#control).

## Projects

| | Project | Purpose here | Licence | Choice |
| :-: | :-- | :-- | :-- | :-- |
| <a href="https://www.envoyproxy.io/"><img src="../assets/logos/envoy.svg" alt="Envoy logo" height="32"></a> | [Envoy](https://www.envoyproxy.io/) | Mutual TLS, the service allowlist and token checks, beside a service that is called from another cluster, or that cannot check its callers by itself. Asks OPA where needed. Configured from Git | Apache-2.0 | Initial |
| <a href="https://cilium.io/"><img src="../assets/logos/cilium.svg" alt="Cilium logo" height="32"></a> | [Cilium](https://cilium.io/) | Service mesh, as the fallback: listed callers and HTTP rules for calls inside a cluster, through one Envoy on each node ([ADR-0017](../adr/0017-use-cilium-service-mesh-between-services.md)). The called service checks the proof of its caller ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)). Also in [Network](network.md) | Apache-2.0 | Added |
| <a href="https://www.openpolicyagent.org/"><img src="../assets/logos/open-policy-agent.svg" alt="Open Policy Agent (OPA) logo" height="32"></a> | [Open Policy Agent (OPA)](https://www.openpolicyagent.org/) | Decides requests that depend on users or data. Refuses suspended identities ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)) | Apache-2.0 | Initial |

The [project list](README.md) explains the columns and why some logos are missing.

## Requirements

None is implemented or tested yet.

| ID | Requirement | How to verify |
| :-- | :-- | :-- |
| CTL-01 | Every call between services carries a proof from SPIRE of who calls, also inside a cluster, and is refused without one. Exceptions are listed, with an owner and an end date ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)) | Call without a proof, with an expired one, and with one for another service. Compare the list with the calls that Hubble sees |
| CTL-02 | A service accepts only listed callers, and gives each only the functions and data that it is entitled to | Call it with a valid identity that is not listed. Then ask for data that a listed caller may not have |
| CTL-03 | User tokens are validated at each service that receives one, and must be meant for it. The caller and the user must both be allowed | Send an expired token, and one for another service. Reach for more through a service with many rights, as a person with few |
| CTL-04 | If OPA does not answer, the request is refused | Stop OPA in a test environment |
| CTL-05 | Policies have automated tests | The pipeline fails on a broken policy |
| CTL-06 | A suspended identity is refused at its next request, while its token or certificate is still valid. This holds for people, services, AI agents and KINETIC's own parts ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md), [ADR-0038](../adr/0038-trust-nothing-by-itself-and-act-when-anything-leaves-its-declared-role.md)) | Suspend one of each kind, and measure the time until the refusal |
| CTL-07 | A suspended identity gets trust back only in the way that its level demands, and then has exactly the access that it had before ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)) | At each level, try the way back of a lower one. Run midPoint in between, and confirm that it lifts nothing |
| CTL-08 | Access needs both an entitlement and a proof ([ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)) | Try a role without a proof, and a proof without a role |

## When it fails

| Failure | Effect and response |
| :-- | :-- |
| OPA is down | With `failure_mode_allow: false`, requests are refused. Run OPA locally and monitor it |
| The list of suspended identities cannot be fetched | OPA keeps the last one. A new copy that never had a list refuses |
| A caller has no proof | Refused. The service does not go back to Cilium alone |
| Envoy is down | The service is unreachable. It must not be reachable around the proxy |
| Cilium's Envoy on a node is down | Calls to ports with HTTP rules should be refused. Not tested: check it before relying on it |

## Limits

- A plain service allowlist does not need OPA. The rules of Envoy or Cilium are enough.
- **Calls inside a cluster carry no proof until ADR-0039 is built.** Cilium's older mutual authentication is deprecated, and its successor is beta. The design no longer waits for it.
- A token works for whoever holds it, for up to three hours. It opens one service only.
- With mutual TLS between two services, Cilium cannot read HTTP, so the service alone decides about paths.
- Cilium's HTTP rules match path, method, host and headers. They do not validate a user's token.
- Cilium now serves this layer and Network, so the two are less independent inside a cluster (R17 in [section 11](../arc42/11-risks-and-technical-debt.md)).
- The HTTP rules of a port are in Cilium or in Envoy, never in both.

## Open questions

- How does OPA learn which devices Nautobot lists?
- Which services need decisions about users or data?
