---
type: architecture
scope: Architecture
subject: "How the parts of KINETIC connect, which connections are proven, and what must be started first"
artifact: arc42-08-integration
status: draft
owner: "@atterdag"
concepts: [arc42, integration, bootstrap]
tags: [architecture, kinetic, arc42]
sources:
  - "[OpenBao: seal and automatic unsealing](https://openbao.org/docs/configuration/seal/)"
  - "[OpenBao: Kubernetes sign-in](https://openbao.org/docs/auth/kubernetes/)"
  - "[Kyverno 1.20: release announcement](https://kyverno.io/blog/2026/11/12/announcing-kyverno-release-1.20/)"
  - "[Sigstore: cosign 3](https://blog.sigstore.dev/cosign-3-0-available/)"
  - "[SPIRE: k8s_psat node attestation](https://github.com/spiffe/spire/blob/main/doc/plugin_server_nodeattestor_k8s_psat.md)"
  - "[Coraza for Envoy: releases](https://github.com/corazawaf/coraza-proxy-wasm/releases)"
date: 2026-12-24
---

# 8. How the parts connect

Part of the [arc42 documentation](README.md).

**You learn here:** how the chosen products are joined, which joints are proven, and why some parts cannot be started in the obvious order. The [architectural runway](07-runway.md) turns this into an order of work.

A **joint** is a place where one product must understand another. Most products work well alone. Projects like this one fail at the joints.

## The short answer

**The chosen products fit together, and no accepted decision has to be reversed.** Six need an addition. We looked at 86 joints in documentation, and tried ten of them on throwaway machines, two only in part. Thirty joints came with ADRs 0029 to 0039, four with ADR-0040, and most of the doubt is there.

