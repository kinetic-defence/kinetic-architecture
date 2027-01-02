---
type: architecture
scope: Architecture
subject: "arc42 section 6: how a request and a policy change pass through KINETIC"
artifact: arc42-06-runtime-view
status: draft
owner: "@atterdag"
concepts: [arc42, c4, scenarios]
tags: [architecture, kinetic, arc42]
sources: []
date: 2026-12-24
---

# 6. Runtime view

Part of the [arc42 documentation](README.md).

**You learn here:** what really happens, step by step, when a user clicks, a service starts, a rule changes, an attack comes, or a part stops.

## 6.1 How to read these diagrams

Time runs from top to bottom. Each column is a person or a program. An arrow is one step, with the protocol in brackets. The diagrams show the normal course, and the text says what happens when a step is refused.

## 6.2 A user request

Anna opens an application in her browser.

<!-- c4:Request -->

```mermaid
sequenceDiagram

  actor 1 as User<br />[Person]
  participant 14 as Edge gateway<br />[Container: Envoy, Coraza]
  participant 15 as Everyday identity provider<br />[Container: Keycloak]
  participant 29 as Service proxy<br />[Container: Envoy]
  participant 36 as Policy engine<br />[Container: Open Policy Agent]
  participant 6 as Protected workloads<br />[Software System]

  1->>14: Opens the application<br />[HTTPS]
  14->>15: Passes the sign-in on<br />[OIDC]
  14->>29: Forwards the request over mutual TLS<br />[HTTPS, mTLS]
  29->>36: Asks whether this user may do this<br />[gRPC, ext_authz]
  29->>6: Passes the allowed request<br />[HTTP, local]
```

<!-- /c4:Request -->

| Step | What is checked | If the answer is no |
| :-- | :-- | :-- |
| 1. The browser reaches the edge gateway | Does the request look like a known attack? Are there too many? | Refused, and recorded |
| 2. The sign-in goes to Keycloak | Does Anna's device hold her passkey? | No session |
| 3. The gateway forwards the request over mutual TLS | Is the caller really the gateway? Is Anna's token valid? | Refused by the service proxy |
| 4. The proxy asks OPA | May Anna do this, to this item? | Refused, with a reason in the log |
| 5. The application answers | – | – |

OPA also refuses Anna if her identity is suspended ([section 6.8](#68-an-identity-leaves-its-role)). Four more controls act **without being asked**, so they are not in the diagram. Cilium lets only listed callers connect to this service. Tetragon watches what the application does. SELinux or AppArmor keeps it within fixed limits. Kyverno checked its image before it started.

### When that service calls another one

The web service needs the stock level, from a service in the same cluster.

<!-- c4:InternalCall -->

```mermaid
sequenceDiagram

  participant 77 as Cluster deployment<br />[Container: Flux]
  participant 35 as Service mesh<br />[Container: Cilium, Envoy]
  participant 6 as Protected workloads<br />[Software System]
  participant 26 as SPIRE agent<br />[Container: SPIRE]
  participant 36 as Policy engine<br />[Container: Open Policy Agent]

  77->>35: Applied the list of callers and paths earlier<br />[Kubernetes API]
  6->>26: The web service gets a token that is valid for the stock service only<br />[Workload API, Unix socket]
  6->>35: It asks for the stock level, and shows the token<br />[HTTP]
  35->>6: Lets the call through to the stock service, if the caller is listed<br />[HTTP]
  6->>36: The stock service checks the token, and asks whether the caller is suspended<br />[HTTP, local]
```

<!-- /c4:InternalCall -->

Two independent checks, and both must say yes ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)):

- **Cilium** knows the caller by its labels in the cluster. It decides who may connect, and is the fallback.
- **The stock service** checks the token: is it genuine, meant for this service, not expired, and is the caller not suspended? Then it decides which function and data the caller may have.

If the call is made for Anna, a token of hers that was issued for the stock service comes along, and both must be allowed. A service that holds sensitive data or can change others asks for mutual TLS instead of a token. A bought service that cannot check gets an Envoy beside it.

### When an administrator works

Per opens Nautobot from a listed computer.

<!-- c4:AdminRequest -->

