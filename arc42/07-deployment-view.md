---
type: architecture
scope: Architecture
subject: "arc42 section 7: where the components run, and the order in which they are built"
artifact: arc42-07-deployment-view
status: draft
owner: "@atterdag"
concepts: [arc42, deployment, roadmap]
tags: [architecture, kinetic, arc42]
sources: []
date: 2026-12-24
---

# 7. Deployment view

Part of the [arc42 documentation](README.md).

**You learn here:** where the parts run, which connections are allowed between them, and in which order to build.

This is a **reference environment**: an example that shows the rules. It is not a real one. **Gap:** sizes, cost and performance are unknown until the prototype has been measured.

## 7.1 Five zones

A **zone** is an area with its own border. Things are in the same zone when they share a purpose, an exposure and an owner. [ADR-0015](../adr/0015-five-zones-with-default-deny-between-them.md) sets five. One small island stands outside them on purpose: the out-of-band road ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)).

![The five zones and the main flows between them](../assets/diagrams/zones.svg)

Every border between two zones is a pair of OPNsense firewalls. Suricata runs on them and checks chosen traffic for known attacks ([ADR-0028](../adr/0028-guard-the-zone-borders-with-opnsense-and-suricata.md)).

Look at the direction of the arrows. The Platform zone holds the most valuable things, and pushes no change into the others: they come and fetch. An attacker in the Application zone finds no way *into* Platform except the few services that must answer there.

## 7.2 What runs where

### Zones that carry user traffic