1. **One joint fails.** Kairos' own check does not accept our signatures, so Kyverno must check host images ([finding 1](#1-one-signature-has-four-readers)). **Test eighteen more joints before building on them.** [When to test them](#when-to-test-the-doubtful-joints) gives the order.
2. **Eight parts wait for each other.** None of them can be the first to start. A temporary *seed* solves it ([ADR-0023](../adr/0023-start-from-a-temporary-seed-and-rebuild-from-it.md)).
3. **The Telemetry zone cannot fetch a certificate** under its own rules, so it gets one when its machines are created ([ADR-0024](../adr/0024-put-envoy-on-the-telemetry-road.md)).
4. **Little code of our own is needed:** the intent exporter, a client for Batfish, the suspension controller, and the gap console. Two more are possible: one to judge test results, and one between midPoint and Keycloak.
5. **Three roads of the new parts are still open** ([finding 9](#9-the-new-parts-leave-three-roads-open)).

## How to read a joint

Four questions decide whether two parts really work together:

```mermaid
flowchart LR
    A["Part A"] -- "1. What is carried?<br/>2. Who opens the connection?" --> B["Part B"]
    A -. "3. How does A prove who it is?" .-> B
    B -. "4. What happens when<br/>B does not answer?" .-> A
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    class A,B k
```

In the tables, "A → B" means that A opens the connection. "Proof" answers question 3. Question 4 is answered once for all, in [section 6.9](06-runtime-view.md#69-when-a-part-stops).

| State | Joints | Meaning | What to do |
| :-- | :-- | :-- | :-- |
| Built in | 10 | The products are made to work together, and document it | Switch it on |
| Configure | 48 | Documented, with settings or a condition that we must get right | Configure, then check with a requirement |
| **Test first** | 18 | Not documented for this pair, or the documentation gives reason for doubt | Try it before anything is built on it |
| **Own code** | 9 | No product does it in a way that our rules allow | Write a small Rust program |
| **Fails** | 1 | Tried, and it does not work as designed | Use the answer that is named |

J53 to J82 are numbered in the order of the tables, and are not later or less important. J83 to J86 came last.

The states are our own assessment, from documentation read from 24 to 30 December 2026. **Tested** in a table means tried on throwaway machines: from 24 to 26 December ([what the first test showed](#what-the-first-test-showed)), and the directory on 30 December ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md#what-the-test-showed-on-30-december-2026)).

![Where the layers touch, and how sure we are](../assets/diagrams/integration-heatmap.svg)

The layer on the left opens the connection to the layer at the top. Two lines are full. The *row* of **Intent** reaches every layer, because it brings the rules. The *column* of **Telemetry** is reached by every layer, because each reports to it. Both need **Identity** to know who is calling. So the runway builds these three first. The *column* of **Edge** is the fullest after Telemetry: all signing in of people happens there.

## The joints, road by road

### Delivery: from an approved change to a running system

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J01 | Forgejo → Runners | Jobs | Runner token | The runner asks for work | Built in |
| J02 | Release runner, deploy runner → OpenBao | A credential for one job | Signed token from Forgejo | OpenBao checks the token with Forgejo's public keys. Both sides document it, and [one published example](https://eyenx.ch/2026/08/26/forgejo-actions-jwt-id-tokens-for-openbao/) joins them. **Tested.** Bind the role to repository, branch, event *and* workflow file. See finding 2. A deploy runner gets a credential for one target only ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)) | Configure |
| J03 | cosign → OpenBao | A signature | The same job token | [cosign names OpenBao](https://docs.sigstore.dev/cosign/key_management/overview/) as a place for its key. **Tested** | Configure |
| J04 | Release runner → Forgejo registry | Images, bundles, signatures | Job token | **Tested.** Both forms of signature are stored. See [finding 1](#1-one-signature-has-four-readers) | Configure |
| J53 | Release runner → Forgejo registry | Record of origin, list of contents | Job token | [cosign can sign such records](https://docs.sigstore.dev/cosign/verifying/attestation/). Not tried with a key in OpenBao, nor stored in Forgejo ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)) | **Test first** |
| J54 | Deploy runner → Forgejo registry | Approved versions | Signature, public key | cosign checks before anything runs | Configure |
| J05 | Flux → Forgejo registry | Policy bundles | Signature, public key | [cosign 3 needs Flux 2.8 or later](https://fluxcd.io/blog/2026/02/flux-v2.8.0/). Finding 1. **Tested** with Flux 2.10.2 | Configure |
| J06 | Kyverno → Forgejo registry | Signatures of images | Signature, public key | Only with the policy type `ImageValidatingPolicy`. Finding 1. **Tested** with version 1.20.0 | Configure |
| J55 | Kyverno → Forgejo registry | Records of origin | Signature, public key | [Documented by Kyverno](https://kyverno.io/docs/policy-types/cluster-policy/verify-images/sigstore/) for its older policy type. We need the newer one (finding 1). KRN-02 rests on this | **Test first** |
| J07 | Kairos → Forgejo registry | Host images | Signature, public key | [Checks images from a registry only](https://kairos.io/docs/reference/image-sources/). **Tested:** refuses our signed images too. Use J12 with Kyverno | **Fails** |
| J08 | Flux → Kyverno, Tetragon | Policy | Service account in the cluster | Kubernetes objects | Built in |
| J09 | Flux → Cilium | Network policy | Service account in the cluster | Kubernetes objects | Built in |
| J10 | Flux → SPIRE cluster server | Workload registrations | Service account in the cluster | SPIRE Controller Manager, which calls itself pre-production | Configure |
| J11 | Flux → Envoy, OPA | Routes, lists, rules | Service account in the cluster | As files. [Envoy reads changed files by itself](https://www.envoyproxy.io/docs/envoy/latest/api-v3/config/core/v3/config_source.proto) | Configure |
| J12 | Flux → Kairos nodes | The next host image | Service account in the cluster | [Kairos operator](https://kairos.io/docs/upgrade/kubernetes/). **Tested:** it checks no signature, so Kyverno must ([ADR-0025](../adr/0025-let-kyverno-check-every-image-that-upgrades-a-cluster-node.md)) | Configure |
| J13 | OpenTofu → Virtual machines | Host image, first settings | Credential for one job | API of the cloud or hypervisor. The platform is not chosen | Configure |

### Identity: who is who

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J14 | SPIRE cluster server → SPIRE root server | Signing certificate | TPM, or a certificate placed at creation | See [finding 6](#6-a-cluster-cannot-prove-itself-with-kubernetes) | Configure |
| J15 | SPIRE agent → SPIRE cluster server | Workload identities | Kubernetes token of the node | Node attestation `k8s_psat`, inside one cluster | Built in |
| J16 | Envoy → SPIRE agent | Certificate and key | Observed by the agent | [Documented by SPIFFE](https://spiffe.io/docs/latest/microservices/envoy/). The key never reaches a disk | Built in |
| J17 | Workload → OpenBao | Its own secrets | Signed token from SPIRE | [Documented for Vault](https://spiffe.io/docs/latest/keyless/vault/readme/), which OpenBao comes from. The SPIRE *certificate* does not work here: it has [no common name](https://github.com/openbao/openbao/issues/1687) | Configure |
| J18 | Nautobot → OpenBao | Device credentials | Kubernetes token | [Its app names Vault](https://docs.nautobot.com/projects/secrets-providers/en/latest/admin/providers/hashicorp_setup/), not OpenBao | **Test first** |
| J56 | Service → SPIRE agent | A token for one call, and the keys that check one | Observed by the agent | The Workload API, with a library in each language. [There is one for Rust](https://github.com/maxlambrecht/rust-spiffe) ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)) | Configure |
| J57 | Administrator's computer → SPIRE device server | Identity of the device | TPM | [Documented by SPIRE](https://github.com/spiffe/spire/blob/main/doc/plugin_server_nodeattestor_tpm_devid.md). Not every TPM works ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)) | Configure |

### Requests: from a user to an application, and out again

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J19 | Edge gateway → Everyday Keycloak | Sign-ins of users | Client registration | OpenID Connect | Configure |
| J20 | Coraza → Edge gateway | A verdict on each request | Same process | **Tested** with a light load. Limit its log. See [finding 7](#7-the-web-firewall-needs-a-trial) | Configure |
| J21 | Edge gateway → Envoy beside a service | User requests | SPIRE certificates, both ways | Mutual TLS in Envoy | Built in |
| J22 | Envoy beside a service → Everyday Keycloak | Public keys that check user tokens | Server certificate | [Envoy fetches and keeps them](https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_filters/jwt_authn_filter) | Configure |
| J23 | Envoy beside a service → OPA | A question, a decision | Same machine | [OPA's Envoy plug-in](https://www.openpolicyagent.org/docs/envoy) | Built in |
| J24 | Cilium → Its Envoy on the node | Calls with HTTP rules | Labels of the pod | One product. The fallback, because the called service now checks its caller (J58). Test what happens when this Envoy stops ([ADR-0017](../adr/0017-use-cilium-service-mesh-between-services.md)) | Built in |
| J58 | Service → Service | A call | Token from SPIRE for this one service, or a certificate from SPIRE | The called service checks it with a library. For bought software an Envoy does ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)) | Configure |
| J59 | Service → OPA | A question about users, data and suspensions | Same machine | OPA answers over HTTP | Configure |
| J60 | Edge gateway, management entrance, outbound proxy → OPA | Is this identity suspended? | Same machine | [OPA's Envoy plug-in](https://www.openpolicyagent.org/docs/envoy), as in J23 ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)) | Configure |
| J61 | Service → Everyday Keycloak | A token for the next service, for the same person | Its own identity | [Token exchange](https://www.keycloak.org/securing-apps/token-exchange). Part of it is only a preview. If it fails, rule 3 of ADR-0039 must change | **Test first** |
| J25 | Envoy beside a service → Outbound proxy | Calls to the outside | SPIRE certificates, both ways | Mutual TLS, and names from Git | Configure |

### Observation: from an event to a person

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J26 | Tetragon → Collector | Events | Same machine | [JSON file](https://tetragon.io/docs/concepts/events/) | Configure |
| J27 | Hubble → Collector | Flows | Same machine | [JSON file](https://docs.cilium.io/en/stable/observability/hubble/configuration/export/) | Configure |
| J48 | Host (SELinux or AppArmor) → Collector | Refusals | Same machine | The [file receiver](https://github.com/open-telemetry/opentelemetry-collector-contrib/tree/main/receiver/filelogreceiver) reads the audit log ([ADR-0026](../adr/0026-confine-programs-with-selinux-or-apparmor.md)) | Configure |
| J28 | Envoy, OPA → Collector | Refusals and decisions | Same machine | JSON file | Configure |
| J29 | Both Keycloaks, edge gateway, management entrance, proxies → Collector | Sign-ins, blocked requests | Same machine | JSON file | Configure |
| J30 | Collector on a node → Telemetry gateway | All events and metrics | On the node a SPIRE certificate, at the gateway one placed at creation | Through an Envoy at each end. See [findings 3](#3-the-telemetry-zone-cannot-fetch-an-identity) and [4](#4-the-telemetry-gateway-cannot-tell-senders-apart) | **Test first** |
| J31 | OPNsense, Suricata → Telemetry gateway | Refused connections, alerts | Certificate, checked by the Envoy at the entrance | [Syslog over TLS](https://docs.opnsense.org/manual/settingsmenu.html), and [JSON for alerts](https://docs.opnsense.org/manual/ips.html). Some records of dropped packets stay on the firewall ([ADR-0028](../adr/0028-guard-the-zone-borders-with-opnsense-and-suricata.md)). Other devices: plain syslog, and only their address as proof | **Test first** |
| J32 | Telemetry gateway → VictoriaMetrics, VictoriaLogs | Metrics, logs | Write-only account | [Both accept OTLP](https://docs.victoriametrics.com/victorialogs/data-ingestion/opentelemetry/) | Built in |
| J33 | Perses → VictoriaMetrics, VictoriaLogs | Queries | Read-only account | Plug-ins that come with Perses. The supplier of the stores documents both, for [metrics](https://docs.victoriametrics.com/victoriametrics/integrations/perses/) and [logs](https://docs.victoriametrics.com/victorialogs/integrations/perses/) ([ADR-0027](../adr/0027-show-telemetry-with-perses-and-alert-with-vmalert.md)) | Configure |
| J49 | vmalert → VictoriaMetrics, VictoriaLogs | Questions of the alert rules, state of the alerts | Read-only account, and one that writes the state | [One copy for each store](https://docs.victoriametrics.com/victorialogs/vmalert/) | Configure |
| J50 | vmalert → Alertmanager | Alerts | Same machine | [Made to work together](https://docs.victoriametrics.com/victoriametrics/vmalert/) | Built in |
| J34 | Alertmanager → ntfy | Alerts | Token that may only write | Webhook. [ntfy has a template for Alertmanager](https://docs.ntfy.sh/publish/#pre-defined-templates) | Configure |
| J51 | ntfy → Outbound proxy | A call that wakes an iPhone, without the text of the alert | None: the outbound proxy lets only ntfy.sh through | [Documented by ntfy](https://docs.ntfy.sh/config/#ios-instant-notifications). Not needed for Android | Configure |
| J35 | Telemetry gateway → Wazuh | Security events | Same machine | JSON file. [Wazuh 5 needs new decoders](https://documentation.wazuh.com/current/release-notes/release-5-0-0.html). Optional | **Test first** |
| J62 | Administrator's computer → Telemetry gateway | Events of Tetragon | Identity of the device | Through private access. The entrance knows each device by name, and its keys are placed there (ADR-0032). How they are renewed when SPIRE changes its key is not tried | **Test first** |
| J63 | Suspension controller, decoys → Collector | Suspensions, each touch of a decoy | Same machine | JSON file | Configure |
| J36 | OpenBao → Backup store | Encrypted copies | Add-only account | Snapshot, then restic | Configure |
| J37 | Nautobot, Forgejo, midPoint, both Keycloaks, the directory → Backup store | Copies | Add-only account | Export, then restic. The C4 model shows only the first two | Configure |

### Suspicion: from an alert to a refusal

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J64 | Suspension controller → VictoriaMetrics | State of alerts | Read-only account | HTTP. Not written ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)) | **Own code** |
| J65 | Suspension controller → midPoint | Which identities belong to whom | Read-only account | Its interface. Not written | **Own code** |
| J66 | Suspension controller → Forgejo | Approved reauthorisations | Read-only account | Git. Not written | **Own code** |
| J67 | OPA → Suspension controller | The signed list of suspended identities | Signature. Which key is not decided | [OPA fetches signed files by itself](https://www.openpolicyagent.org/docs/management-bundles). Whether the next request is then refused, while its token is valid, must be shown | **Test first** |

The controller opens all but one of these connections, and changes nothing at the other end. The state of alerts is what J49 writes.

### Network intent: from a wish to a firewall

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J38 | Nautobot → Intent exporter | Firewall intent | Read-only account | Webhook, then the API. Not written | **Own code** |
| J39 | Intent exporter → Forgejo | A pull request | Account that can only propose | API. Not written | **Own code** |
| J40 | Test runner → Batfish | Rendered rules, a verdict | Same machine | Does not list OPNsense. Only a Python client is [documented](https://batfish.readthedocs.io/en/latest/getting_started.html). Ours must be Rust (ADR-0007) | **Own code** |
| J41 | Ansible → OPNsense, Suricata | Approved rules, attack patterns, a daily comparison | Credential for one job | [Ansible collection](https://github.com/O-X-L/ansible-opnsense), which must match the OPNsense version. The intent exporter writes the rules as its data (ADR-0028) | **Test first** |
| J42 | Nautobot → Network devices | The real settings | Read-only credential | Golden Config, once a day. We found no support for OPNsense, so J41 compares there | Configure |
| J52 | OPNsense → Outbound proxy | Updates, attack patterns | Not decided. It has no SPIRE certificate | We found no proxy setting in the documentation of OPNsense. The way out may be a mirror of our own (ADR-0028) | **Test first** |

### People: who may sign in where

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J43 | NetBird → Everyday Keycloak | Sign-ins to the private network | Client registration | [Documented by NetBird](https://docs.netbird.io/selfhosted/identity-providers/keycloak). It also offers passwords of its own, which must be closed (EDG-02). Whether that is possible is not known | **Test first** |
| J44 | Management entrance → Perses | Requests of analysts | Certificate of the entrance, token of the person | The entrance signs the analyst in, because the usual way needs a connection that finding 3 refuses | **Test first** |
| J45 | Forgejo, Nautobot, midPoint, OpenBao → Privileged Keycloak | Sign-ins of engineers and administrators | Client registration | OpenID Connect | Configure |
| J68 | Browser of an administrator → Management entrance | Requests, the person and the device | Hardware key, and a certificate of the device | A browser does not use an identity from SPIRE by itself. If it cannot be done, a certificate in the TPM takes its place ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)) | **Test first** |
| J69 | Management entrance → Privileged Keycloak | Sign-ins, and the keys that check tokens | Client registration | OpenID Connect ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) | Configure |
| J70 | Management entrance → Forgejo, Nautobot, midPoint, OpenBao | Requests of administrators | SPIRE certificates, both ways | Mutual TLS, with an Envoy beside a program that cannot check it | Configure |
| J71 | Nautobot → OPA | Listed devices and their owners | Not decided | The way is not decided. See finding 9 | **Test first** |
| J72 | Privileged Keycloak → Directory | Accounts, and whether one is locked | Read-only account | LDAP over TLS. **Tested in part:** Keycloak must check the lock in its sign-in flow ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md)) | Configure |
| J73 | Everyday Keycloak → Privileged Keycloak | Sign-ins of its own administrators | Client registration | OpenID Connect | Configure |
| J74 | Everyday Keycloak → Sign-in service of the organisation | Everyday sign-ins | Client registration | Through the outbound proxy. Depends on what the organisation has | Configure |
| J75 | midPoint → Directory | New accounts and locks, never the removal of one | Own account with limited rights | LDAP over TLS. **Tested in part**, under four rules (ADR-0031) | Configure |
| J76 | midPoint → Everyday Keycloak | Clients of AI agents | Own account with limited rights | Whether it can create them without rights over other clients is not known ([ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)) | **Test first** |
| J77 | midPoint → List of people, sign-in service of the organisation | Who joins and leaves, everyday accounts | Service account | Through the outbound proxy, with a connector for what the organisation has | Configure |
| J78 | Second person → Directory | The opening of a privileged account | Their own privileged account | No tool is chosen. See finding 9 | **Test first** |

FreeRADIUS is left out, because it is [added only when needed](07-deployment-view.md#add-only-when-needed).

### Out-of-band: when nobody can sign in

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J79 | Listed computer → Guacamole | Sign-ins in an emergency | WireGuard key, password, one-time code | A tunnel and accounts of its own ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)) | Configure |
| J80 | Guacamole → Consoles of hosts, firewalls, switches | Repairs | A local account of the console, typed in each time | [SSH, telnet, VNC or RDP](https://guacamole.apache.org/doc/gug/configuring-guacamole.html). A port with only a web page needs a small desktop on the island | Configure |
| J81 | Island → Telemetry gateway | Every touch, recordings | Certificate placed at creation | The proof is our assumption, as in finding 3 | Configure |
| J82 | Island → Phones | A short message at every touch | Its own line | Over the mobile network. No product is chosen | **Test first** |

### Tests: does it hold?

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J46 | Atomic Red Team, Chaos Mesh → Tetragon and the other controls | A known attack, a removed part | Test environment only | Started by Flux ([ADR-0022](../adr/0022-test-every-layer-continuously-in-three-ways.md)) | Configure |
| J47 | vmalert → VictoriaLogs | Did the refusal arrive? | Read-only account | An alert rule first. A small Rust program only if a rule is not enough | Configure |

### Gaps: from a requirement to an answer

| | From → to | Carries | Proof | How they join | State |
| :-- | :-- | :-- | :-- | :-- | :-- |
| J83 | Gap console → Forgejo | Requirements, enablers, exceptions | Read-only account | Git. Needs a form of the requirements that a program can read, and there is none yet. Not written ([ADR-0040](../adr/0040-show-every-gap-between-the-architecture-and-what-runs-in-a-console-of-our-own.md)) | **Own code** |
| J84 | Gap console → VictoriaLogs, VictoriaMetrics | Results of tests, settings, states | Read-only account | HTTP. Not written | **Own code** |
| J85 | Host → Collector | The settings of the host, such as the mode of SELinux or AppArmor | Same machine | JSON file. Which program writes it is not decided: a listed project first, then a small reader of our own | **Own code** |
| J86 | Management entrance → Gap console | Requests of administrators | SPIRE certificates, both ways | Mutual TLS, as in J70 | Configure |

### When to test the doubtful joints

A doubt is cheapest before anything rests on it. Five can overturn a decision, so they belong to EN1. The others wait for their own step. The steps are our own assessment.

| Step of the [runway](07-runway.md) | Test first |
| :-- | :-- |
| **EN1.** Can overturn a decision | J43, J67, J68, J76. The fifth question, on the directory, is answered in part (J75) |
| **EN3.** Signed delivery | J53, J55 |
| **EN13.** Out-of-band road | J82 |
| **EN14.** Privileged directory | J78 |
| **EN6.** Road to a person | J30, J35, J44 |
| **EN7.** Count the network | J18, J31, J41, J52 |
| **EN9.** Prove every call | J61 |
| **EN17.** Device identity | J62, J71 |

## What does not fit yet

Nine findings. The first four can stop the work, so they come first.

| | Finding | If we ignore it | Answer |
| :-: | :-- | :-- | :-- |
| 1 | One signature has four readers | Nothing starts, or unsigned software does | Tested. Kyverno also checks host images (ADR-0025) |
| 2 | The signer shares a room with unapproved code | A proposed change could sign itself | A third group of runners. OpenBao's part is tested |
| 3 | The Telemetry zone cannot fetch an identity | No central log, or a hole in the zone | [ADR-0024](../adr/0024-put-envoy-on-the-telemetry-road.md) |
| 4 | The telemetry gateway cannot tell senders apart | A stolen service can write false events | ADR-0024 |
| 5 | A restart locks OpenBao | Each host update needs people with keys | Decide in EN3 |
| 6 | A cluster cannot prove itself with Kubernetes | The root must reach into every cluster | TPM, or a placed certificate |
| 7 | The web firewall needs a trial | A slow or unstable entrance | Tested. Repeat with real traffic |
| 8 | Four flows are missing from the flow matrix | Default deny blocks our own design | Three added, one refused |
| 9 | The new parts leave three roads open | Work starts without an answer | Decide before EN9, EN14 and EN17 |

EN1 and EN3 are steps of the [runway](07-runway.md).

### 1. One signature has four readers

The design rests on this: software is signed once, and checked by whoever starts it.

```mermaid
flowchart LR
    B["OpenBao<br/>holds the key"] --> S["cosign<br/>signs"] --> R["Forgejo registry<br/>stores image<br/>and signature"]
    R --> F["Flux<br/>checks policy"]
    R --> K["Kyverno<br/>checks images,<br/>also of hosts"]
    R -. "refuses all" .-> H["Kairos<br/>own check"]
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    class B,S k
    class R n
    class F,K k
    classDef x fill:#FFFFFF,stroke:#162436,color:#162436,stroke-dasharray:5 3
    class H x
```

Since version 3, cosign stores signatures in a new form by default. Each reader has moved at its own speed. We signed images in both forms, stored them in Forgejo, and offered each reader a good, an unsigned and a wrongly signed one:

| Reader | What we found |
| :-- | :-- |
| Forgejo registry | The new form uses a newer part of the registry standard ("referrers"). [One outside test](https://github.com/lajstrom/lajstrom/blob/main/docs/registries/forgejo.md) of Forgejo 17.0.1 found it missing, and so did we in 15.0.15. cosign's fallback works: it stores the signature under a tag |
| Flux | Reads cosign 3 [from version 2.8](https://fluxcd.io/blog/2026/02/flux-v2.8.0/). **Works** with both forms, and refuses the bad ones |
| Kyverno | Only through `ImageValidatingPolicy`. The older `ClusterPolicy`, which most examples still use, [stopped working in 1.20](https://kyverno.io/blog/2026/11/12/announcing-kyverno-release-1.20/). **Works** with both forms, and refuses the bad ones |
| Kairos | **Does not work.** It refuses signed images too, because it expects an entry in a transparency log. Our image also lacked the cosign program. With both changed by hand, it read both forms |

So the form is not the problem, and we can use the new one. The gap is on the hosts: the Kairos operator skips Kairos' check altogether, and it installed an unsigned image in the test.

**Answer:** Kyverno checks host images before the operator can use them ([ADR-0025](../adr/0025-let-kyverno-check-every-image-that-upgrades-a-cluster-node.md)).

### 2. The signer shares a room with unapproved code

[ADR-0012](../adr/0012-host-git-pipeline-and-registry-with-forgejo.md) has two groups of runners. *Test runners* have no secrets, and *deploy runners* run approved versions only. The first model let the test hosts ask for signatures. That is a secret in all but name. The model now shows the third group.

**Answer:** a third group, *release runners*. They build and sign only from the protected branch, on hosts that never saw a proposed change. OpenBao enforces it: the token from Forgejo [names the branch and the workflow](https://forgejo.org/docs/latest/user/actions/security-openid-connect/), and a job of a pull request gets a token that says so. The test confirmed it: only the release workflow on the protected branch got a credential. Another workflow, another branch, a pull request and `pull_request_target` were refused, and a pull request from a fork was offered no token.

The test also showed what the role must name. A role without the workflow file let another workflow sign in. In Forgejo 15.0.15, the field `ref_protected` said "false" for a protected branch, and `pull_request_target` carried the same `sub` as an approved change, so neither can be relied on alone. [ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md) adds the third group to ADR-0012.

The open question of ADR-0012 also looks better now: an [independent example](https://eyenx.ch/2026/08/26/forgejo-actions-jwt-id-tokens-for-openbao/) of Forgejo signing in to OpenBao was published in August 2026, and our own test worked too.

### 3. The Telemetry zone cannot fetch an identity

[ADR-0015](../adr/0015-five-zones-with-default-deny-between-them.md) lets Telemetry open connections only to deliver alerts. [ADR-0018](../adr/0018-collect-telemetry-with-the-opentelemetry-collector.md) wants mutual TLS at its gateway. The certificate comes from SPIRE, in the Platform zone, and must be *fetched*. Both rules cannot hold.

Opening the border is the easy answer, and the wrong one. Telemetry would then depend on Platform within hours, and it exists to survive the loss of the others.

**Answer:** give the gateway its certificate when its machine is created ([ADR-0024](../adr/0024-put-envoy-on-the-telemetry-road.md)). Analysts have the same problem: Perses [calls Keycloak to finish a sign-in](https://perses.dev/perses/docs/concepts/authentication/), and we found no setting that avoids it. To try first: the management entrance signs the analyst in, and an Envoy in front of Perses checks the token [against a local file of keys](https://www.envoyproxy.io/docs/envoy/latest/configuration/http/http_filters/jwt_authn_filter). That is not tested ([ADR-0027](../adr/0027-show-telemetry-with-perses-and-alert-with-vmalert.md)).

### 4. The telemetry gateway cannot tell senders apart

ADR-0018 says that the gateway accepts only listed senders. The Collector checks that a certificate comes from our authority. Its [documentation of these settings](https://github.com/open-telemetry/opentelemetry-collector/blob/v0.167.0/config/configtls/README.md) mentions no check of the *name* in it. Every workload in KINETIC has such a certificate, so a stolen one could send false events.

**Answer:** an Envoy in front of the gateway checks the name. Envoy already does this elsewhere in the design (ADR-0024).

### 5. A restart locks OpenBao

OpenBao starts *sealed*: it cannot read its own data until it gets a key. By default, people type that key in ([OpenBao](https://openbao.org/docs/configuration/seal/)). KINETIC replaces host images often, and each replacement restarts a machine. Without a decision, every host update waits for several people.

**Answer:** decide in EN3 where an automatic key lives. It must be outside the Platform zone, for example in a hardware module, or in a second, very small OpenBao. The first costs money, and the second is one more part to protect.

### 6. A cluster cannot prove itself with Kubernetes

[ADR-0014](../adr/0014-one-spiffe-trust-domain-per-environment.md) proves cluster nodes with a Kubernetes token. Inside a cluster that works. The SPIRE *server* of a cluster must also prove itself to the root server. With the same method, the root would have to [ask that cluster's Kubernetes](https://github.com/spiffe/spire/blob/main/doc/plugin_server_nodeattestor_k8s_psat.md), so Platform would open a connection into Application. The zones forbid it.

**Answer:** use what ADR-0014 already names for virtual machines: a TPM, or a certificate placed at creation. For the same reason, workloads sign in to OpenBao with a token from SPIRE, and not with [Kubernetes sign-in](https://openbao.org/docs/auth/kubernetes/).

### 7. The web firewall needs a trial

Coraza runs inside Envoy as a small plug-in (Wasm). The latest release of that plug-in that we found is 0.6.0, from July 2025. Its [release notes](https://github.com/corazawaf/coraza-proxy-wasm/releases) report memory leaks and slowdowns in the tools it is built with, and advise extensive testing. A newer way to load it into Envoy exists, but we found no stable release.

**What the test showed.** Three copies of Envoy 1.40.2 each received 200 requests a second: one without a firewall, one with the plug-in, and one with the newer way, a *module*. We planned 24 hours. The test machine restarted after 22 hours and 52 minutes, so the last hour is missing.

| | No firewall | Plug-in 0.6.0 | Module |
| :-- | --: | --: | --: |
| Memory in hour 3 | 66 MB | 318 MB | 166 MB |
| Memory in the last hour | 67 MB (+2.4%) | 325 MB (+2.3%) | 168 MB (+1.2%) |
| Restarts, server errors | 0, 0 | 0, 0 | 0, 0 |
| Time for 99% of page requests | 1.8 ms | 6.9 ms | 4.2 ms |
| Use of one processor core | 4% | 44% | 29% |

The times are the median of 272 runs of five minutes. Seven attacks, chosen by hand, were refused each time, and normal requests passed. We found no memory leak at this load. Three things to know:

- **Short delays.** In three or four of the runs, 1% of requests took up to 2 seconds. The test machine's disk was busy at that time, and the copy without a firewall slowed down once too, but less. We have not proved the cause.
- **One server error in an earlier run.** In a first try of four hours, the plug-in returned one error 503 in about 2.9 million requests. We do not know why.
- **The log fills the disk.** The firewall wrote almost 9 GB of log in those four hours, because it recorded a warning for every request. Limit the log before you use it.

**Answer:** Coraza can stay. The plug-in passed, and the module needed about half the memory. The load was light and even, so repeat the test with traffic like your own. The full test set of the rules, and large uploads, were not tried.

### 8. Four flows are missing from the flow matrix

We compared the joints with the [flow matrix](07-deployment-view.md#73-who-may-talk-to-whom). An empty cell means refused, so a forgotten flow breaks the design itself.

| Flow | Needed for | Result |
| :-- | :-- | :-- |
| Application → Platform: secrets | J17, IDN-04 | Added |
| Application → Platform: keys that check user tokens | J22, CTL-03 | Added |
| Deployment → Platform: certificates | J30, for the runners' own events | Added |
| Telemetry → Platform: certificates | J30 | **Refused.** Finding 3 |

The C4 model shows J17, J22 and the road of J30 with its two Envoys.

### 9. The new parts leave three roads open

ADRs 0029 to 0039 say what must happen. Joining the parts showed three places where they do not say how.

| Road | What is open | Suggestion |
| :-- | :-- | :-- |
| J78. A second person → Directory | The directory speaks LDAP, and the management entrance carries web requests. No tool is chosen to open an account | A small web page, or an existing one, behind the management entrance. It must use the rights of the person and have none of its own |
| J71. Nautobot → OPA | How OPA learns which devices are listed, and whose they are | Through Git and Flux, like all other policy. A new device then waits for an approval |
| J61. A service → Keycloak | A token for the next service needs a request that the [flow matrix](07-deployment-view.md#73-who-may-talk-to-whom) does not name | Test first, then add the flow |

The suggestions are our own assessment, and nothing is decided. All other new joints have their flow in the matrix.

## What the first test showed

From 24 to 26 December 2026 we tried the joints of [EN1](07-runway.md#en1-prove-the-joints) on three throwaway virtual machines, with invented data. A refusal counts only if the same reader also accepted the good version.

| What | Version | Result |
| :-- | :-- | :-- |
| Flux reads a signature from Forgejo | Flux 2.10.2, Forgejo 15.0.15, key in OpenBao 2.7.4 | Works. Unsigned, wrong key and a moved tag are refused |
| Kyverno reads the same signature | Kyverno 1.20.0 | Works, with the same refusals |
| Kairos' own check | Kairos 4.9.3 | **Fails.** Signed images are refused too |
| Kairos operator, without Kyverno | Operator 0.4.0 | **Installs an unsigned image** |
| Kairos operator, with Kyverno | Operator 0.5.0 | Works on one node, if the step that empties the node is off. Two nodes are not tested |
| OpenBao gives a credential for signing | Forgejo 15.0.15 | Works. Only the release workflow on the protected branch gets it |
| Tetragon blocks a write to a file | Tetragon 1.8.0, Ubuntu 26.04, kernel 7.0 | Works, as root too. [Its limits](../layers/kernel.md#limits) matter |
| Coraza refuses attacks, under load | Coraza plug-in 0.6.0 and the newer module, Envoy 1.40.2 | Works. Memory was level for almost 23 hours ([finding 7](#7-the-web-firewall-needs-a-trial)) |

This shows that the products *can* work together. It is not a test of KINETIC as a whole. The [prototype](../README.md#status-and-ambition) for that is still being built.

## What must start first

Each arrow means "cannot start without". Follow any of them, and you come back to where you began.

```mermaid
flowchart LR
    CL["Platform cluster"] --> HI["Host image"]
    HI -- "built by" --> RU["Runners"]
    HI -- "signed by" --> BA["OpenBao"]
    RU -- "get work from" --> FO["Forgejo"]
    FO -- "installed by" --> FL["Flux"]
    BA -- "installed by" --> FL
    FL -- "pulls from" --> FO
    FL -- "needs a network" --> CI["Cilium"]
    CI -- "gets rules from" --> FL
    CI --> CL
    CL -- "created by" --> DE["Deploy job"]
    DE -- "runs on" --> RU
    DE -- "gets a credential from" --> BA
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    class CL,FO,BA d
    class HI,RU,FL,CI,DE k
```

These eight parts form **one knot**. We checked the dependencies of the 16 main parts that the design had before ADR-0029: every loop is inside this knot, and nothing outside it waits in a circle. It is cut in two places:

| Cut | How | Afterwards |
| :-- | :-- | :-- |
| Cilium waits for Flux | Cilium starts with the cluster, from the host image. A Kubernetes cluster [has no pod network without such a plug-in](https://kubernetes.io/docs/concepts/extend-kubernetes/compute-storage-net/network-plugins/) | Flux takes over its settings and rules |
| Everything else | A temporary **seed** builds and signs the first images ([ADR-0023](../adr/0023-start-from-a-temporary-seed-and-rebuild-from-it.md)) | The platform rebuilds everything itself, and the seed is destroyed |

Two smaller circles remain, and both have an answer already. Administrators reach Keycloak through NetBird, which asks Keycloak who they are: a tested emergency account and the out-of-band road break it ([Edge](../layers/edge.md#when-it-fails), [ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)). Kyverno refuses what is unsigned, also after a power cut: the parts that a cluster needs to start are exempt ([ADR-0016](../adr/0016-fail-closed-fail-static-or-fail-loud.md)).

ADRs 0029 to 0039 add a larger circle. Whoever repairs the management entrance, the privileged Keycloak, the directory, OPA or SPIRE needs all of them to sign in. The out-of-band road breaks it, so EN13 comes before EN4. The [runway](07-runway.md#why-this-order) says why midPoint comes after Keycloak.

## Where our own code is needed

[ADR-0006](../adr/0006-reuse-open-source-projects-and-write-mainly-glue-code.md) allows code only where nothing else joins two parts.

| Program | Joints | Certain? |
| :-- | :-- | :-- |
| Intent exporter | J38, J39 | Yes. [Designed](05-building-block-view.md#54-our-own-code-the-intent-exporter), not written |
| Batfish client | J40 | Yes, if Batfish is used. It has an [HTTP interface](https://github.com/batfish/pybatfish/blob/master/pybatfish/client/consts.py), but the only documented client is Python |
| Suspension controller | J64 to J67 | Yes. Described in [ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md), not written |
| Gap console | J83 to J85 | Yes. Described in [ADR-0040](../adr/0040-show-every-gap-between-the-architecture-and-what-runs-in-a-console-of-our-own.md). The form that serves the platform is not written. Only the part that reads a host (J85) may come from another project |
| Between midPoint and Keycloak | J76 | Only if midPoint cannot create the client of an AI agent without rights over others |
| Judge of test results | J47 | Only if an alert rule in vmalert cannot say "this refusal did not arrive" |

Not needed: code for signing, certificates, moving logs, or bringing settings to Envoy. Listed products do all of that.

## Unchanged after this check

- **Mutual TLS inside a cluster** stays switched off. The documentation of the coming Cilium 1.21 has [removed the old method](https://docs.cilium.io/en/latest/operations/upgrade/), as ADR-0017 expected, and still calls the new one beta.
- **SPIRE Controller Manager** still calls itself pre-production. ADR-0014 names the way back.