```mermaid
sequenceDiagram

  participant 12 as Administrator workstation<br />[Software System]
  participant 19 as Private access<br />[Container: NetBird]
  participant 16 as Management entrance<br />[Container: Envoy]
  participant 17 as Privileged identity provider<br />[Container: Keycloak, second installation]
  participant 18 as Privileged directory<br />[Container: LDAP, product not chosen]
  participant 36 as Policy engine<br />[Container: Open Policy Agent]
  participant 62 as Network source of truth<br />[Container: Nautobot, Firewall Models, Golden Config]

  12->>19: Joins the private network with an everyday sign-in<br />[WireGuard]
  12->>16: Opens Nautobot, and shows the certificate of the device<br />[HTTPS, mTLS]
  16->>17: Passes the privileged sign-in on<br />[OIDC]
  17->>18: Checks the separate account<br />[LDAPS]
  16->>36: Asks about person, device and suspension<br />[gRPC, ext_authz]
  16->>62: Passes the allowed request<br />[HTTPS, mTLS]
```

<!-- /c4:AdminRequest -->

| Refused when | By |
| :-- | :-- |
| Per uses an everyday account | The management entrance: wrong realm ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)) |
| The computer is not listed, or belongs to somebody else | OPA ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)) |
| Per or the computer is suspended | OPA ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)) |