<!-- c4:DeploymentWorkloads -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Deployment View: KINETIC - Reference"]
    style diagram fill:#ffffff,stroke:#ffffff

    subgraph 264 ["Edge zone"]
      style 264 fill:#ffffff,stroke:#444444,color:#162436

      265["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
      style 265 fill:#1d4ed8,stroke:#143697,color:#ffffff
      266["<div style='font-weight: bold'>Outbound proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets each workload reach its<br />own named destinations only.</div>"]
      style 266 fill:#1d4ed8,stroke:#143697,color:#ffffff
      267["<div style='font-weight: bold'>Management entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets a person through to a<br />management interface only<br />together with a listed<br />device.</div>"]
      style 267 fill:#1d4ed8,stroke:#143697,color:#ffffff
      268["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
      style 268 fill:#1d4ed8,stroke:#143697,color:#ffffff
      271["<div style='font-weight: bold'>Private access</div><div style='font-size: 70%; margin-top: 0px'>[Container: NetBird]</div><div style='font-size: 80%; margin-top:10px'>The only daily path towards<br />management interfaces.</div>"]
      style 271 fill:#1d4ed8,stroke:#143697,color:#ffffff
    end

    subgraph 273 ["Zone borders"]
      style 273 fill:#ffffff,stroke:#444444,color:#162436

      274["<div style='font-weight: bold'>Zone firewall</div><div style='font-size: 70%; margin-top: 0px'>[Container: OPNsense]</div><div style='font-size: 80%; margin-top:10px'>Refuses every connection<br />between zones that is not<br />listed.</div>"]
      style 274 fill:#1d4ed8,stroke:#143697,color:#ffffff
      276["<div style='font-weight: bold'>Attack detection</div><div style='font-size: 70%; margin-top: 0px'>[Container: Suricata, on the firewall]</div><div style='font-size: 80%; margin-top:10px'>Compares chosen traffic at<br />the zone borders with known<br />attack patterns.</div>"]
      style 276 fill:#1d4ed8,stroke:#143697,color:#ffffff
    end

    subgraph 278 ["Application zone"]
      style 278 fill:#ffffff,stroke:#444444,color:#162436

      subgraph 279 ["Every node"]
        style 279 fill:#ffffff,stroke:#444444,color:#162436

        280["<div style='font-weight: bold'>Cluster network</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Default deny at L3/L4, and<br />encryption between nodes.</div>"]
        style 280 fill:#1d4ed8,stroke:#143697,color:#ffffff
        281["<div style='font-weight: bold'>Service mesh</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, Envoy]</div><div style='font-size: 80%; margin-top:10px'>The fallback: lets only<br />listed callers connect inside<br />a cluster. The called service<br />checks the proof.</div>"]
        style 281 fill:#1d4ed8,stroke:#143697,color:#ffffff
        283["<div style='font-weight: bold'>Runtime enforcement</div><div style='font-size: 70%; margin-top: 0px'>[Container: Tetragon, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Watches and blocks processes,<br />files and connections.</div>"]
        style 283 fill:#1d4ed8,stroke:#143697,color:#ffffff
        284["<div style='font-weight: bold'>SPIRE agent</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Proves node and workload, and<br />delivers identities locally.</div>"]
        style 284 fill:#1d4ed8,stroke:#143697,color:#ffffff
        288["<div style='font-weight: bold'>Flow observer</div><div style='font-size: 70%; margin-top: 0px'>[Container: Hubble]</div><div style='font-size: 80%; margin-top:10px'>Records flows between<br />workloads.</div>"]
        style 288 fill:#1d4ed8,stroke:#143697,color:#ffffff
        290["<div style='font-weight: bold'>Telemetry collector</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Reads logs and metrics on<br />every node, removes secrets<br />and sends the rest on.</div>"]
        style 290 fill:#1d4ed8,stroke:#143697,color:#ffffff
        298["<div style='font-weight: bold'>Telemetry sender</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Proves to the Telemetry zone<br />which node is calling.</div>"]
        style 298 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph 301 ["Cluster services"]
        style 301 fill:#ffffff,stroke:#444444,color:#162436

        302["<div style='font-weight: bold'>Admission control</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kyverno]</div><div style='font-size: 80%; margin-top:10px'>Refuses unsigned images and<br />unsafe settings.</div>"]
        style 302 fill:#1d4ed8,stroke:#143697,color:#ffffff
        303["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 303 fill:#1d4ed8,stroke:#143697,color:#ffffff
        312["<div style='font-weight: bold'>SPIRE cluster server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE, Controller Manager]</div><div style='font-size: 80%; margin-top:10px'>Issues short-lived identities<br />in its own cluster.</div>"]
        style 312 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph 315 ["Application pod"]
        style 315 fill:#ffffff,stroke:#444444,color:#162436

        316["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
        style 316 fill:#475569,stroke:#313b49,color:#ffffff
        323["<div style='font-weight: bold'>Service proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Mutual TLS, tokens and<br />decisions, where a call<br />crosses a cluster border.</div>"]
        style 323 fill:#1d4ed8,stroke:#143697,color:#ffffff
        331["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
        style 331 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    265-. "<div>Asks whether an identity is<br />suspended</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->268
    267-. "<div>Asks about person, device and<br />suspension</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->268
    271-. "<div>Carries administrators to</div><div style='font-size: 70%'>[WireGuard]</div>" .->267
    274-. "<div>Gets updates and attack<br />patterns through</div><div style='font-size: 70%'>[HTTPS]</div>" .->266
    274-. "<div>Sends chosen traffic through</div><div style='font-size: 70%'>[Divert socket, local]</div>" .->276
    280-. "<div>Hands calls with HTTP rules<br />to</div><div style='font-size: 70%'>[eBPF]</div>" .->281
    265-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->284
    266-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->284
    267-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->284
    288-. "<div>Reads flows from</div><div style='font-size: 70%'>[gRPC]</div>" .->280
    283-. "<div>Writes events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->290
    288-. "<div>Writes flows for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->290
    298-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->284
    284-. "<div>Attests to and gets<br />identities from</div><div style='font-size: 70%'>[gRPC]</div>" .->312
    280-. "<div>Limits connections of</div><div style='font-size: 70%'>[eBPF]</div>" .->316
    316-. "<div>Call services in the same<br />cluster through</div><div style='font-size: 70%'>[HTTP]</div>" .->281
    281-. "<div>Passes allowed calls to</div><div style='font-size: 70%'>[HTTP]</div>" .->316
    283-. "<div>Watches and blocks processes<br />in</div><div style='font-size: 70%'>[eBPF]</div>" .->316
    316-. "<div>Get tokens for a call, and<br />the keys that check one, from</div><div style='font-size: 70%'>[Workload API, Unix socket]</div>" .->284
    302-. "<div>Admits or refuses</div><div style='font-size: 70%'>[Admission webhook]</div>" .->316
    265-. "<div>Forwards accepted requests to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->323
    323-. "<div>Sends outbound calls through</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->266
    323-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->284
    323-. "<div>Writes refused calls for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->290
    323-. "<div>Passes allowed requests to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->316
    331-. "<div>Writes decisions for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->290
    316-. "<div>Ask about users, data and<br />suspensions</div><div style='font-size: 70%'>[HTTP, local]</div>" .->331
    323-. "<div>Asks for a decision from</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->331

  end
```

<!-- /c4:DeploymentWorkloads -->

- **On every node** (a machine in a cluster) run the agents that enforce and observe. No program can avoid them by moving to another machine.
- **Once per cluster** run the services that decide what may start, and that issue identities. The edge and platform clusters have the same base.
- **In each pod** (the smallest unit that Kubernetes starts) the application has its own Envoy and OPA only where it needs them: for calls that cross a cluster border, and for decisions about users. Inside a cluster the called service checks the caller by itself ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)). Cilium, one on every node, decides who may connect ([ADR-0017](../adr/0017-use-cilium-service-mesh-between-services.md)).
- Every node starts from an immutable Kairos image ([ADR-0009](../adr/0009-build-virtual-machine-hosts-from-immutable-kairos-images.md)).

### Zones that govern and watch

<!-- c4:DeploymentManagement -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Deployment View: KINETIC - Reference"]
    style diagram fill:#ffffff,stroke:#ffffff

    subgraph 336 ["Platform zone"]
      style 336 fill:#ffffff,stroke:#444444,color:#162436

      337["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
      style 337 fill:#1d4ed8,stroke:#143697,color:#ffffff
      343["<div style='font-weight: bold'>Privileged identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak, second installation]</div><div style='font-size: 80%; margin-top:10px'>Signs administrators in with<br />hardware keys. Shares nothing<br />with the everyday one.</div>"]
      style 343 fill:#1d4ed8,stroke:#143697,color:#ffffff
      347["<div style='font-weight: bold'>Privileged directory</div><div style='font-size: 70%; margin-top: 0px'>[Container: LDAP, product not chosen]</div><div style='font-size: 80%; margin-top:10px'>Holds the separate accounts<br />of administrators.</div>"]
      style 347 fill:#1d4ed8,stroke:#143697,color:#ffffff
      349["<div style='font-weight: bold'>Network access control</div><div style='font-size: 70%; margin-top: 0px'>[Container: FreeRADIUS]</div><div style='font-size: 80%; margin-top:10px'>Admits wired and wireless<br />clients.</div>"]
      style 349 fill:#1d4ed8,stroke:#143697,color:#ffffff
      351["<div style='font-weight: bold'>SPIRE root server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Holds the root of trust and<br />certifies one server per<br />cluster.</div>"]
      style 351 fill:#1d4ed8,stroke:#143697,color:#ffffff
      353["<div style='font-weight: bold'>SPIRE device server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Issues identities to listed<br />workstations, in a trust<br />domain that no workload<br />accepts.</div>"]
      style 353 fill:#1d4ed8,stroke:#143697,color:#ffffff
      354["<div style='font-weight: bold'>Secrets store</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Holds secrets that an<br />identity cannot replace, and<br />signs images.</div>"]
      style 354 fill:#1d4ed8,stroke:#143697,color:#ffffff
      357[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
      style 357 fill:#162436,stroke:#0f1925,color:#ffffff
      360[("<div style='font-weight: bold'>Identity governance</div><div style='font-size: 70%; margin-top: 0px'>[Container: midPoint]</div><div style='font-size: 80%; margin-top:10px'>Owns the identities of people<br />and AI agents, their roles,<br />owners and end dates.</div>")]
      style 360 fill:#162436,stroke:#0f1925,color:#ffffff
      365["<div style='font-weight: bold'>Suspension controller</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Reads alerts, and signs the<br />list of suspended identities.<br />Can only take trust away.</div>"]
      style 365 fill:#0f766e,stroke:#0a524d,color:#ffffff
      370["<div style='font-weight: bold'>Intent exporter</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Turns saved network intent<br />into a reviewable, fixed<br />version.</div>"]
      style 370 fill:#0f766e,stroke:#0a524d,color:#ffffff
      373["<div style='font-weight: bold'>Gap console</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, own code]</div><div style='font-size: 80%; margin-top:10px'>Compares the requirements<br />with what runs, and shows<br />every gap. Only reads.</div>"]
      style 373 fill:#0f766e,stroke:#0a524d,color:#ffffff
      375[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
      style 375 fill:#162436,stroke:#0f1925,color:#ffffff
      380["<div style='font-weight: bold'>Artefact registry</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo packages]</div><div style='font-size: 80%; margin-top:10px'>Holds signed images and<br />policy bundles.</div>"]
      style 380 fill:#1d4ed8,stroke:#143697,color:#ffffff
    end

    subgraph 382 ["Deployment zone"]
      style 382 fill:#ffffff,stroke:#444444,color:#162436

      subgraph 383 ["Test hosts"]
        style 383 fill:#ffffff,stroke:#444444,color:#162436

        384["<div style='font-weight: bold'>Test runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Check proposed changes. Hold<br />no secret, and cannot sign or<br />deploy.</div>"]
        style 384 fill:#1d4ed8,stroke:#143697,color:#ffffff
        386["<div style='font-weight: bold'>Build checks</div><div style='font-size: 70%; margin-top: 0px'>[Container: Gitleaks, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Find secrets and<br />vulnerabilities in a proposed<br />change.</div>"]
        style 386 fill:#1d4ed8,stroke:#143697,color:#ffffff
        388["<div style='font-weight: bold'>Network validation</div><div style='font-size: 70%; margin-top: 0px'>[Container: Batfish]</div><div style='font-size: 80%; margin-top:10px'>Checks reachability and<br />shadowed rules before<br />deployment.</div>"]
        style 388 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph 390 ["Release hosts"]
        style 390 fill:#ffffff,stroke:#444444,color:#162436

        391["<div style='font-weight: bold'>Release runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Build approved versions and<br />have them signed. Cannot<br />deploy.</div>"]
        style 391 fill:#1d4ed8,stroke:#143697,color:#ffffff
        394["<div style='font-weight: bold'>Release signing</div><div style='font-size: 70%; margin-top: 0px'>[Container: cosign, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Asks for a signature, and<br />records contents and origin<br />of a release.</div>"]
        style 394 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph 397 ["Deploy hosts"]
        style 397 fill:#ffffff,stroke:#444444,color:#162436

        398["<div style='font-weight: bold'>Deploy runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Apply approved versions, each<br />to one target. Cannot build<br />or sign.</div>"]
        style 398 fill:#1d4ed8,stroke:#143697,color:#ffffff
        402["<div style='font-weight: bold'>Host and device deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Ansible]</div><div style='font-size: 80%; margin-top:10px'>Applies configuration to<br />devices, and to hosts without<br />Kairos.</div>"]
        style 402 fill:#1d4ed8,stroke:#143697,color:#ffffff
        406["<div style='font-weight: bold'>Cloud deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTofu]</div><div style='font-size: 80%; margin-top:10px'>Applies cloud networks,<br />security groups and virtual<br />machines.</div>"]
        style 406 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    subgraph 408 ["Telemetry zone"]
      style 408 fill:#ffffff,stroke:#444444,color:#162436

      409["<div style='font-weight: bold'>Network sensor</div><div style='font-size: 70%; margin-top: 0px'>[Container: Zeek]</div><div style='font-size: 80%; margin-top:10px'>Records metadata at zone<br />boundaries.</div>"]
      style 409 fill:#1d4ed8,stroke:#143697,color:#ffffff
      410["<div style='font-weight: bold'>Telemetry entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Accepts listed senders only,<br />and records refusals.</div>"]
      style 410 fill:#1d4ed8,stroke:#143697,color:#ffffff
      415["<div style='font-weight: bold'>Telemetry gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Receives accepted events, and<br />passes them on to the stores.</div>"]
      style 415 fill:#1d4ed8,stroke:#143697,color:#ffffff
      418["<div style='font-weight: bold'>Metrics store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaMetrics]</div><div style='font-size: 80%; margin-top:10px'>Keeps numbers over time.</div>"]
      style 418 fill:#1d4ed8,stroke:#143697,color:#ffffff
      422["<div style='font-weight: bold'>Log store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaLogs]</div><div style='font-size: 80%; margin-top:10px'>Keeps every event, and lets<br />no sender or reader delete<br />one.</div>"]
      style 422 fill:#1d4ed8,stroke:#143697,color:#ffffff
      425["<div style='font-weight: bold'>Alert rules</div><div style='font-size: 70%; margin-top: 0px'>[Container: vmalert]</div><div style='font-size: 80%; margin-top:10px'>Asks both stores the<br />questions in the alert rules,<br />and reports what is wrong.</div>"]
      style 425 fill:#1d4ed8,stroke:#143697,color:#ffffff
      428["<div style='font-weight: bold'>Alert routing</div><div style='font-size: 70%; margin-top: 0px'>[Container: Alertmanager]</div><div style='font-size: 80%; margin-top:10px'>Groups alerts, drops repeats<br />and chooses who is told.</div>"]
      style 428 fill:#1d4ed8,stroke:#143697,color:#ffffff
      430["<div style='font-weight: bold'>Dashboards</div><div style='font-size: 70%; margin-top: 0px'>[Container: Perses]</div><div style='font-size: 80%; margin-top:10px'>Reads both stores and draws<br />dashboards. Raises no alerts.</div>"]
      style 430 fill:#1d4ed8,stroke:#143697,color:#ffffff
      434["<div style='font-weight: bold'>Event correlation</div><div style='font-size: 70%; margin-top: 0px'>[Container: Wazuh]</div><div style='font-size: 80%; margin-top:10px'>Joins security events into<br />one story, where needed.</div>"]
      style 434 fill:#1d4ed8,stroke:#143697,color:#ffffff
      436["<div style='font-weight: bold'>Alert push</div><div style='font-size: 70%; margin-top: 0px'>[Container: ntfy, own server]</div><div style='font-size: 80%; margin-top:10px'>Shows alerts on the phones of<br />people.</div>"]
      style 436 fill:#1d4ed8,stroke:#143697,color:#ffffff
      439["<div style='font-weight: bold'>Team messages</div><div style='font-size: 70%; margin-top: 0px'>[Container: Mattermost]</div><div style='font-size: 80%; margin-top:10px'>Brings correlated alerts and<br />approvals to people.</div>"]
      style 439 fill:#1d4ed8,stroke:#143697,color:#ffffff
      441["<div style='font-weight: bold'>Backup store</div><div style='font-size: 70%; margin-top: 0px'>[Container: restic, append-only]</div><div style='font-size: 80%; margin-top:10px'>Accepts new copies, and lets<br />no sender delete old ones.</div>"]
      style 441 fill:#1d4ed8,stroke:#143697,color:#ffffff
    end

    subgraph 445 ["Desk of an administrator"]
      style 445 fill:#ffffff,stroke:#444444,color:#162436

      446["<div style='font-weight: bold'>Administrator workstation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>A Linux computer with an<br />identity in its TPM. Runs a<br />SPIRE agent and Tetragon.</div>"]
      style 446 fill:#475569,stroke:#313b49,color:#ffffff
    end

    subgraph 451 ["Out-of-band island"]
      style 451 fill:#ffffff,stroke:#444444,color:#162436

      452["<div style='font-weight: bold'>Out-of-band tunnel</div><div style='font-size: 70%; margin-top: 0px'>[Container: WireGuard]</div><div style='font-size: 80%; margin-top:10px'>Lets listed computers in, and<br />is invisible to others.<br />Depends on no other part.</div>"]
      style 452 fill:#1d4ed8,stroke:#143697,color:#ffffff
      454["<div style='font-weight: bold'>Out-of-band consoles</div><div style='font-size: 70%; margin-top: 0px'>[Container: Apache Guacamole]</div><div style='font-size: 80%; margin-top:10px'>Opens and records consoles<br />when the normal road is down.<br />Stores no password of a<br />console.</div>"]
      style 454 fill:#1d4ed8,stroke:#143697,color:#ffffff
    end

    337-. "<div>Signs its own administrators<br />in with</div><div style='font-size: 70%'>[OIDC]</div>" .->343
    343-. "<div>Checks administrators against</div><div style='font-size: 70%'>[LDAPS]</div>" .->347
    357-. "<div>Reads device credentials at<br />run time from</div><div style='font-size: 70%'>[HTTPS]</div>" .->354
    360-. "<div>Manages the clients of AI<br />agents in</div><div style='font-size: 70%'>[HTTPS]</div>" .->337
    360-. "<div>Prepares and closes, but<br />cannot open, accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->347
    365-. "<div>Reads who belongs to whom<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->360
    357-. "<div>Notifies, when intent changes</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->370
    365-. "<div>Reads approved<br />reauthorisations from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->375
    370-. "<div>Opens a pull request in</div><div style='font-size: 70%'>[HTTPS]</div>" .->375
    373-. "<div>Reads requirements and<br />exceptions from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->375
    375-. "<div>Hands proposed changes to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->384
    384-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->386
    384-. "<div>Tests rendered configuration<br />with</div><div style='font-size: 70%'>[API]</div>" .->388
    375-. "<div>Hands approved versions to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->391
    391-. "<div>Stores signed artefacts in</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->380
    394-. "<div>Asks for signatures from</div><div style='font-size: 70%'>[HTTPS]</div>" .->354
    391-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->394
    398-. "<div>Gets short-lived credentials<br />from</div><div style='font-size: 70%'>[HTTPS]</div>" .->354
    375-. "<div>Hands approved versions to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->398
    398-. "<div>Fetches and verifies signed<br />versions from</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->380
    398-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->402
    398-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->406
    406-. "<div>Creates the machine and<br />places the certificate of</div><div style='font-size: 70%'>[Cloud or hypervisor API]</div>" .->410
    409-. "<div>Writes metadata for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->415
    410-. "<div>Passes accepted events to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->415
    365-. "<div>Reads the state of alerts<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->418
    373-. "<div>Reads states from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->418
    415-. "<div>Writes metrics to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->418
    373-. "<div>Reads the results of tests,<br />and settings, from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->422
    415-. "<div>Writes logs and events to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->422
    425-. "<div>Queries, and keeps the state<br />of alerts in</div><div style='font-size: 70%'>[HTTPS]</div>" .->418
    425-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->422
    425-. "<div>Reports alerts to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->428
    430-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->418
    430-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->422
    415-. "<div>Hands security events to</div><div style='font-size: 70%'>[JSON, local file]</div>" .->434
    428-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->436
    434-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->439
    354-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->441
    357-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->441
    375-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->441
    446-. "<div>Proves itself, and gets its<br />identity from</div><div style='font-size: 70%'>[gRPC, TPM]</div>" .->353
    446-. "<div>Sends events to, through<br />private access</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->410
    452-. "<div>Reports every connection to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->410
    454-. "<div>Reports every sign-in and<br />copies recordings to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->410
    452-. "<div>Lets listed computers through<br />to</div><div style='font-size: 70%'>[HTTPS]</div>" .->454

  end
```

<!-- /c4:DeploymentManagement -->

The three groups of runners never share a machine, and each machine is replaced after one job ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)).

- **Test hosts** run code that nobody has approved yet, so they hold no secret.
- **Release hosts** build and sign approved versions, and cannot deploy.
- **Deploy hosts** change one target, and cannot build or sign.

Two things in the picture stand outside the zones. The **computer of an administrator** comes in through private access. The **out-of-band island** has its own line, firewall and clock, because it must work when all else is down.

The management entrance stands in the Edge zone, beside private access. **This is our own reading:** [ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md) names the entrance, and not its place. There it needs no new way into the Platform zone.

## 7.3 Who may talk to whom

Find the zone that *starts* the connection on the left, and the zone that receives it at the top. **An empty cell means refused.** Each entry becomes firewall rules with an owner and a reason.

| From ↓ to → | Edge | Application | Platform | Deployment | Telemetry | Devices, clouds | Internet |
| :-- | :-- | :-- | :-- | :-- | :-- | :-- | :-- |
| **Internet** | Web requests, WireGuard | | | | | | |
| **Out-of-band island** | | | | | Alerts, recordings | Consoles only | One short message over the mobile network |
| **Edge** | | Accepted requests | Sign-in, administrators, policy, certificates, list of suspended identities. Identity of administrators' computers | | Logs, analysts and their phones, events of administrators' computers | | Outbound proxy only, to listed names |
| **Application** | Outbound calls | | Policy, images, certificates, secrets, keys that check user tokens, list of suspended identities | | Logs, metrics | | |
| **Platform** | Listed downloads. Sign-in service and list of people of the organisation | | | | Logs, backups, reading the state of alerts. Reading events and states for the gap console | Drift checks, read only | |
| **Deployment** | Listed downloads | | Jobs, credentials, artefacts, certificates | | Logs | Deploy runners only | |
| **Telemetry** | Alert messages out, wake-up calls for iPhones | | | | | | |
| **Devices, clouds** | Listed downloads, for the firewalls only | | Client admission (RADIUS) | | Logs, alerts of Suricata, mirrored traffic | | |

The island has no column, because no zone may open a connection to it. Named people reach it over a line of its own. Its consoles are the management ports of hosts, firewalls and switches, and not the networks of the zones.

Three things to notice:

1. The column "Application" has one entry. Nothing else opens a connection to where most software runs.
2. The column "Deployment" is empty. Runners ask for work, and nobody can call them.
3. The row "Telemetry" has one entry. A stolen log server cannot attack the rest. This also means that it cannot fetch a certificate: it gets one when its machine is created ([ADR-0024](../adr/0024-put-envoy-on-the-telemetry-road.md)).

An administrator who needs a management page goes through private access and the management entrance in the Edge zone. Both the person and the computer must prove themselves ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md), [ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)). There is no shortcut from an office network.

## 7.4 Smaller environments

| Size | Suggestion | What you give up |
| :-- | :-- | :-- |
| One team, few services | One cluster with a separate set of nodes for each zone. Telemetry stays outside it | One cluster administrator can cross every border |
| Several teams | The reference environment | – |
| Several sites or clouds | One Application zone per site, and one shared Platform zone | Sites depend on the connection for changes, not for enforcement |

The suggestions are our own assessment.

## 7.5 Build order

Do not build everything at once. Each phase is useful alone, and prepares the next.

![What each build phase adds](../assets/diagrams/build-phases.svg)

| Phase | Work | Runway | Done when |
| :-- | :-- | :-- | :-- |
| 0. Prepare | Test the doubtful joints. Start the platform from a temporary seed ([ADR-0023](../adr/0023-start-from-a-temporary-seed-and-rebuild-from-it.md)): Kairos hosts, OPNsense between the zones, the outbound proxy with a short list, Cilium with encryption, Flux, Kyverno for host images. Then Forgejo (or GitLab, see [ADR-0020](../adr/0020-allow-gitlab-in-place-of-forgejo.md)), OpenBao for signatures, and the backup store | EN1 to EN3 | KRN-01, KRN-06 to KRN-08, KRN-17, INT-07, INT-08, INT-13, INT-20 to INT-22, NET-07, IDN-05 and TEL-04 pass |
| 1. Close and count | Guacamole as the out-of-band road, SPIRE, and a directory for privileged accounts. Then two Keycloaks and NetBird as the only way to management. Move code to Forgejo and remove secrets from it. Install Nautobot; load sites, prefixes and devices. Golden Config. midPoint last | EN13, EN5, EN14, EN4, EN7, EN15 | IDN-02 to IDN-04, IDN-06, IDN-08, EDG-01, EDG-02, EDG-06 to EDG-14, NET-04, INT-02, INT-05, INT-06 and INT-14 to INT-19 pass |
| 2. See | OpenTelemetry Collector, VictoriaMetrics and VictoriaLogs for central logs, vmalert, Alertmanager and ntfy for alerts, Perses for dashboards, and the gap console. Hubble, Zeek, Suricata and Tetragon in observe mode, and the first known techniques with Atomic Red Team. False credentials | EN6, EN8, first part of EN18 | EDG-15, TEL-02, TEL-03, TEL-05 to TEL-09, TEL-11, KRN-05, KRN-14 and INT-23 pass |
| 3. Prove identity | Proof of the caller on every call, first for services that can change others. User tokens, then OPA where needed. Identity for administrators' workstations | EN9, EN17 | IDN-01, CTL-01 to CTL-05 and CTL-08 pass for the chosen services. IDN-07 and EDG-16 pass |
| 4. Enforce | WAF blocking, default deny between zones and workloads, outbound proxy for all workloads, admission checks for everything that starts, Tetragon and Suricata blocking, SELinux or AppArmor enforcing. Chaos Mesh in the test environment. The suspension controller, and then false services if a trial shows that they help | EN10, EN16, EN12, second part of EN18 | EDG-03 to EDG-05, NET-01 to NET-03, NET-06, NET-08 to NET-10, KRN-02 to KRN-04, KRN-09 to KRN-13, KRN-15, KRN-16, CTL-06, CTL-07, IDN-09, TEL-10, TEL-01, INT-09 and INT-10 pass |
| 5. Automate | Firewall Models, the intent exporter, Batfish | EN11 | INT-01, INT-03, INT-04 and NET-05 pass |

INT-11 and INT-12 pass before the first run of an autonomous attacker.

The [architectural runway](07-runway.md) splits the phases into eighteen enablers, each with four questions that must be answered with "yes". It also lists the [services in order](07-runway.md#services-in-order), and says which questions are asked twice, because alerts come in phase 2. Two actions need no phase: take consoles off the internet, and require a phishing-resistant sign-in for administrators. **Do them now, with what is already there.**

Why does "see" come before "enforce"? A rule that is written without knowing the real traffic stops something that is needed, and people learn to switch controls off.

- Observe at least one full business cycle, including month-end jobs, before enforcing.
- Enforce one namespace or zone at a time, with a tested way back.
- No dates or effort are given, because the target environment is not chosen.

### Add only when needed

| Component | Add it when |
| :-- | :-- |
| OPA | Decisions depend on users or data |
| Batfish | Several supported firewalls or routers are in use |
| Zeek | Someone will act on what it finds |
| Suricata | Someone looks after its patterns, alerts and exceptions. OPNsense works without it |
| Wazuh | Alert rules do not cover the correlation needed |
| ARTEX and Strix, in a closed range | INT-10 passes, and INT-11 and INT-12 were shown before the first run ([ADR-0022](../adr/0022-test-every-layer-continuously-in-three-ways.md)) |
| VictoriaTraces | Applications send traces, and someone uses them |
| Kogito, or another workflow engine | At least three response procedures are practised, and one failed on a missed step or deadline ([ADR-0021](../adr/0021-leave-kogito-out-until-a-response-needs-a-workflow-engine.md)) |
| FreeRADIUS | Offices with wired or wireless clients are in scope |

## 7.6 Where the tests run

The design is tested by attacking it ([why, and how](08-concepts-explained.md#testing-the-layers)). Three environments keep that away from real users. Each is built from the same Git repository, and has its own zones and its own root of trust.

```mermaid
flowchart LR
    G["Git<br/>one description"] --> P["<b>Production</b><br/>real data<br/><br/>Harmless checks only"]
    G --> T["<b>Test</b><br/>no real data<br/><br/>Known techniques,<br/>parts removed"]
    G --> R["<b>Closed range</b><br/>invented data<br/><br/>Autonomous attacker,<br/>and its language model"]
    P ~~~ T ~~~ R
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    class G d
    class P,T k
    class R n
```

| | Production | Test | Closed range |
| :-- | :-- | :-- | :-- |
| Lifetime | Permanent | Permanent | Attack host destroyed after each run |
| Attack tools | None | Atomic Red Team, Chaos Mesh | ARTEX, Strix |
| Way to other environments | None | None | None |
| Way to the internet | Listed names | Listed names | None. A hosted language model is one listed name, and needs an approval |
| Who judges | Telemetry | Telemetry | Telemetry, with planted markers |

A **planted marker** is a harmless file or record with a unique text. If the attacker read it, the log store shows it. If the log store shows nothing, the attacker's claim does not count.

The **stop switch** of the range is its network: a person cuts it and stops the hosts, without asking the tool.