If the identity services are down, this road is closed. Named people then use the [out-of-band road](05-building-block-view.md#the-out-of-band-road).

## 6.3 A service gets its identity

A service starts. It has no password, and still must prove who it is. [Workload identity](08-concepts-explained.md#workload-identity) explains the idea.

<!-- c4:IdentityIssue -->

```mermaid
sequenceDiagram

  participant 25 as SPIRE cluster server<br />[Container: SPIRE, Controller Manager]
  participant 24 as SPIRE root server<br />[Container: SPIRE]
  participant 77 as Cluster deployment<br />[Container: Flux]
  participant 29 as Service proxy<br />[Container: Envoy]
  participant 26 as SPIRE agent<br />[Container: SPIRE]

  25->>24: Gets a signing certificate for this cluster<br />[gRPC]
  77->>25: Registers which workload gets which name<br />[Kubernetes API]
  29->>26: Asks who am I<br />[SDS, Unix socket]
  26->>25: Proves the node, and requests the identity<br />[gRPC]
  29->>26: Receives a certificate that expires in hours<br />[SDS, Unix socket]
```

<!-- /c4:IdentityIssue -->

The proof has two halves. The machine proves itself to the server first. Then the agent on that machine asks the kernel and Kubernetes which program is asking. A program that lies about its name gets nothing, because nobody listens to what it says.

The certificate lives for four hours and is renewed long before. The values are in [ADR-0014](../adr/0014-one-spiffe-trust-domain-per-environment.md).

## 6.4 A call to the outside

The shop needs a payment provider on the internet.

<!-- c4:OutboundCall -->

```mermaid
sequenceDiagram

  participant 6 as Protected workloads<br />[Software System]
  participant 29 as Service proxy<br />[Container: Envoy]
  participant 20 as Outbound proxy<br />[Container: Envoy]
  participant 9 as External services<br />[Software System]
  participant 47 as Telemetry collector<br />[Container: OpenTelemetry Collector]

  6->>29: Calls an outside service<br />[HTTP, local]
  29->>20: Forwards the call over mutual TLS<br />[HTTPS, mTLS]
  20->>9: Connects, if this service may use this destination<br />[HTTPS]
  20->>47: Reports a refused destination<br />[JSON, local file]
```

<!-- /c4:OutboundCall -->

What if the shop is taken over, and tries to skip the proxy? The two controls complement each other:

```mermaid
flowchart LR
    S["Shop service"] -- "listed name,<br/>through the proxy" --> P["Outbound proxy"] --> OK["Payment provider"]
    S -- "unlisted name,<br/>through the proxy" --> P2["Outbound proxy"] --> X1["Refused:<br/>not on its list"]
    S -- "directly,<br/>around the proxy" --> C["Cilium and<br/>the firewall"] --> X2["Refused: only the<br/>proxy may leave"]
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef h fill:#0F766E,stroke:#162436,color:#FFFFFF
    class S n
    class P,P2,C k
    class OK h
    class X1,X2 d
```

## 6.5 A firewall change

An engineer needs a new rule between two zones. No person ever types it into a firewall.

**First half: propose and approve.** Nothing has touched a device yet.

<!-- c4:FirewallPropose -->

```mermaid
sequenceDiagram

  actor 2 as Engineer<br />[Person]
  participant 62 as Network source of truth<br />[Container: Nautobot, Firewall Models, Golden Config]
  participant 63 as Intent exporter<br />[Container: Rust, not written yet]
  participant 69 as Policy source of truth<br />[Container: Forgejo]
  participant 71 as Test runners<br />[Container: Forgejo Runner]
  participant 74 as Network validation<br />[Container: Batfish]
  actor 3 as Approver<br />[Person]

  2->>62: Saves a new rule<br />[HTTPS]
  62->>63: Notifies<br />[Webhook, HTTPS]
  63->>62: Reads the intent<br />[REST or GraphQL]
  63->>69: Opens a pull request with a fixed version<br />[HTTPS]
  69->>71: Starts the checks<br />[HTTPS, polled by the runner]
  71->>74: Tests the rendered rules<br />[API]
  3->>69: Approves that version<br />[HTTPS]
```

<!-- /c4:FirewallPropose -->

**Second half: deploy and check.**

<!-- c4:FirewallDeploy -->

```mermaid
sequenceDiagram

  participant 69 as Policy source of truth<br />[Container: Forgejo]
  participant 73 as Deploy runners<br />[Container: Forgejo Runner]
  participant 28 as Secrets store<br />[Container: OpenBao]
  participant 75 as Host and device deployment<br />[Container: Ansible]
  participant 38 as Zone firewall<br />[Container: OPNsense]

  69->>73: Starts the deployment of that version<br />[HTTPS, polled by the runner]
  73->>28: Gets a credential for this job<br />[HTTPS]
  73->>75: Deploys that version<br />[CLI]
  75->>38: Configures the firewall<br />[HTTPS]
  75->>38: Compares later, and reports drift<br />[HTTPS]
```

<!-- /c4:FirewallDeploy -->

Three details carry the safety:

1. **The version is frozen.** What the approver reads is exactly what is deployed, even if someone edits Nautobot in the meantime (INT-04).
2. **Batfish tests before anyone reads.** It calculates what the new rules would allow, without touching a device, on platforms that it supports. OPNsense is not one of them, so this check is an [open point](../adr/0028-guard-the-zone-borders-with-opnsense-and-suricata.md#verification).
3. **Ansible looks again later.** It compares without changing anything. A rule that somebody changed by hand shows up as drift within a day (INT-05).

## 6.6 New software, or a new policy

The road is the same for an application, a policy for Cilium and a rule in OPA. Only the cluster's own controller has the right to change the cluster.

**First half: build, approve and sign.**

<!-- c4:SoftwareBuild -->

```mermaid
sequenceDiagram

  actor 2 as Engineer<br />[Person]
  participant 69 as Policy source of truth<br />[Container: Forgejo]
  participant 71 as Test runners<br />[Container: Forgejo Runner]
  participant 40 as Build checks<br />[Container: Gitleaks, Trivy]
  actor 3 as Approver<br />[Person]
  participant 72 as Release runners<br />[Container: Forgejo Runner]
  participant 41 as Release signing<br />[Container: cosign, Trivy]
  participant 28 as Secrets store<br />[Container: OpenBao]
  participant 70 as Artefact registry<br />[Container: Forgejo packages]

  2->>69: Proposes a change<br />[Git, HTTPS]
  69->>71: Starts the checks<br />[HTTPS, polled by the runner]
  71->>40: Looks for secrets and vulnerabilities<br />[CLI]
  3->>69: Approves the change<br />[HTTPS]
  69->>72: Starts the build of the approved version on a clean machine<br />[HTTPS, polled by the runner]
  72->>41: Records contents and origin<br />[CLI]
  41->>28: Requests a signature<br />[HTTPS]
  72->>70: Stores the signed artefact<br />[OCI, HTTPS]
```

<!-- /c4:SoftwareBuild -->

**Second half: the cluster fetches it.**

<!-- c4:SoftwareDeploy -->

```mermaid
sequenceDiagram

  participant 77 as Cluster deployment<br />[Container: Flux]
  participant 70 as Artefact registry<br />[Container: Forgejo packages]
  participant 42 as Admission control<br />[Container: Kyverno]
  participant 6 as Protected workloads<br />[Software System]

  77->>70: Pulls it and verifies the signature<br />[OCI, HTTPS]
  77->>42: Applies policy in the cluster<br />[Kubernetes API]
  42->>6: Admits the signed image<br />[Admission webhook]
```

<!-- /c4:SoftwareDeploy -->

The machine that builds and signs is not the one that tested the proposal, and neither can deploy ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)). The signature is checked at the end of the road, not only at the beginning. So a changed image in the registry is refused by the cluster itself.

A **host** follows the same road, with one more step, because the machine must restart. The cluster moves its programs to other machines, installs the new image, and restarts. If the image does not boot, the machine returns to the previous one ([ADR-0009](../adr/0009-build-virtual-machine-hosts-from-immutable-kairos-images.md)).

## 6.7 An attack that is stopped and seen

An attacker finds a flaw in a web application and tries to start a shell. The WAF did not recognise the request, so layer 1 has already failed.

<!-- c4:AlertFlow -->

```mermaid
sequenceDiagram

  participant 43 as Runtime enforcement<br />[Container: Tetragon, eBPF]
  participant 6 as Protected workloads<br />[Software System]
  participant 47 as Telemetry collector<br />[Container: OpenTelemetry Collector]
  participant 46 as Flow observer<br />[Container: Hubble]
  participant 48 as Telemetry sender<br />[Container: Envoy]
  participant 49 as Telemetry entrance<br />[Container: Envoy]
  participant 50 as Telemetry gateway<br />[Container: OpenTelemetry Collector]
  participant 52 as Log store<br />[Container: VictoriaLogs]
  participant 56 as Event correlation<br />[Container: Wazuh]
  participant 58 as Team messages<br />[Container: Mattermost]
  actor 4 as Security analyst<br />[Person]

  43->>6: Blocks a shell in a web service<br />[eBPF]
  43->>47: Writes the event<br />[JSON, local file]
  46->>47: Writes the related flows<br />[JSON, local file]
  47->>48: Passes both on, without secrets<br />[OTLP, local]
  48->>49: Sends them over mutual TLS<br />[OTLP, mTLS]
  49->>50: Passes them on, because the sender is listed<br />[OTLP, local]
  50->>52: Keeps them as evidence<br />[OTLP, HTTPS]
  50->>56: Hands them over for correlation<br />[JSON, local file]
  56->>58: Raises one correlated alert<br />[Webhook, HTTPS]
  58->>4: Notifies a named person<br />[HTTPS]
```

<!-- /c4:AlertFlow -->

The two Envoys, sender and entrance, prove who reports, so that a stolen service cannot write false events.

The refusal is automatic and takes no person. The alert is for what a program cannot do: understand how the attacker came in, and close that way.

What would the attacker have met next?

```mermaid
flowchart TB
    A["Passes the WAF"] --> B{"5. Kernel:<br/>start a shell?"}
    B -- "refused" --> S1["Stopped, and an alert"]
    B -- "gets past" --> C{"4. Network:<br/>reach other systems?"}
    C -- "refused" --> S2["Stuck in one service"]
    C -- "one listed path" --> D{"3. Control:<br/>is this call allowed?"}
    D -- "refused" --> S3["Can only do what the<br/>stolen service could"]
    D -- "allowed call" --> E{"1. Edge, outbound:<br/>send the data out?"}
    E -- "refused" --> S4["Data stays inside"]
    E -- "a listed destination" --> F["Loss is possible.<br/>Telemetry and recovery remain"]
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef h fill:#0F766E,stroke:#162436,color:#FFFFFF
    class A,F d
    class B,C,D,E k
    class S1,S2,S3,S4 h
```

The bottom box is there on purpose. No design prevents everything.

## 6.8 An identity leaves its role

A service calls a system that it never needed, and Tetragon reports a program that does not belong there. Two different sources agree.

<!-- c4:Suspend -->

```mermaid
sequenceDiagram

  participant 53 as Alert rules<br />[Container: vmalert]
  participant 51 as Metrics store<br />[Container: VictoriaMetrics]
  participant 60 as Suspension controller<br />[Container: Rust, not written yet]
  participant 68 as Identity governance<br />[Container: midPoint]
  participant 36 as Policy engine<br />[Container: Open Policy Agent]
  participant 14 as Edge gateway<br />[Container: Envoy, Coraza]
  actor 3 as Approver<br />[Person]
  participant 69 as Policy source of truth<br />[Container: Forgejo]

  53->>51: Keeps the alerts of two different sources<br />[HTTPS]
  60->>51: Reads both alerts<br />[HTTPS, read only]
  60->>68: Reads which other identities belong to it<br />[HTTPS, read only]
  36->>60: Fetches the new signed list within seconds<br />[HTTPS]
  14->>36: Asks about the next request, and gets a refusal<br />[gRPC, ext_authz]
  3->>69: Approves the reauthorisation later<br />[HTTPS]
  60->>69: Reads the approval, and takes the identity off the list<br />[HTTPS, read only]
```

<!-- /c4:Suspend -->

Nothing is deleted. The certificate is still valid, and is refused all the same. How trust comes back depends on what happened: sign in again, let a second person review it, or build it anew ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)). A part that many others need, such as Keycloak, is not closed as a whole. Its forbidden action is refused, and the copy that tried it is replaced ([ADR-0038](../adr/0038-trust-nothing-by-itself-and-act-when-anything-leaves-its-declared-role.md)).

Until EN16 of the [runway](07-runway.md#six-more-enablers), people suspend by hand.

## 6.9 When a part stops

[ADR-0016](../adr/0016-fail-closed-fail-static-or-fail-loud.md) sets three behaviours: controls fail **closed**, management fails **static**, and telemetry fails **loud**. The effect:

![What keeps working when one part stops](../assets/diagrams/what-keeps-working.svg)

Read the lower half first. The systems that *manage* can stop without stopping a user.

| Part that stops | What "limited" or "stops" means here |
| :-- | :-- |
| Edge gateway | No user gets in, and its events are missing. Run at least two |
| Outbound proxy | Whatever needs the outside fails. The rest works |
| Suricata, while it refuses | The traffic that it checks is refused: from the internet, to the internet, and from devices. Users cannot reach the edge gateway, and nothing can be downloaded. Everything else continues. Its alerts are missing |
| Both zone firewalls | The zones cannot reach each other. Calls inside a cluster continue. Logs wait on each node |
| Everyday Keycloak | People who are signed in continue until their session ends. Nobody new can sign in to an application. No new device joins the private network, and administrators need it, so they are cut off when their connection ends |
| Privileged Keycloak, or its directory | Users notice nothing. No administrator can sign in, except through the out-of-band road |
| midPoint | Nobody new, and no leaver is closed automatically. Everybody keeps working |
| Suspension controller | The last list stays in force. New suspensions wait, and the alert still reaches a person |
| Gap console | Nothing else notices. The gaps are not shown in one place until it is back |
| Out-of-band road | Nothing else notices. Its silence raises an alert |
| SPIRE server of one cluster | Works until the certificates end, within 4 hours. New programs get no identity |
| OpenBao | What runs keeps what it holds. Programs that need a secret do not start, and nothing can be signed or deployed |
| OPA beside one service | Requests to that service that need a decision are refused |
| Kyverno in one cluster | Nothing new starts in production namespaces, and a policy change that needs a new start waits |
| Nautobot | Network changes wait. Other changes continue |
| Forgejo | All changes wait. A machine that does not have an image yet cannot fetch it |
| Flux in one cluster | That cluster stays as it is, and drift is not corrected |
| The whole Telemetry zone | Protection continues, but nobody sees it. A watcher outside must notice |

This is what the design should do. Nothing has been tested.
