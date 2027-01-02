---
type: architecture
scope: Architecture
subject: "arc42 section 5: the components of KINETIC, grouped by layer"
artifact: arc42-05-building-block-view
status: draft
owner: "@atterdag"
concepts: [arc42, c4, components]
tags: [architecture, kinetic, arc42]
sources: []
date: 2026-12-24
---

# 5. Building block view

Part of the [arc42 documentation](README.md).

**You learn here:** which parts KINETIC has, one layer at a time. The [layer documents](../layers/README.md) hold the detail: projects, requirements, failures and limits.

## 5.1 The parts by kind

There are many parts, but only five kinds. Knowing the kind tells you most of what you need.

```mermaid
flowchart LR
    T["<b>Sources of truth</b><br/>hold what should be<br/><br/>Nautobot, Git, midPoint"] --> D["<b>Deliverers</b><br/>bring it into force<br/><br/>Flux, Ansible, OpenTofu"]
    D --> E["<b>Enforcers</b><br/>refuse or allow<br/><br/>Envoy, OPA, Cilium,<br/>OPNsense, Suricata,<br/>Kyverno, Tetragon, Kairos,<br/>SELinux or AppArmor"]
    E --> O["<b>Observers</b><br/>record and alert<br/><br/>Zeek, Hubble, Wazuh,<br/>OpenTelemetry Collector,<br/>VictoriaMetrics, VictoriaLogs,<br/>vmalert, Alertmanager,<br/>ntfy, Perses"]
    R["<b>Roots of trust</b><br/>prove who and what is real<br/><br/>SPIRE, OpenBao,<br/>two Keycloaks"] --> E
    classDef k fill:#1D4ED8,stroke:#162436,color:#FFFFFF
    classDef n fill:#475569,stroke:#162436,color:#FFFFFF
    classDef d fill:#162436,stroke:#A5C0FF,color:#FFFFFF
    classDef h fill:#0F766E,stroke:#162436,color:#FFFFFF
    class T,R d
    class D n
    class E k
    class O h
```

A *root of trust* is special: the others check their proofs against it. There are few, and they are protected and watched most. None is trusted by itself ([ADR-0038](../adr/0038-trust-nothing-by-itself-and-act-when-anything-leaves-its-declared-role.md)).

Three parts fit none of the five kinds. The **suspension controller** takes trust away ([below](#who-exists-and-who-is-trusted-now)), the **gap console** compares the design with what runs ([below](#what-is-missing)), and the **out-of-band road** repairs the others when they are down ([below](#the-out-of-band-road)).

The test tools stand outside this picture. They attack a copy of the design, and are never part of the running one ([ADR-0022](../adr/0022-test-every-layer-continuously-in-three-ways.md)).

## 5.2 Layer by layer

In these diagrams blue is a part of KINETIC, dark blue is a person or a source of truth, green is our own code, and grey is outside KINETIC. The dashed frames are the layers.

### Edge

The entrance and the way out. Users arrive at the edge gateway, and sign in with the everyday identity provider. Administrators use private access, a separate path that is invisible to others. Calls to the outside leave through the outbound proxy.

<!-- c4:EdgeLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    1["<div style='font-weight: bold'>User</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Uses the protected<br />applications.</div>"]
    style 1 fill:#162436,stroke:#0f1925,color:#ffffff
    7["<div style='font-weight: bold'>Network devices</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Switches, routers and other<br />firewalls that KINETIC<br />configures.</div>"]
    style 7 fill:#475569,stroke:#313b49,color:#ffffff
    9["<div style='font-weight: bold'>External services</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Named destinations that<br />workloads may reach.</div>"]
    style 9 fill:#475569,stroke:#313b49,color:#ffffff
    10["<div style='font-weight: bold'>Sign-in service of the organisation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Holds the everyday accounts<br />of people.</div>"]
    style 10 fill:#475569,stroke:#313b49,color:#ffffff
    12["<div style='font-weight: bold'>Administrator workstation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>A Linux computer with an<br />identity in its TPM. Runs a<br />SPIRE agent and Tetragon.</div>"]
    style 12 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        14["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
        style 14 fill:#1d4ed8,stroke:#143697,color:#ffffff
        15["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
        style 15 fill:#1d4ed8,stroke:#143697,color:#ffffff
        16["<div style='font-weight: bold'>Management entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets a person through to a<br />management interface only<br />together with a listed<br />device.</div>"]
        style 16 fill:#1d4ed8,stroke:#143697,color:#ffffff
        19["<div style='font-weight: bold'>Private access</div><div style='font-size: 70%; margin-top: 0px'>[Container: NetBird]</div><div style='font-size: 80%; margin-top:10px'>The only daily path towards<br />management interfaces.</div>"]
        style 19 fill:#1d4ed8,stroke:#143697,color:#ffffff
        20["<div style='font-weight: bold'>Outbound proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets each workload reach its<br />own named destinations only.</div>"]
        style 20 fill:#1d4ed8,stroke:#143697,color:#ffffff
        21["<div style='font-weight: bold'>Network access control</div><div style='font-size: 70%; margin-top: 0px'>[Container: FreeRADIUS]</div><div style='font-size: 80%; margin-top:10px'>Admits wired and wireless<br />clients.</div>"]
        style 21 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["3. Control"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        29["<div style='font-weight: bold'>Service proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Mutual TLS, tokens and<br />decisions, where a call<br />crosses a cluster border.</div>"]
        style 29 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    29-. "<div>Sends outbound calls through</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->20
    20-. "<div>Forwards allowed traffic to</div><div style='font-size: 70%'>[HTTPS]</div>" .->9
    21-. "<div>Admits clients on</div><div style='font-size: 70%'>[RADIUS]</div>" .->7
    19-. "<div>Verifies who joins with</div><div style='font-size: 70%'>[OIDC]</div>" .->15
    19-. "<div>Carries administrators to</div><div style='font-size: 70%'>[WireGuard]</div>" .->16
    15-. "<div>Reaches the sign-in service<br />of the organisation through</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    1-. "<div>Uses applications through</div><div style='font-size: 70%'>[HTTPS]</div>" .->14
    12-. "<div>Connects through</div><div style='font-size: 70%'>[WireGuard]</div>" .->19
    12-. "<div>Shows its certificate and the<br />person's sign-in to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->16
    20-. "<div>Forwards sign-ins and changes<br />of accounts to</div><div style='font-size: 70%'>[HTTPS]</div>" .->10
    14-. "<div>Passes sign-ins to</div><div style='font-size: 70%'>[OIDC]</div>" .->15
    14-. "<div>Forwards accepted requests to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->29

  end
```

<!-- /c4:EdgeLayer -->

The gateway and the outbound proxy are the same product, but run apart, with separate rules and identities. More: [Edge](../layers/edge.md).

#### The privileged road

An administrator needs two chains of proof ([ADR-0030](../adr/0030-separate-everyday-privileged-and-root-access-into-three-trust-chains.md)). The everyday sign-in lets the computer join the private network, and opens nothing there. The **management entrance** then asks for a sign-in at the **privileged identity provider**, with a separate account and a hardware key, and for the certificate of a listed computer ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)).

<!-- c4:PrivilegedAccess -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    2["<div style='font-weight: bold'>Engineer</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Proposes changes to policy,<br />network intent and code.</div>"]
    style 2 fill:#162436,stroke:#0f1925,color:#ffffff
    3["<div style='font-weight: bold'>Approver</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Reviews and approves changes.<br />Not the person who proposed<br />them.</div>"]
    style 3 fill:#162436,stroke:#0f1925,color:#ffffff
    12["<div style='font-weight: bold'>Administrator workstation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>A Linux computer with an<br />identity in its TPM. Runs a<br />SPIRE agent and Tetragon.</div>"]
    style 12 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        16["<div style='font-weight: bold'>Management entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets a person through to a<br />management interface only<br />together with a listed<br />device.</div>"]
        style 16 fill:#1d4ed8,stroke:#143697,color:#ffffff
        17["<div style='font-weight: bold'>Privileged identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak, second installation]</div><div style='font-size: 80%; margin-top:10px'>Signs administrators in with<br />hardware keys. Shares nothing<br />with the everyday one.</div>"]
        style 17 fill:#1d4ed8,stroke:#143697,color:#ffffff
        18["<div style='font-weight: bold'>Privileged directory</div><div style='font-size: 70%; margin-top: 0px'>[Container: LDAP, product not chosen]</div><div style='font-size: 80%; margin-top:10px'>Holds the separate accounts<br />of administrators.</div>"]
        style 18 fill:#1d4ed8,stroke:#143697,color:#ffffff
        19["<div style='font-weight: bold'>Private access</div><div style='font-size: 70%; margin-top: 0px'>[Container: NetBird]</div><div style='font-size: 80%; margin-top:10px'>The only daily path towards<br />management interfaces.</div>"]
        style 19 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["2. Identity"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        27["<div style='font-weight: bold'>SPIRE device server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Issues identities to listed<br />workstations, in a trust<br />domain that no workload<br />accepts.</div>"]
        style 27 fill:#1d4ed8,stroke:#143697,color:#ffffff
        28["<div style='font-weight: bold'>Secrets store</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Holds secrets that an<br />identity cannot replace, and<br />signs images.</div>"]
        style 28 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["3. Control"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        36["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
        style 36 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["6. Telemetry"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        55["<div style='font-weight: bold'>Dashboards</div><div style='font-size: 70%; margin-top: 0px'>[Container: Perses]</div><div style='font-size: 80%; margin-top:10px'>Reads both stores and draws<br />dashboards. Raises no alerts.</div>"]
        style 55 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group5 ["7. Intent"]
        style group5 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        62[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
        style 62 fill:#162436,stroke:#0f1925,color:#ffffff
        67["<div style='font-weight: bold'>Gap console</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, own code]</div><div style='font-size: 80%; margin-top:10px'>Compares the requirements<br />with what runs, and shows<br />every gap. Only reads.</div>"]
        style 67 fill:#0f766e,stroke:#0a524d,color:#ffffff
        68[("<div style='font-weight: bold'>Identity governance</div><div style='font-size: 70%; margin-top: 0px'>[Container: midPoint]</div><div style='font-size: 80%; margin-top:10px'>Owns the identities of people<br />and AI agents, their roles,<br />owners and end dates.</div>")]
        style 68 fill:#162436,stroke:#0f1925,color:#ffffff
        69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
        style 69 fill:#162436,stroke:#0f1925,color:#ffffff
      end

    end

    19-. "<div>Carries administrators to</div><div style='font-size: 70%'>[WireGuard]</div>" .->16
    16-. "<div>Asks about person, device and<br />suspension</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    16-. "<div>Passes sign-ins to, and gets<br />keys that check tokens from</div><div style='font-size: 70%'>[OIDC]</div>" .->17
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->62
    16-. "<div>Lets engineers and approvers<br />through to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->69
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->68
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->28
    16-. "<div>Lets analysts through to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->55
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->67
    17-. "<div>Checks administrators against</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    68-. "<div>Prepares and closes, but<br />cannot open, accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    67-. "<div>Reads requirements and<br />exceptions from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->69
    2-. "<div>Works at</div><div style='font-size: 70%'>[Hardware key]</div>" .->12
    12-. "<div>Connects through</div><div style='font-size: 70%'>[WireGuard]</div>" .->19
    12-. "<div>Shows its certificate and the<br />person's sign-in to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->16
    12-. "<div>Proves itself, and gets its<br />identity from</div><div style='font-size: 70%'>[gRPC, TPM]</div>" .->27
    3-. "<div>Switches on privileged<br />accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->18

  end
```

<!-- /c4:PrivilegedAccess -->

The two identity providers are two installations of Keycloak that share nothing. Only the management entrance can reach the interfaces behind it.

**Not decided yet:** how the policy engine learns which devices Nautobot lists.

#### The out-of-band road

It is for the day when the parts above are down ([ADR-0034](../adr/0034-reach-consoles-out-of-band-with-guacamole-when-identity-services-are-down.md)). It has its own line, accounts and clock, and opens consoles only. Each touch raises an alert over two roads: through Telemetry, and by itself over the mobile network.

<!-- c4:OutOfBand -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    4["<div style='font-weight: bold'>Security analyst</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Receives alerts and leads the<br />response.</div>"]
    style 4 fill:#162436,stroke:#0f1925,color:#ffffff
    5["<div style='font-weight: bold'>Named repairer</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>One of two to five people who<br />may use the out-of-band road.</div>"]
    style 5 fill:#162436,stroke:#0f1925,color:#ffffff
    7["<div style='font-weight: bold'>Network devices</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Switches, routers and other<br />firewalls that KINETIC<br />configures.</div>"]
    style 7 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        22["<div style='font-weight: bold'>Out-of-band tunnel</div><div style='font-size: 70%; margin-top: 0px'>[Container: WireGuard]</div><div style='font-size: 80%; margin-top:10px'>Lets listed computers in, and<br />is invisible to others.<br />Depends on no other part.</div>"]
        style 22 fill:#1d4ed8,stroke:#143697,color:#ffffff
        23["<div style='font-weight: bold'>Out-of-band consoles</div><div style='font-size: 70%; margin-top: 0px'>[Container: Apache Guacamole]</div><div style='font-size: 80%; margin-top:10px'>Opens and records consoles<br />when the normal road is down.<br />Stores no password of a<br />console.</div>"]
        style 23 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["4. Network"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        38["<div style='font-weight: bold'>Zone firewall</div><div style='font-size: 70%; margin-top: 0px'>[Container: OPNsense]</div><div style='font-size: 80%; margin-top:10px'>Refuses every connection<br />between zones that is not<br />listed.</div>"]
        style 38 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["5. Kernel"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        44["<div style='font-weight: bold'>Host image</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kairos, SELinux or AppArmor]</div><div style='font-size: 80%; margin-top:10px'>Immutable operating system of<br />virtual machines and cluster<br />nodes. Replaced, not changed.<br />Limits every program.</div>"]
        style 44 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["6. Telemetry"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        49["<div style='font-weight: bold'>Telemetry entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Accepts listed senders only,<br />and records refusals.</div>"]
        style 49 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    22-. "<div>Lets listed computers through<br />to</div><div style='font-size: 70%'>[HTTPS]</div>" .->23
    23-. "<div>Opens the console of</div><div style='font-size: 70%'>[Serial or management port]</div>" .->38
    23-. "<div>Opens the console of</div><div style='font-size: 70%'>[Serial or management port]</div>" .->44
    23-. "<div>Opens the console of</div><div style='font-size: 70%'>[Serial or management port]</div>" .->7
    22-. "<div>Reports every connection to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    23-. "<div>Reports every sign-in and<br />copies recordings to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    5-. "<div>Connects through</div><div style='font-size: 70%'>[WireGuard, own line]</div>" .->22
    5-. "<div>Repairs through</div><div style='font-size: 70%'>[Password and one-time code]</div>" .->23
    23-. "<div>Warns by itself, on every<br />touch</div><div style='font-size: 70%'>[Mobile network]</div>" .->4

  end
```

<!-- /c4:OutOfBand -->

### Identity

Who is who among programs. Follow the arrows from the top: each proxy asks the SPIRE agent on its own machine, the agent asks the server of its cluster, and that server is certified by the root. The application uses its identity to read its own secrets.

<!-- c4:IdentityLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff
    12["<div style='font-weight: bold'>Administrator workstation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>A Linux computer with an<br />identity in its TPM. Runs a<br />SPIRE agent and Tetragon.</div>"]
    style 12 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        14["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
        style 14 fill:#1d4ed8,stroke:#143697,color:#ffffff
        20["<div style='font-weight: bold'>Outbound proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets each workload reach its<br />own named destinations only.</div>"]
        style 20 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["2. Identity"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        24["<div style='font-weight: bold'>SPIRE root server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Holds the root of trust and<br />certifies one server per<br />cluster.</div>"]
        style 24 fill:#1d4ed8,stroke:#143697,color:#ffffff
        25["<div style='font-weight: bold'>SPIRE cluster server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE, Controller Manager]</div><div style='font-size: 80%; margin-top:10px'>Issues short-lived identities<br />in its own cluster.</div>"]
        style 25 fill:#1d4ed8,stroke:#143697,color:#ffffff
        26["<div style='font-weight: bold'>SPIRE agent</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Proves node and workload, and<br />delivers identities locally.</div>"]
        style 26 fill:#1d4ed8,stroke:#143697,color:#ffffff
        27["<div style='font-weight: bold'>SPIRE device server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Issues identities to listed<br />workstations, in a trust<br />domain that no workload<br />accepts.</div>"]
        style 27 fill:#1d4ed8,stroke:#143697,color:#ffffff
        28["<div style='font-weight: bold'>Secrets store</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Holds secrets that an<br />identity cannot replace, and<br />signs images.</div>"]
        style 28 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["3. Control"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        29["<div style='font-weight: bold'>Service proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Mutual TLS, tokens and<br />decisions, where a call<br />crosses a cluster border.</div>"]
        style 29 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["5. Kernel"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        41["<div style='font-weight: bold'>Release signing</div><div style='font-size: 70%; margin-top: 0px'>[Container: cosign, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Asks for a signature, and<br />records contents and origin<br />of a release.</div>"]
        style 41 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group5 ["6. Telemetry"]
        style group5 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        48["<div style='font-weight: bold'>Telemetry sender</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Proves to the Telemetry zone<br />which node is calling.</div>"]
        style 48 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group6 ["7. Intent"]
        style group6 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        62[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
        style 62 fill:#162436,stroke:#0f1925,color:#ffffff
        73["<div style='font-weight: bold'>Deploy runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Apply approved versions, each<br />to one target. Cannot build<br />or sign.</div>"]
        style 73 fill:#1d4ed8,stroke:#143697,color:#ffffff
        77["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 77 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    48-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    6-. "<div>Read their own secrets from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    6-. "<div>Get tokens for a call, and<br />the keys that check one, from</div><div style='font-size: 70%'>[Workload API, Unix socket]</div>" .->26
    26-. "<div>Attests to and gets<br />identities from</div><div style='font-size: 70%'>[gRPC]</div>" .->25
    25-. "<div>Gets its signing certificate<br />from</div><div style='font-size: 70%'>[gRPC]</div>" .->24
    41-. "<div>Asks for signatures from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    73-. "<div>Gets short-lived credentials<br />from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    62-. "<div>Reads device credentials at<br />run time from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    77-. "<div>Applies workload<br />registrations to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->25
    12-. "<div>Proves itself, and gets its<br />identity from</div><div style='font-size: 70%'>[gRPC, TPM]</div>" .->27
    29-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    14-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    20-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26

  end
```

<!-- /c4:IdentityLayer -->

OpenBao is for what a certificate cannot replace: passwords of older systems, short-lived credentials for deployment jobs, and the key that signs images.

Computers of administrators get their identity from a server of their own, because they have a trust domain of their own ([ADR-0032](../adr/0032-give-end-user-devices-their-own-identity-starting-with-linux-administrator-workstations.md)). No workload accepts an identity from it. More: [Identity](../layers/identity.md).

### Control

What a service may do. **The called service decides** ([ADR-0039](../adr/0039-let-the-called-service-check-the-identity-of-its-caller.md)). The caller shows a proof from SPIRE, and the service checks it, inside a cluster too. Below that stands the **service mesh**, which is Cilium. It lets only listed callers connect, and is the fallback, not the decision.

The **service proxy** makes the check for a service that is called from another cluster, or that cannot check by itself. The policy engine is asked when users or data matter. It also knows who is suspended, so a suspension counts at the next request ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)).

<!-- c4:ControlLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        14["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
        style 14 fill:#1d4ed8,stroke:#143697,color:#ffffff
        15["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
        style 15 fill:#1d4ed8,stroke:#143697,color:#ffffff
        20["<div style='font-weight: bold'>Outbound proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets each workload reach its<br />own named destinations only.</div>"]
        style 20 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["2. Identity"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        26["<div style='font-weight: bold'>SPIRE agent</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Proves node and workload, and<br />delivers identities locally.</div>"]
        style 26 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["3. Control"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        29["<div style='font-weight: bold'>Service proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Mutual TLS, tokens and<br />decisions, where a call<br />crosses a cluster border.</div>"]
        style 29 fill:#1d4ed8,stroke:#143697,color:#ffffff
        35["<div style='font-weight: bold'>Service mesh</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, Envoy]</div><div style='font-size: 80%; margin-top:10px'>The fallback: lets only<br />listed callers connect inside<br />a cluster. The called service<br />checks the proof.</div>"]
        style 35 fill:#1d4ed8,stroke:#143697,color:#ffffff
        36["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
        style 36 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["6. Telemetry"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        60["<div style='font-weight: bold'>Suspension controller</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Reads alerts, and signs the<br />list of suspended identities.<br />Can only take trust away.</div>"]
        style 60 fill:#0f766e,stroke:#0a524d,color:#ffffff
      end

      subgraph group5 ["7. Intent"]
        style group5 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        77["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 77 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    6-. "<div>Get tokens for a call, and<br />the keys that check one, from</div><div style='font-size: 70%'>[Workload API, Unix socket]</div>" .->26
    6-. "<div>Ask about users, data and<br />suspensions</div><div style='font-size: 70%'>[HTTP, local]</div>" .->36
    35-. "<div>Passes allowed calls to</div><div style='font-size: 70%'>[HTTP]</div>" .->6
    29-. "<div>Sends outbound calls through</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->20
    77-. "<div>Applies routes and WAF rules<br />to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->14
    77-. "<div>Applies the service allowlist<br />to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->29
    77-. "<div>Applies HTTP rules to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->35
    77-. "<div>Applies allowed destinations<br />to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->20
    77-. "<div>Applies request policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->36
    6-. "<div>Call the outside through</div><div style='font-size: 70%'>[HTTP, local]</div>" .->29
    6-. "<div>Call services in the same<br />cluster through</div><div style='font-size: 70%'>[HTTP]</div>" .->35
    14-. "<div>Passes sign-ins to</div><div style='font-size: 70%'>[OIDC]</div>" .->15
    14-. "<div>Asks whether an identity is<br />suspended</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    36-. "<div>Fetches the signed list of<br />suspended identities from</div><div style='font-size: 70%'>[HTTPS]</div>" .->60
    14-. "<div>Forwards accepted requests to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->29
    29-. "<div>Asks for a decision from</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    29-. "<div>Passes allowed requests to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->6
    29-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    14-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    20-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    29-. "<div>Gets the keys that check user<br />tokens from</div><div style='font-size: 70%'>[HTTPS]</div>" .->15

  end
```

<!-- /c4:ControlLayer -->

All of this runs on the same machine as the application, so no central system must answer for each request. The list of suspended identities is fetched every few seconds, and the last one is kept. Why Cilium is the mesh: [ADR-0017](../adr/0017-use-cilium-service-mesh-between-services.md). More: [Control](../layers/control.md).

### Network

Who can reach whom. Cilium does this inside a cluster, and OPNsense between zones. Suricata runs on OPNsense, and looks for known attacks in chosen traffic ([the idea](08-concepts-explained.md#detecting-and-preventing-known-attacks)). The service mesh in the Control layer is the same product, so a flaw in Cilium touches both layers.

<!-- c4:NetworkLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff
    7["<div style='font-weight: bold'>Network devices</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Switches, routers and other<br />firewalls that KINETIC<br />configures.</div>"]
    style 7 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        21["<div style='font-weight: bold'>Network access control</div><div style='font-size: 70%; margin-top: 0px'>[Container: FreeRADIUS]</div><div style='font-size: 80%; margin-top:10px'>Admits wired and wireless<br />clients.</div>"]
        style 21 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["3. Control"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        35["<div style='font-weight: bold'>Service mesh</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, Envoy]</div><div style='font-size: 80%; margin-top:10px'>The fallback: lets only<br />listed callers connect inside<br />a cluster. The called service<br />checks the proof.</div>"]
        style 35 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["4. Network"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        37["<div style='font-weight: bold'>Cluster network</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Default deny at L3/L4, and<br />encryption between nodes.</div>"]
        style 37 fill:#1d4ed8,stroke:#143697,color:#ffffff
        38["<div style='font-weight: bold'>Zone firewall</div><div style='font-size: 70%; margin-top: 0px'>[Container: OPNsense]</div><div style='font-size: 80%; margin-top:10px'>Refuses every connection<br />between zones that is not<br />listed.</div>"]
        style 38 fill:#1d4ed8,stroke:#143697,color:#ffffff
        39["<div style='font-weight: bold'>Attack detection</div><div style='font-size: 70%; margin-top: 0px'>[Container: Suricata, on the firewall]</div><div style='font-size: 80%; margin-top:10px'>Compares chosen traffic at<br />the zone borders with known<br />attack patterns.</div>"]
        style 39 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["6. Telemetry"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        45["<div style='font-weight: bold'>Network sensor</div><div style='font-size: 70%; margin-top: 0px'>[Container: Zeek]</div><div style='font-size: 80%; margin-top:10px'>Records metadata at zone<br />boundaries.</div>"]
        style 45 fill:#1d4ed8,stroke:#143697,color:#ffffff
        46["<div style='font-weight: bold'>Flow observer</div><div style='font-size: 70%; margin-top: 0px'>[Container: Hubble]</div><div style='font-size: 80%; margin-top:10px'>Records flows between<br />workloads.</div>"]
        style 46 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group5 ["7. Intent"]
        style group5 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        75["<div style='font-weight: bold'>Host and device deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Ansible]</div><div style='font-size: 80%; margin-top:10px'>Applies configuration to<br />devices, and to hosts without<br />Kairos.</div>"]
        style 75 fill:#1d4ed8,stroke:#143697,color:#ffffff
        77["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 77 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    37-. "<div>Limits connections of</div><div style='font-size: 70%'>[eBPF]</div>" .->6
    37-. "<div>Hands calls with HTTP rules<br />to</div><div style='font-size: 70%'>[eBPF]</div>" .->35
    35-. "<div>Passes allowed calls to</div><div style='font-size: 70%'>[HTTP]</div>" .->6
    21-. "<div>Admits clients on</div><div style='font-size: 70%'>[RADIUS]</div>" .->7
    38-. "<div>Sends chosen traffic through</div><div style='font-size: 70%'>[Divert socket, local]</div>" .->39
    75-. "<div>Configures</div><div style='font-size: 70%'>[SSH, NETCONF]</div>" .->7
    75-. "<div>Configures, and compares<br />daily</div><div style='font-size: 70%'>[HTTPS]</div>" .->38
    75-. "<div>Applies attack patterns and<br />exceptions to</div><div style='font-size: 70%'>[HTTPS]</div>" .->39
    77-. "<div>Applies network policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->37
    77-. "<div>Applies HTTP rules to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->35
    46-. "<div>Reads flows from</div><div style='font-size: 70%'>[gRPC]</div>" .->37
    6-. "<div>Call services in the same<br />cluster through</div><div style='font-size: 70%'>[HTTP]</div>" .->35
    45-. "<div>Receives mirrored traffic<br />from</div><div style='font-size: 70%'>[Port mirror]</div>" .->7

  end
```

<!-- /c4:NetworkLayer -->

They get their rules by different roads: Flux for Cilium, Ansible for the firewall. One mistake does not open both. More: [Network](../layers/network.md).

### Kernel

What may run. The checks come in four moments: before a change is approved, when it is built and signed, before it starts, and while it runs. The machine that signs has never run a proposed change ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)).

<!-- c4:KernelLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["2. Identity"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        28["<div style='font-weight: bold'>Secrets store</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Holds secrets that an<br />identity cannot replace, and<br />signs images.</div>"]
        style 28 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["5. Kernel"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        40["<div style='font-weight: bold'>Build checks</div><div style='font-size: 70%; margin-top: 0px'>[Container: Gitleaks, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Find secrets and<br />vulnerabilities in a proposed<br />change.</div>"]
        style 40 fill:#1d4ed8,stroke:#143697,color:#ffffff
        41["<div style='font-weight: bold'>Release signing</div><div style='font-size: 70%; margin-top: 0px'>[Container: cosign, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Asks for a signature, and<br />records contents and origin<br />of a release.</div>"]
        style 41 fill:#1d4ed8,stroke:#143697,color:#ffffff
        42["<div style='font-weight: bold'>Admission control</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kyverno]</div><div style='font-size: 80%; margin-top:10px'>Refuses unsigned images and<br />unsafe settings.</div>"]
        style 42 fill:#1d4ed8,stroke:#143697,color:#ffffff
        43["<div style='font-weight: bold'>Runtime enforcement</div><div style='font-size: 70%; margin-top: 0px'>[Container: Tetragon, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Watches and blocks processes,<br />files and connections.</div>"]
        style 43 fill:#1d4ed8,stroke:#143697,color:#ffffff
        44["<div style='font-weight: bold'>Host image</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kairos, SELinux or AppArmor]</div><div style='font-size: 80%; margin-top:10px'>Immutable operating system of<br />virtual machines and cluster<br />nodes. Replaced, not changed.<br />Limits every program.</div>"]
        style 44 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["7. Intent"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        70["<div style='font-weight: bold'>Artefact registry</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo packages]</div><div style='font-size: 80%; margin-top:10px'>Holds signed images and<br />policy bundles.</div>"]
        style 70 fill:#1d4ed8,stroke:#143697,color:#ffffff
        71["<div style='font-weight: bold'>Test runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Check proposed changes. Hold<br />no secret, and cannot sign or<br />deploy.</div>"]
        style 71 fill:#1d4ed8,stroke:#143697,color:#ffffff
        72["<div style='font-weight: bold'>Release runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Build approved versions and<br />have them signed. Cannot<br />deploy.</div>"]
        style 72 fill:#1d4ed8,stroke:#143697,color:#ffffff
        76["<div style='font-weight: bold'>Cloud deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTofu]</div><div style='font-size: 80%; margin-top:10px'>Applies cloud networks,<br />security groups and virtual<br />machines.</div>"]
        style 76 fill:#1d4ed8,stroke:#143697,color:#ffffff
        77["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 77 fill:#1d4ed8,stroke:#143697,color:#ffffff
        78["<div style='font-weight: bold'>Temporary seed</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo, Forgejo Runner, OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Builds and signs the first<br />images outside the zones, and<br />is then destroyed.</div>"]
        style 78 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    43-. "<div>Watches and blocks processes<br />in</div><div style='font-size: 70%'>[eBPF]</div>" .->6
    42-. "<div>Admits or refuses</div><div style='font-size: 70%'>[Admission webhook]</div>" .->6
    44-. "<div>Runs and limits</div><div style='font-size: 70%'>[Linux, SELinux or AppArmor]</div>" .->6
    71-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->40
    72-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->41
    41-. "<div>Asks for signatures from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    72-. "<div>Stores signed artefacts in</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    72-. "<div>Builds</div><div style='font-size: 70%'>[OCI image]</div>" .->44
    76-. "<div>Creates virtual machines from</div><div style='font-size: 70%'>[Cloud or hypervisor API]</div>" .->44
    77-. "<div>Pulls and verifies signed<br />policy from</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    77-. "<div>Applies runtime policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->43
    77-. "<div>Applies admission policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->42
    77-. "<div>Upgrades cluster nodes to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->44
    78-. "<div>Builds and signs the first<br />version of</div><div style='font-size: 70%'>[OCI image]</div>" .->44

  end
```

<!-- /c4:KernelLayer -->

Read it as a timeline: build checks, release signing, admission control, runtime enforcement. The host image is the floor under all of them. It also brings SELinux or AppArmor, which keep every program within fixed limits ([ADR-0026](../adr/0026-confine-programs-with-selinux-or-apparmor.md)). More: [Kernel](../layers/kernel.md).

### Telemetry

What happened, and a way back. Everything flows towards one person at the bottom.

<!-- c4:TelemetryLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    4["<div style='font-weight: bold'>Security analyst</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Receives alerts and leads the<br />response.</div>"]
    style 4 fill:#162436,stroke:#0f1925,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        14["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
        style 14 fill:#1d4ed8,stroke:#143697,color:#ffffff
        15["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
        style 15 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["2. Identity"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        28["<div style='font-weight: bold'>Secrets store</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Holds secrets that an<br />identity cannot replace, and<br />signs images.</div>"]
        style 28 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["3. Control"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        29["<div style='font-weight: bold'>Service proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Mutual TLS, tokens and<br />decisions, where a call<br />crosses a cluster border.</div>"]
        style 29 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["4. Network"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        37["<div style='font-weight: bold'>Cluster network</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Default deny at L3/L4, and<br />encryption between nodes.</div>"]
        style 37 fill:#1d4ed8,stroke:#143697,color:#ffffff
        38["<div style='font-weight: bold'>Zone firewall</div><div style='font-size: 70%; margin-top: 0px'>[Container: OPNsense]</div><div style='font-size: 80%; margin-top:10px'>Refuses every connection<br />between zones that is not<br />listed.</div>"]
        style 38 fill:#1d4ed8,stroke:#143697,color:#ffffff
        39["<div style='font-weight: bold'>Attack detection</div><div style='font-size: 70%; margin-top: 0px'>[Container: Suricata, on the firewall]</div><div style='font-size: 80%; margin-top:10px'>Compares chosen traffic at<br />the zone borders with known<br />attack patterns.</div>"]
        style 39 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group5 ["5. Kernel"]
        style group5 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        43["<div style='font-weight: bold'>Runtime enforcement</div><div style='font-size: 70%; margin-top: 0px'>[Container: Tetragon, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Watches and blocks processes,<br />files and connections.</div>"]
        style 43 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group6 ["6. Telemetry"]
        style group6 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        45["<div style='font-weight: bold'>Network sensor</div><div style='font-size: 70%; margin-top: 0px'>[Container: Zeek]</div><div style='font-size: 80%; margin-top:10px'>Records metadata at zone<br />boundaries.</div>"]
        style 45 fill:#1d4ed8,stroke:#143697,color:#ffffff
        46["<div style='font-weight: bold'>Flow observer</div><div style='font-size: 70%; margin-top: 0px'>[Container: Hubble]</div><div style='font-size: 80%; margin-top:10px'>Records flows between<br />workloads.</div>"]
        style 46 fill:#1d4ed8,stroke:#143697,color:#ffffff
        47["<div style='font-weight: bold'>Telemetry collector</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Reads logs and metrics on<br />every node, removes secrets<br />and sends the rest on.</div>"]
        style 47 fill:#1d4ed8,stroke:#143697,color:#ffffff
        48["<div style='font-weight: bold'>Telemetry sender</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Proves to the Telemetry zone<br />which node is calling.</div>"]
        style 48 fill:#1d4ed8,stroke:#143697,color:#ffffff
        49["<div style='font-weight: bold'>Telemetry entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Accepts listed senders only,<br />and records refusals.</div>"]
        style 49 fill:#1d4ed8,stroke:#143697,color:#ffffff
        50["<div style='font-weight: bold'>Telemetry gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Receives accepted events, and<br />passes them on to the stores.</div>"]
        style 50 fill:#1d4ed8,stroke:#143697,color:#ffffff
        51["<div style='font-weight: bold'>Metrics store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaMetrics]</div><div style='font-size: 80%; margin-top:10px'>Keeps numbers over time.</div>"]
        style 51 fill:#1d4ed8,stroke:#143697,color:#ffffff
        52["<div style='font-weight: bold'>Log store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaLogs]</div><div style='font-size: 80%; margin-top:10px'>Keeps every event, and lets<br />no sender or reader delete<br />one.</div>"]
        style 52 fill:#1d4ed8,stroke:#143697,color:#ffffff
        53["<div style='font-weight: bold'>Alert rules</div><div style='font-size: 70%; margin-top: 0px'>[Container: vmalert]</div><div style='font-size: 80%; margin-top:10px'>Asks both stores the<br />questions in the alert rules,<br />and reports what is wrong.</div>"]
        style 53 fill:#1d4ed8,stroke:#143697,color:#ffffff
        54["<div style='font-weight: bold'>Alert routing</div><div style='font-size: 70%; margin-top: 0px'>[Container: Alertmanager]</div><div style='font-size: 80%; margin-top:10px'>Groups alerts, drops repeats<br />and chooses who is told.</div>"]
        style 54 fill:#1d4ed8,stroke:#143697,color:#ffffff
        55["<div style='font-weight: bold'>Dashboards</div><div style='font-size: 70%; margin-top: 0px'>[Container: Perses]</div><div style='font-size: 80%; margin-top:10px'>Reads both stores and draws<br />dashboards. Raises no alerts.</div>"]
        style 55 fill:#1d4ed8,stroke:#143697,color:#ffffff
        56["<div style='font-weight: bold'>Event correlation</div><div style='font-size: 70%; margin-top: 0px'>[Container: Wazuh]</div><div style='font-size: 80%; margin-top:10px'>Joins security events into<br />one story, where needed.</div>"]
        style 56 fill:#1d4ed8,stroke:#143697,color:#ffffff
        57["<div style='font-weight: bold'>Alert push</div><div style='font-size: 70%; margin-top: 0px'>[Container: ntfy, own server]</div><div style='font-size: 80%; margin-top:10px'>Shows alerts on the phones of<br />people.</div>"]
        style 57 fill:#1d4ed8,stroke:#143697,color:#ffffff
        58["<div style='font-weight: bold'>Team messages</div><div style='font-size: 70%; margin-top: 0px'>[Container: Mattermost]</div><div style='font-size: 80%; margin-top:10px'>Brings correlated alerts and<br />approvals to people.</div>"]
        style 58 fill:#1d4ed8,stroke:#143697,color:#ffffff
        59["<div style='font-weight: bold'>Backup store</div><div style='font-size: 70%; margin-top: 0px'>[Container: restic, append-only]</div><div style='font-size: 80%; margin-top:10px'>Accepts new copies, and lets<br />no sender delete old ones.</div>"]
        style 59 fill:#1d4ed8,stroke:#143697,color:#ffffff
        60["<div style='font-weight: bold'>Suspension controller</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Reads alerts, and signs the<br />list of suspended identities.<br />Can only take trust away.</div>"]
        style 60 fill:#0f766e,stroke:#0a524d,color:#ffffff
        61["<div style='font-weight: bold'>Decoys</div><div style='font-size: 70%; margin-top: 0px'>[Container: Own false credentials, OpenCanary, Cowrie]</div><div style='font-size: 80%; margin-top:10px'>Look real and open nothing,<br />so each touch is an alarm.<br />False services only if a<br />trial shows that they help.</div>"]
        style 61 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group7 ["7. Intent"]
        style group7 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        62[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
        style 62 fill:#162436,stroke:#0f1925,color:#ffffff
        69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
        style 69 fill:#162436,stroke:#0f1925,color:#ffffff
      end

    end

    38-. "<div>Sends chosen traffic through</div><div style='font-size: 70%'>[Divert socket, local]</div>" .->39
    60-. "<div>Reads the state of alerts<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->51
    60-. "<div>Reads approved<br />reauthorisations from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->69
    46-. "<div>Reads flows from</div><div style='font-size: 70%'>[gRPC]</div>" .->37
    46-. "<div>Writes flows for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    43-. "<div>Writes events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    14-. "<div>Writes WAF events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    15-. "<div>Writes sign-in events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    60-. "<div>Writes suspensions for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    61-. "<div>Write each touch for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    29-. "<div>Writes refused calls for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    38-. "<div>Sends refused connections to</div><div style='font-size: 70%'>[Syslog, TLS]</div>" .->49
    39-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Syslog, TLS]</div>" .->49
    45-. "<div>Writes metadata for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->50
    47-. "<div>Collects metrics from</div><div style='font-size: 70%'>[HTTP]</div>" .->43
    47-. "<div>Collects metrics from</div><div style='font-size: 70%'>[HTTP]</div>" .->37
    47-. "<div>Passes logs and metrics to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->48
    48-. "<div>Sends logs and metrics to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    49-. "<div>Passes accepted events to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->50
    50-. "<div>Writes metrics to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->51
    50-. "<div>Writes logs and events to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->52
    50-. "<div>Hands security events to</div><div style='font-size: 70%'>[JSON, local file]</div>" .->56
    55-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->51
    55-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->52
    53-. "<div>Queries, and keeps the state<br />of alerts in</div><div style='font-size: 70%'>[HTTPS]</div>" .->51
    53-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->52
    53-. "<div>Reports alerts to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->54
    54-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->57
    56-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->58
    62-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->59
    28-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->59
    69-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->59
    57-. "<div>Notifies</div><div style='font-size: 70%'>[HTTPS]</div>" .->4
    58-. "<div>Notifies</div><div style='font-size: 70%'>[HTTPS]</div>" .->4

  end
```

<!-- /c4:TelemetryLayer -->

Follow one event from left to right. It is written on a machine, and read by the **Telemetry collector** beside it. The **Telemetry sender** proves which node is calling, and the **Telemetry entrance** lets listed senders through to the **Telemetry gateway** ([ADR-0024](../adr/0024-put-envoy-on-the-telemetry-road.md)). The gateway knows the stores, and the sources do not. So a store can be replaced without touching a single source ([ADR-0018](../adr/0018-collect-telemetry-with-the-opentelemetry-collector.md) and [ADR-0019](../adr/0019-store-metrics-and-logs-with-victoriametrics-and-victorialogs.md)).

After the stores, the road splits. **Alert rules**, **Alert routing** and **Alert push** bring a warning to the phone of a person. **Dashboards** wait until somebody looks. They are separate programs, so losing the screens does not silence the warnings ([ADR-0027](../adr/0027-show-telemetry-with-perses-and-alert-with-vmalert.md)).

Sources only send. They cannot read or delete what is stored, so an intruder cannot tidy up.

The **suspension controller** reads the alerts and does one thing: it takes trust away ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)). **Decoys** hold nothing real, so each touch is a strong sign. False credentials come first. False services are built only if a trial shows that they slow an attacker ([ADR-0036](../adr/0036-slow-watch-and-steer-an-intruder-instead-of-only-refusing.md)). More: [Telemetry](../layers/telemetry.md).

### Intent

Which rules are right. There are three sources of truth, with clear borders: midPoint for people and AI agents, Nautobot for the network and devices, and Git for the rest.

<!-- c4:IntentLayer -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    2["<div style='font-weight: bold'>Engineer</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Proposes changes to policy,<br />network intent and code.</div>"]
    style 2 fill:#162436,stroke:#0f1925,color:#ffffff
    3["<div style='font-weight: bold'>Approver</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Reviews and approves changes.<br />Not the person who proposed<br />them.</div>"]
    style 3 fill:#162436,stroke:#0f1925,color:#ffffff
    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff
    7["<div style='font-weight: bold'>Network devices</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Switches, routers and other<br />firewalls that KINETIC<br />configures.</div>"]
    style 7 fill:#475569,stroke:#313b49,color:#ffffff
    8["<div style='font-weight: bold'>Cloud platforms</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Networks, security groups and<br />accounts that KINETIC<br />provisions.</div>"]
    style 8 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["4. Network"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        38["<div style='font-weight: bold'>Zone firewall</div><div style='font-size: 70%; margin-top: 0px'>[Container: OPNsense]</div><div style='font-size: 80%; margin-top:10px'>Refuses every connection<br />between zones that is not<br />listed.</div>"]
        style 38 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["7. Intent"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        62[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
        style 62 fill:#162436,stroke:#0f1925,color:#ffffff
        63["<div style='font-weight: bold'>Intent exporter</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Turns saved network intent<br />into a reviewable, fixed<br />version.</div>"]
        style 63 fill:#0f766e,stroke:#0a524d,color:#ffffff
        69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
        style 69 fill:#162436,stroke:#0f1925,color:#ffffff
        70["<div style='font-weight: bold'>Artefact registry</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo packages]</div><div style='font-size: 80%; margin-top:10px'>Holds signed images and<br />policy bundles.</div>"]
        style 70 fill:#1d4ed8,stroke:#143697,color:#ffffff
        71["<div style='font-weight: bold'>Test runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Check proposed changes. Hold<br />no secret, and cannot sign or<br />deploy.</div>"]
        style 71 fill:#1d4ed8,stroke:#143697,color:#ffffff
        72["<div style='font-weight: bold'>Release runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Build approved versions and<br />have them signed. Cannot<br />deploy.</div>"]
        style 72 fill:#1d4ed8,stroke:#143697,color:#ffffff
        73["<div style='font-weight: bold'>Deploy runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Apply approved versions, each<br />to one target. Cannot build<br />or sign.</div>"]
        style 73 fill:#1d4ed8,stroke:#143697,color:#ffffff
        74["<div style='font-weight: bold'>Network validation</div><div style='font-size: 70%; margin-top: 0px'>[Container: Batfish]</div><div style='font-size: 80%; margin-top:10px'>Checks reachability and<br />shadowed rules before<br />deployment.</div>"]
        style 74 fill:#1d4ed8,stroke:#143697,color:#ffffff
        75["<div style='font-weight: bold'>Host and device deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Ansible]</div><div style='font-size: 80%; margin-top:10px'>Applies configuration to<br />devices, and to hosts without<br />Kairos.</div>"]
        style 75 fill:#1d4ed8,stroke:#143697,color:#ffffff
        76["<div style='font-weight: bold'>Cloud deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTofu]</div><div style='font-size: 80%; margin-top:10px'>Applies cloud networks,<br />security groups and virtual<br />machines.</div>"]
        style 76 fill:#1d4ed8,stroke:#143697,color:#ffffff
        77["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 77 fill:#1d4ed8,stroke:#143697,color:#ffffff
        78["<div style='font-weight: bold'>Temporary seed</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo, Forgejo Runner, OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Builds and signs the first<br />images outside the zones, and<br />is then destroyed.</div>"]
        style 78 fill:#1d4ed8,stroke:#143697,color:#ffffff
        79["<div style='font-weight: bold'>Resilience tests</div><div style='font-size: 70%; margin-top: 0px'>[Container: Atomic Red Team, Chaos Mesh]</div><div style='font-size: 80%; margin-top:10px'>Try known techniques and<br />remove parts. Test<br />environment only.</div>"]
        style 79 fill:#1d4ed8,stroke:#143697,color:#ffffff
        80["<div style='font-weight: bold'>Autonomous attacker</div><div style='font-size: 70%; margin-top: 0px'>[Container: ARTEX, Strix]</div><div style='font-size: 80%; margin-top:10px'>Looks for ways in that nobody<br />listed. Closed range only.</div>"]
        style 80 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    62-. "<div>Notifies, when intent changes</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->63
    63-. "<div>Reads intent from</div><div style='font-size: 70%'>[REST or GraphQL]</div>" .->62
    63-. "<div>Opens a pull request in</div><div style='font-size: 70%'>[HTTPS]</div>" .->69
    69-. "<div>Hands proposed changes to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->71
    71-. "<div>Tests rendered configuration<br />with</div><div style='font-size: 70%'>[API]</div>" .->74
    69-. "<div>Hands approved versions to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->72
    72-. "<div>Stores signed artefacts in</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    69-. "<div>Hands approved versions to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->73
    73-. "<div>Fetches and verifies signed<br />versions from</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    73-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->75
    73-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->76
    75-. "<div>Configures</div><div style='font-size: 70%'>[SSH, NETCONF]</div>" .->7
    75-. "<div>Configures, and compares<br />daily</div><div style='font-size: 70%'>[HTTPS]</div>" .->38
    62-. "<div>Compares intended with actual<br />configuration of</div><div style='font-size: 70%'>[SSH, NETCONF]</div>" .->7
    76-. "<div>Provisions</div><div style='font-size: 70%'>[Cloud APIs]</div>" .->8
    77-. "<div>Pulls and verifies signed<br />policy from</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    78-. "<div>Hands over all definitions,<br />with their history, to</div><div style='font-size: 70%'>[Git, HTTPS]</div>" .->69
    77-. "<div>Schedules</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->79
    76-. "<div>Creates and destroys the host<br />of</div><div style='font-size: 70%'>[Cloud or hypervisor API]</div>" .->80
    79-. "<div>Attacks a test copy of</div><div style='font-size: 70%'>[Various]</div>" .->6
    80-. "<div>Attacks an invented copy of</div><div style='font-size: 70%'>[Various]</div>" .->6
    2-. "<div>Changes network intent in</div><div style='font-size: 70%'>[HTTPS]</div>" .->62
    2-. "<div>Proposes changes in</div><div style='font-size: 70%'>[Git, HTTPS]</div>" .->69
    3-. "<div>Approves changes in</div><div style='font-size: 70%'>[HTTPS]</div>" .->69

  end
```

<!-- /c4:IntentLayer -->

Note the three kinds of runners ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)). *Test* runners see unapproved changes and hold no secret. *Release* runners build and sign, and cannot deploy. *Deploy* runners change one target, and cannot build or sign.

The **temporary seed** exists only at the start, and after a disaster. It makes the first images, hands everything over to Git, and is destroyed ([ADR-0023](../adr/0023-start-from-a-temporary-seed-and-rebuild-from-it.md)).

The **resilience tests** and the **autonomous attacker** touch copies of the workloads only: the first in the test environment, the second in a closed range ([section 7.6](07-deployment-view.md#76-where-the-tests-run)). More: [Intent](../layers/intent.md).

### Who exists, and who is trusted now

Two questions, and no part answers both ([ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)). **midPoint** says who exists, with which role and owner ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md)). The **suspension controller** says who is not trusted at this moment. The identity providers, services and gateways need both answers.

<!-- c4:Governance -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    3["<div style='font-weight: bold'>Approver</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Reviews and approves changes.<br />Not the person who proposed<br />them.</div>"]
    style 3 fill:#162436,stroke:#0f1925,color:#ffffff
    10["<div style='font-weight: bold'>Sign-in service of the organisation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Holds the everyday accounts<br />of people.</div>"]
    style 10 fill:#475569,stroke:#313b49,color:#ffffff
    11["<div style='font-weight: bold'>List of people</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The organisation's own record<br />of who works there.</div>"]
    style 11 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        15["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
        style 15 fill:#1d4ed8,stroke:#143697,color:#ffffff
        17["<div style='font-weight: bold'>Privileged identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak, second installation]</div><div style='font-size: 80%; margin-top:10px'>Signs administrators in with<br />hardware keys. Shares nothing<br />with the everyday one.</div>"]
        style 17 fill:#1d4ed8,stroke:#143697,color:#ffffff
        18["<div style='font-weight: bold'>Privileged directory</div><div style='font-size: 70%; margin-top: 0px'>[Container: LDAP, product not chosen]</div><div style='font-size: 80%; margin-top:10px'>Holds the separate accounts<br />of administrators.</div>"]
        style 18 fill:#1d4ed8,stroke:#143697,color:#ffffff
        20["<div style='font-weight: bold'>Outbound proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets each workload reach its<br />own named destinations only.</div>"]
        style 20 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["3. Control"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        36["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
        style 36 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["6. Telemetry"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        51["<div style='font-weight: bold'>Metrics store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaMetrics]</div><div style='font-size: 80%; margin-top:10px'>Keeps numbers over time.</div>"]
        style 51 fill:#1d4ed8,stroke:#143697,color:#ffffff
        60["<div style='font-weight: bold'>Suspension controller</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Reads alerts, and signs the<br />list of suspended identities.<br />Can only take trust away.</div>"]
        style 60 fill:#0f766e,stroke:#0a524d,color:#ffffff
      end

      subgraph group4 ["7. Intent"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        68[("<div style='font-weight: bold'>Identity governance</div><div style='font-size: 70%; margin-top: 0px'>[Container: midPoint]</div><div style='font-size: 80%; margin-top:10px'>Owns the identities of people<br />and AI agents, their roles,<br />owners and end dates.</div>")]
        style 68 fill:#162436,stroke:#0f1925,color:#ffffff
        69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
        style 69 fill:#162436,stroke:#0f1925,color:#ffffff
      end

    end

    17-. "<div>Checks administrators against</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    15-. "<div>Signs its own administrators<br />in with</div><div style='font-size: 70%'>[OIDC]</div>" .->17
    15-. "<div>Reaches the sign-in service<br />of the organisation through</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    68-. "<div>Reads people, and changes<br />everyday accounts, through</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    68-. "<div>Prepares and closes, but<br />cannot open, accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    68-. "<div>Manages the clients of AI<br />agents in</div><div style='font-size: 70%'>[HTTPS]</div>" .->15
    60-. "<div>Reads who belongs to whom<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->68
    60-. "<div>Reads the state of alerts<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->51
    60-. "<div>Reads approved<br />reauthorisations from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->69
    3-. "<div>Switches on privileged<br />accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    20-. "<div>Forwards sign-ins and changes<br />of accounts to</div><div style='font-size: 70%'>[HTTPS]</div>" .->10
    20-. "<div>Forwards questions to</div><div style='font-size: 70%'>[HTTPS]</div>" .->11
    36-. "<div>Fetches the signed list of<br />suspended identities from</div><div style='font-size: 70%'>[HTTPS]</div>" .->60

  end
```

<!-- /c4:Governance -->

- midPoint can close a privileged account, and cannot open one. That takes a second person.
- The controller can suspend, and has no right to change any other system.
- A suspension does not delete an identity, and a role does not lift a suspension.

**Not decided yet:** which key signs the list of suspended identities, and where it lives. How the everyday sign-in service lets midPoint change accounts depends on the organisation.

### What is missing

Dashboards show what is measured. The **gap console** knows what *should* be there, so it can show what is missing ([ADR-0040](../adr/0040-show-every-gap-between-the-architecture-and-what-runs-in-a-console-of-our-own.md)). It gives each requirement one of five answers: Shown, Sign only, Gap, Not known, Not its turn.

<!-- c4:GapConsole -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    2["<div style='font-weight: bold'>Engineer</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Proposes changes to policy,<br />network intent and code.</div>"]
    style 2 fill:#162436,stroke:#0f1925,color:#ffffff
    12["<div style='font-weight: bold'>Administrator workstation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>A Linux computer with an<br />identity in its TPM. Runs a<br />SPIRE agent and Tetragon.</div>"]
    style 12 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        16["<div style='font-weight: bold'>Management entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets a person through to a<br />management interface only<br />together with a listed<br />device.</div>"]
        style 16 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["5. Kernel"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        44["<div style='font-weight: bold'>Host image</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kairos, SELinux or AppArmor]</div><div style='font-size: 80%; margin-top:10px'>Immutable operating system of<br />virtual machines and cluster<br />nodes. Replaced, not changed.<br />Limits every program.</div>"]
        style 44 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["6. Telemetry"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        47["<div style='font-weight: bold'>Telemetry collector</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Reads logs and metrics on<br />every node, removes secrets<br />and sends the rest on.</div>"]
        style 47 fill:#1d4ed8,stroke:#143697,color:#ffffff
        48["<div style='font-weight: bold'>Telemetry sender</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Proves to the Telemetry zone<br />which node is calling.</div>"]
        style 48 fill:#1d4ed8,stroke:#143697,color:#ffffff
        49["<div style='font-weight: bold'>Telemetry entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Accepts listed senders only,<br />and records refusals.</div>"]
        style 49 fill:#1d4ed8,stroke:#143697,color:#ffffff
        50["<div style='font-weight: bold'>Telemetry gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Receives accepted events, and<br />passes them on to the stores.</div>"]
        style 50 fill:#1d4ed8,stroke:#143697,color:#ffffff
        51["<div style='font-weight: bold'>Metrics store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaMetrics]</div><div style='font-size: 80%; margin-top:10px'>Keeps numbers over time.</div>"]
        style 51 fill:#1d4ed8,stroke:#143697,color:#ffffff
        52["<div style='font-weight: bold'>Log store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaLogs]</div><div style='font-size: 80%; margin-top:10px'>Keeps every event, and lets<br />no sender or reader delete<br />one.</div>"]
        style 52 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["7. Intent"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        67["<div style='font-weight: bold'>Gap console</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, own code]</div><div style='font-size: 80%; margin-top:10px'>Compares the requirements<br />with what runs, and shows<br />every gap. Only reads.</div>"]
        style 67 fill:#0f766e,stroke:#0a524d,color:#ffffff
        69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
        style 69 fill:#162436,stroke:#0f1925,color:#ffffff
      end

    end

    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->67
    44-. "<div>Writes refusals of SELinux or<br />AppArmor for</div><div style='font-size: 70%'>[Audit log, local file]</div>" .->47
    67-. "<div>Reads requirements and<br />exceptions from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->69
    67-. "<div>Reads the results of tests,<br />and settings, from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->52
    67-. "<div>Reads states from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->51
    44-. "<div>Writes its own settings for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    47-. "<div>Passes logs and metrics to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->48
    48-. "<div>Sends logs and metrics to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    49-. "<div>Passes accepted events to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->50
    50-. "<div>Writes metrics to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->51
    50-. "<div>Writes logs and events to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->52
    2-. "<div>Works at</div><div style='font-size: 70%'>[Hardware key]</div>" .->12
    12-. "<div>Shows its certificate and the<br />person's sign-in to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->16

  end
```

<!-- /c4:GapConsole -->

**It never calls a host.** Each host writes its own settings to its log, and the console reads them from the stores. So no road between the zones is new: the suspension controller already reads the metrics store from the same place. A host that was taken over can lie about its settings, and this is one more reason why a setting is only a sign, and never shows a requirement.

### All parts together

This is the complete picture. It is dense, and meant for looking things up.

<details>
<summary>Show every part and connection</summary>

<!-- c4:Containers -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Container View: KINETIC"]
    style diagram fill:#ffffff,stroke:#ffffff

    1["<div style='font-weight: bold'>User</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Uses the protected<br />applications.</div>"]
    style 1 fill:#162436,stroke:#0f1925,color:#ffffff
    2["<div style='font-weight: bold'>Engineer</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Proposes changes to policy,<br />network intent and code.</div>"]
    style 2 fill:#162436,stroke:#0f1925,color:#ffffff
    3["<div style='font-weight: bold'>Approver</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Reviews and approves changes.<br />Not the person who proposed<br />them.</div>"]
    style 3 fill:#162436,stroke:#0f1925,color:#ffffff
    4["<div style='font-weight: bold'>Security analyst</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>Receives alerts and leads the<br />response.</div>"]
    style 4 fill:#162436,stroke:#0f1925,color:#ffffff
    5["<div style='font-weight: bold'>Named repairer</div><div style='font-size: 70%; margin-top: 0px'>[Person]</div><div style='font-size: 80%; margin-top:10px'>One of two to five people who<br />may use the out-of-band road.</div>"]
    style 5 fill:#162436,stroke:#0f1925,color:#ffffff
    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff
    7["<div style='font-weight: bold'>Network devices</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Switches, routers and other<br />firewalls that KINETIC<br />configures.</div>"]
    style 7 fill:#475569,stroke:#313b49,color:#ffffff
    8["<div style='font-weight: bold'>Cloud platforms</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Networks, security groups and<br />accounts that KINETIC<br />provisions.</div>"]
    style 8 fill:#475569,stroke:#313b49,color:#ffffff
    9["<div style='font-weight: bold'>External services</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Named destinations that<br />workloads may reach.</div>"]
    style 9 fill:#475569,stroke:#313b49,color:#ffffff
    10["<div style='font-weight: bold'>Sign-in service of the organisation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>Holds the everyday accounts<br />of people.</div>"]
    style 10 fill:#475569,stroke:#313b49,color:#ffffff
    11["<div style='font-weight: bold'>List of people</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The organisation's own record<br />of who works there.</div>"]
    style 11 fill:#475569,stroke:#313b49,color:#ffffff
    12["<div style='font-weight: bold'>Administrator workstation</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>A Linux computer with an<br />identity in its TPM. Runs a<br />SPIRE agent and Tetragon.</div>"]
    style 12 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph group1 ["1. Edge"]
        style group1 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        14["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
        style 14 fill:#1d4ed8,stroke:#143697,color:#ffffff
        15["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
        style 15 fill:#1d4ed8,stroke:#143697,color:#ffffff
        16["<div style='font-weight: bold'>Management entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets a person through to a<br />management interface only<br />together with a listed<br />device.</div>"]
        style 16 fill:#1d4ed8,stroke:#143697,color:#ffffff
        17["<div style='font-weight: bold'>Privileged identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak, second installation]</div><div style='font-size: 80%; margin-top:10px'>Signs administrators in with<br />hardware keys. Shares nothing<br />with the everyday one.</div>"]
        style 17 fill:#1d4ed8,stroke:#143697,color:#ffffff
        18["<div style='font-weight: bold'>Privileged directory</div><div style='font-size: 70%; margin-top: 0px'>[Container: LDAP, product not chosen]</div><div style='font-size: 80%; margin-top:10px'>Holds the separate accounts<br />of administrators.</div>"]
        style 18 fill:#1d4ed8,stroke:#143697,color:#ffffff
        19["<div style='font-weight: bold'>Private access</div><div style='font-size: 70%; margin-top: 0px'>[Container: NetBird]</div><div style='font-size: 80%; margin-top:10px'>The only daily path towards<br />management interfaces.</div>"]
        style 19 fill:#1d4ed8,stroke:#143697,color:#ffffff
        20["<div style='font-weight: bold'>Outbound proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Lets each workload reach its<br />own named destinations only.</div>"]
        style 20 fill:#1d4ed8,stroke:#143697,color:#ffffff
        21["<div style='font-weight: bold'>Network access control</div><div style='font-size: 70%; margin-top: 0px'>[Container: FreeRADIUS]</div><div style='font-size: 80%; margin-top:10px'>Admits wired and wireless<br />clients.</div>"]
        style 21 fill:#1d4ed8,stroke:#143697,color:#ffffff
        22["<div style='font-weight: bold'>Out-of-band tunnel</div><div style='font-size: 70%; margin-top: 0px'>[Container: WireGuard]</div><div style='font-size: 80%; margin-top:10px'>Lets listed computers in, and<br />is invisible to others.<br />Depends on no other part.</div>"]
        style 22 fill:#1d4ed8,stroke:#143697,color:#ffffff
        23["<div style='font-weight: bold'>Out-of-band consoles</div><div style='font-size: 70%; margin-top: 0px'>[Container: Apache Guacamole]</div><div style='font-size: 80%; margin-top:10px'>Opens and records consoles<br />when the normal road is down.<br />Stores no password of a<br />console.</div>"]
        style 23 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group2 ["2. Identity"]
        style group2 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        24["<div style='font-weight: bold'>SPIRE root server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Holds the root of trust and<br />certifies one server per<br />cluster.</div>"]
        style 24 fill:#1d4ed8,stroke:#143697,color:#ffffff
        25["<div style='font-weight: bold'>SPIRE cluster server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE, Controller Manager]</div><div style='font-size: 80%; margin-top:10px'>Issues short-lived identities<br />in its own cluster.</div>"]
        style 25 fill:#1d4ed8,stroke:#143697,color:#ffffff
        26["<div style='font-weight: bold'>SPIRE agent</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Proves node and workload, and<br />delivers identities locally.</div>"]
        style 26 fill:#1d4ed8,stroke:#143697,color:#ffffff
        27["<div style='font-weight: bold'>SPIRE device server</div><div style='font-size: 70%; margin-top: 0px'>[Container: SPIRE]</div><div style='font-size: 80%; margin-top:10px'>Issues identities to listed<br />workstations, in a trust<br />domain that no workload<br />accepts.</div>"]
        style 27 fill:#1d4ed8,stroke:#143697,color:#ffffff
        28["<div style='font-weight: bold'>Secrets store</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Holds secrets that an<br />identity cannot replace, and<br />signs images.</div>"]
        style 28 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group3 ["3. Control"]
        style group3 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        29["<div style='font-weight: bold'>Service proxy</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Mutual TLS, tokens and<br />decisions, where a call<br />crosses a cluster border.</div>"]
        style 29 fill:#1d4ed8,stroke:#143697,color:#ffffff
        35["<div style='font-weight: bold'>Service mesh</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, Envoy]</div><div style='font-size: 80%; margin-top:10px'>The fallback: lets only<br />listed callers connect inside<br />a cluster. The called service<br />checks the proof.</div>"]
        style 35 fill:#1d4ed8,stroke:#143697,color:#ffffff
        36["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
        style 36 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group4 ["4. Network"]
        style group4 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        37["<div style='font-weight: bold'>Cluster network</div><div style='font-size: 70%; margin-top: 0px'>[Container: Cilium, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Default deny at L3/L4, and<br />encryption between nodes.</div>"]
        style 37 fill:#1d4ed8,stroke:#143697,color:#ffffff
        38["<div style='font-weight: bold'>Zone firewall</div><div style='font-size: 70%; margin-top: 0px'>[Container: OPNsense]</div><div style='font-size: 80%; margin-top:10px'>Refuses every connection<br />between zones that is not<br />listed.</div>"]
        style 38 fill:#1d4ed8,stroke:#143697,color:#ffffff
        39["<div style='font-weight: bold'>Attack detection</div><div style='font-size: 70%; margin-top: 0px'>[Container: Suricata, on the firewall]</div><div style='font-size: 80%; margin-top:10px'>Compares chosen traffic at<br />the zone borders with known<br />attack patterns.</div>"]
        style 39 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group5 ["5. Kernel"]
        style group5 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        40["<div style='font-weight: bold'>Build checks</div><div style='font-size: 70%; margin-top: 0px'>[Container: Gitleaks, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Find secrets and<br />vulnerabilities in a proposed<br />change.</div>"]
        style 40 fill:#1d4ed8,stroke:#143697,color:#ffffff
        41["<div style='font-weight: bold'>Release signing</div><div style='font-size: 70%; margin-top: 0px'>[Container: cosign, Trivy]</div><div style='font-size: 80%; margin-top:10px'>Asks for a signature, and<br />records contents and origin<br />of a release.</div>"]
        style 41 fill:#1d4ed8,stroke:#143697,color:#ffffff
        42["<div style='font-weight: bold'>Admission control</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kyverno]</div><div style='font-size: 80%; margin-top:10px'>Refuses unsigned images and<br />unsafe settings.</div>"]
        style 42 fill:#1d4ed8,stroke:#143697,color:#ffffff
        43["<div style='font-weight: bold'>Runtime enforcement</div><div style='font-size: 70%; margin-top: 0px'>[Container: Tetragon, eBPF]</div><div style='font-size: 80%; margin-top:10px'>Watches and blocks processes,<br />files and connections.</div>"]
        style 43 fill:#1d4ed8,stroke:#143697,color:#ffffff
        44["<div style='font-weight: bold'>Host image</div><div style='font-size: 70%; margin-top: 0px'>[Container: Kairos, SELinux or AppArmor]</div><div style='font-size: 80%; margin-top:10px'>Immutable operating system of<br />virtual machines and cluster<br />nodes. Replaced, not changed.<br />Limits every program.</div>"]
        style 44 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group6 ["6. Telemetry"]
        style group6 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        45["<div style='font-weight: bold'>Network sensor</div><div style='font-size: 70%; margin-top: 0px'>[Container: Zeek]</div><div style='font-size: 80%; margin-top:10px'>Records metadata at zone<br />boundaries.</div>"]
        style 45 fill:#1d4ed8,stroke:#143697,color:#ffffff
        46["<div style='font-weight: bold'>Flow observer</div><div style='font-size: 70%; margin-top: 0px'>[Container: Hubble]</div><div style='font-size: 80%; margin-top:10px'>Records flows between<br />workloads.</div>"]
        style 46 fill:#1d4ed8,stroke:#143697,color:#ffffff
        47["<div style='font-weight: bold'>Telemetry collector</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Reads logs and metrics on<br />every node, removes secrets<br />and sends the rest on.</div>"]
        style 47 fill:#1d4ed8,stroke:#143697,color:#ffffff
        48["<div style='font-weight: bold'>Telemetry sender</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Proves to the Telemetry zone<br />which node is calling.</div>"]
        style 48 fill:#1d4ed8,stroke:#143697,color:#ffffff
        49["<div style='font-weight: bold'>Telemetry entrance</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy]</div><div style='font-size: 80%; margin-top:10px'>Accepts listed senders only,<br />and records refusals.</div>"]
        style 49 fill:#1d4ed8,stroke:#143697,color:#ffffff
        50["<div style='font-weight: bold'>Telemetry gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTelemetry Collector]</div><div style='font-size: 80%; margin-top:10px'>Receives accepted events, and<br />passes them on to the stores.</div>"]
        style 50 fill:#1d4ed8,stroke:#143697,color:#ffffff
        51["<div style='font-weight: bold'>Metrics store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaMetrics]</div><div style='font-size: 80%; margin-top:10px'>Keeps numbers over time.</div>"]
        style 51 fill:#1d4ed8,stroke:#143697,color:#ffffff
        52["<div style='font-weight: bold'>Log store</div><div style='font-size: 70%; margin-top: 0px'>[Container: VictoriaLogs]</div><div style='font-size: 80%; margin-top:10px'>Keeps every event, and lets<br />no sender or reader delete<br />one.</div>"]
        style 52 fill:#1d4ed8,stroke:#143697,color:#ffffff
        53["<div style='font-weight: bold'>Alert rules</div><div style='font-size: 70%; margin-top: 0px'>[Container: vmalert]</div><div style='font-size: 80%; margin-top:10px'>Asks both stores the<br />questions in the alert rules,<br />and reports what is wrong.</div>"]
        style 53 fill:#1d4ed8,stroke:#143697,color:#ffffff
        54["<div style='font-weight: bold'>Alert routing</div><div style='font-size: 70%; margin-top: 0px'>[Container: Alertmanager]</div><div style='font-size: 80%; margin-top:10px'>Groups alerts, drops repeats<br />and chooses who is told.</div>"]
        style 54 fill:#1d4ed8,stroke:#143697,color:#ffffff
        55["<div style='font-weight: bold'>Dashboards</div><div style='font-size: 70%; margin-top: 0px'>[Container: Perses]</div><div style='font-size: 80%; margin-top:10px'>Reads both stores and draws<br />dashboards. Raises no alerts.</div>"]
        style 55 fill:#1d4ed8,stroke:#143697,color:#ffffff
        56["<div style='font-weight: bold'>Event correlation</div><div style='font-size: 70%; margin-top: 0px'>[Container: Wazuh]</div><div style='font-size: 80%; margin-top:10px'>Joins security events into<br />one story, where needed.</div>"]
        style 56 fill:#1d4ed8,stroke:#143697,color:#ffffff
        57["<div style='font-weight: bold'>Alert push</div><div style='font-size: 70%; margin-top: 0px'>[Container: ntfy, own server]</div><div style='font-size: 80%; margin-top:10px'>Shows alerts on the phones of<br />people.</div>"]
        style 57 fill:#1d4ed8,stroke:#143697,color:#ffffff
        58["<div style='font-weight: bold'>Team messages</div><div style='font-size: 70%; margin-top: 0px'>[Container: Mattermost]</div><div style='font-size: 80%; margin-top:10px'>Brings correlated alerts and<br />approvals to people.</div>"]
        style 58 fill:#1d4ed8,stroke:#143697,color:#ffffff
        59["<div style='font-weight: bold'>Backup store</div><div style='font-size: 70%; margin-top: 0px'>[Container: restic, append-only]</div><div style='font-size: 80%; margin-top:10px'>Accepts new copies, and lets<br />no sender delete old ones.</div>"]
        style 59 fill:#1d4ed8,stroke:#143697,color:#ffffff
        60["<div style='font-weight: bold'>Suspension controller</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Reads alerts, and signs the<br />list of suspended identities.<br />Can only take trust away.</div>"]
        style 60 fill:#0f766e,stroke:#0a524d,color:#ffffff
        61["<div style='font-weight: bold'>Decoys</div><div style='font-size: 70%; margin-top: 0px'>[Container: Own false credentials, OpenCanary, Cowrie]</div><div style='font-size: 80%; margin-top:10px'>Look real and open nothing,<br />so each touch is an alarm.<br />False services only if a<br />trial shows that they help.</div>"]
        style 61 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      subgraph group7 ["7. Intent"]
        style group7 fill:#ffffff,stroke:#475569,color:#475569,stroke-dasharray:5

        62[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
        style 62 fill:#162436,stroke:#0f1925,color:#ffffff
        63["<div style='font-weight: bold'>Intent exporter</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, not written yet]</div><div style='font-size: 80%; margin-top:10px'>Turns saved network intent<br />into a reviewable, fixed<br />version.</div>"]
        style 63 fill:#0f766e,stroke:#0a524d,color:#ffffff
        67["<div style='font-weight: bold'>Gap console</div><div style='font-size: 70%; margin-top: 0px'>[Container: Rust, own code]</div><div style='font-size: 80%; margin-top:10px'>Compares the requirements<br />with what runs, and shows<br />every gap. Only reads.</div>"]
        style 67 fill:#0f766e,stroke:#0a524d,color:#ffffff
        68[("<div style='font-weight: bold'>Identity governance</div><div style='font-size: 70%; margin-top: 0px'>[Container: midPoint]</div><div style='font-size: 80%; margin-top:10px'>Owns the identities of people<br />and AI agents, their roles,<br />owners and end dates.</div>")]
        style 68 fill:#162436,stroke:#0f1925,color:#ffffff
        69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
        style 69 fill:#162436,stroke:#0f1925,color:#ffffff
        70["<div style='font-weight: bold'>Artefact registry</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo packages]</div><div style='font-size: 80%; margin-top:10px'>Holds signed images and<br />policy bundles.</div>"]
        style 70 fill:#1d4ed8,stroke:#143697,color:#ffffff
        71["<div style='font-weight: bold'>Test runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Check proposed changes. Hold<br />no secret, and cannot sign or<br />deploy.</div>"]
        style 71 fill:#1d4ed8,stroke:#143697,color:#ffffff
        72["<div style='font-weight: bold'>Release runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Build approved versions and<br />have them signed. Cannot<br />deploy.</div>"]
        style 72 fill:#1d4ed8,stroke:#143697,color:#ffffff
        73["<div style='font-weight: bold'>Deploy runners</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo Runner]</div><div style='font-size: 80%; margin-top:10px'>Apply approved versions, each<br />to one target. Cannot build<br />or sign.</div>"]
        style 73 fill:#1d4ed8,stroke:#143697,color:#ffffff
        74["<div style='font-weight: bold'>Network validation</div><div style='font-size: 70%; margin-top: 0px'>[Container: Batfish]</div><div style='font-size: 80%; margin-top:10px'>Checks reachability and<br />shadowed rules before<br />deployment.</div>"]
        style 74 fill:#1d4ed8,stroke:#143697,color:#ffffff
        75["<div style='font-weight: bold'>Host and device deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Ansible]</div><div style='font-size: 80%; margin-top:10px'>Applies configuration to<br />devices, and to hosts without<br />Kairos.</div>"]
        style 75 fill:#1d4ed8,stroke:#143697,color:#ffffff
        76["<div style='font-weight: bold'>Cloud deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: OpenTofu]</div><div style='font-size: 80%; margin-top:10px'>Applies cloud networks,<br />security groups and virtual<br />machines.</div>"]
        style 76 fill:#1d4ed8,stroke:#143697,color:#ffffff
        77["<div style='font-weight: bold'>Cluster deployment</div><div style='font-size: 70%; margin-top: 0px'>[Container: Flux]</div><div style='font-size: 80%; margin-top:10px'>Pulls signed policy into its<br />own cluster and corrects<br />drift.</div>"]
        style 77 fill:#1d4ed8,stroke:#143697,color:#ffffff
        78["<div style='font-weight: bold'>Temporary seed</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo, Forgejo Runner, OpenBao]</div><div style='font-size: 80%; margin-top:10px'>Builds and signs the first<br />images outside the zones, and<br />is then destroyed.</div>"]
        style 78 fill:#1d4ed8,stroke:#143697,color:#ffffff
        79["<div style='font-weight: bold'>Resilience tests</div><div style='font-size: 70%; margin-top: 0px'>[Container: Atomic Red Team, Chaos Mesh]</div><div style='font-size: 80%; margin-top:10px'>Try known techniques and<br />remove parts. Test<br />environment only.</div>"]
        style 79 fill:#1d4ed8,stroke:#143697,color:#ffffff
        80["<div style='font-weight: bold'>Autonomous attacker</div><div style='font-size: 70%; margin-top: 0px'>[Container: ARTEX, Strix]</div><div style='font-size: 80%; margin-top:10px'>Looks for ways in that nobody<br />listed. Closed range only.</div>"]
        style 80 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

    end

    48-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    6-. "<div>Read their own secrets from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    6-. "<div>Get tokens for a call, and<br />the keys that check one, from</div><div style='font-size: 70%'>[Workload API, Unix socket]</div>" .->26
    6-. "<div>Ask about users, data and<br />suspensions</div><div style='font-size: 70%'>[HTTP, local]</div>" .->36
    26-. "<div>Attests to and gets<br />identities from</div><div style='font-size: 70%'>[gRPC]</div>" .->25
    25-. "<div>Gets its signing certificate<br />from</div><div style='font-size: 70%'>[gRPC]</div>" .->24
    43-. "<div>Watches and blocks processes<br />in</div><div style='font-size: 70%'>[eBPF]</div>" .->6
    37-. "<div>Limits connections of</div><div style='font-size: 70%'>[eBPF]</div>" .->6
    37-. "<div>Hands calls with HTTP rules<br />to</div><div style='font-size: 70%'>[eBPF]</div>" .->35
    35-. "<div>Passes allowed calls to</div><div style='font-size: 70%'>[HTTP]</div>" .->6
    42-. "<div>Admits or refuses</div><div style='font-size: 70%'>[Admission webhook]</div>" .->6
    44-. "<div>Runs and limits</div><div style='font-size: 70%'>[Linux, SELinux or AppArmor]</div>" .->6
    29-. "<div>Sends outbound calls through</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->20
    20-. "<div>Forwards allowed traffic to</div><div style='font-size: 70%'>[HTTPS]</div>" .->9
    21-. "<div>Admits clients on</div><div style='font-size: 70%'>[RADIUS]</div>" .->7
    38-. "<div>Sends chosen traffic through</div><div style='font-size: 70%'>[Divert socket, local]</div>" .->39
    38-. "<div>Gets updates and attack<br />patterns through</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    19-. "<div>Verifies who joins with</div><div style='font-size: 70%'>[OIDC]</div>" .->15
    19-. "<div>Carries administrators to</div><div style='font-size: 70%'>[WireGuard]</div>" .->16
    16-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    16-. "<div>Asks about person, device and<br />suspension</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    16-. "<div>Passes sign-ins to, and gets<br />keys that check tokens from</div><div style='font-size: 70%'>[OIDC]</div>" .->17
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->62
    16-. "<div>Lets engineers and approvers<br />through to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->69
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->68
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->28
    16-. "<div>Lets analysts through to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->55
    16-. "<div>Lets administrators through<br />to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->67
    17-. "<div>Checks administrators against</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    15-. "<div>Signs its own administrators<br />in with</div><div style='font-size: 70%'>[OIDC]</div>" .->17
    15-. "<div>Reaches the sign-in service<br />of the organisation through</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    68-. "<div>Reads people, and changes<br />everyday accounts, through</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    68-. "<div>Prepares and closes, but<br />cannot open, accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    68-. "<div>Manages the clients of AI<br />agents in</div><div style='font-size: 70%'>[HTTPS]</div>" .->15
    60-. "<div>Reads who belongs to whom<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->68
    60-. "<div>Reads the state of alerts<br />from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->51
    60-. "<div>Reads approved<br />reauthorisations from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->69
    22-. "<div>Lets listed computers through<br />to</div><div style='font-size: 70%'>[HTTPS]</div>" .->23
    23-. "<div>Opens the console of</div><div style='font-size: 70%'>[Serial or management port]</div>" .->38
    23-. "<div>Opens the console of</div><div style='font-size: 70%'>[Serial or management port]</div>" .->44
    23-. "<div>Opens the console of</div><div style='font-size: 70%'>[Serial or management port]</div>" .->7
    22-. "<div>Reports every connection to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    23-. "<div>Reports every sign-in and<br />copies recordings to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    62-. "<div>Notifies, when intent changes</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->63
    63-. "<div>Reads intent from</div><div style='font-size: 70%'>[REST or GraphQL]</div>" .->62
    63-. "<div>Opens a pull request in</div><div style='font-size: 70%'>[HTTPS]</div>" .->69
    69-. "<div>Hands proposed changes to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->71
    71-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->40
    71-. "<div>Tests rendered configuration<br />with</div><div style='font-size: 70%'>[API]</div>" .->74
    69-. "<div>Hands approved versions to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->72
    72-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->41
    41-. "<div>Asks for signatures from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    72-. "<div>Stores signed artefacts in</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    69-. "<div>Hands approved versions to</div><div style='font-size: 70%'>[HTTPS, polled by the runner]</div>" .->73
    73-. "<div>Fetches and verifies signed<br />versions from</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    73-. "<div>Gets short-lived credentials<br />from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    73-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->75
    73-. "<div>Runs</div><div style='font-size: 70%'>[CLI]</div>" .->76
    62-. "<div>Reads device credentials at<br />run time from</div><div style='font-size: 70%'>[HTTPS]</div>" .->28
    72-. "<div>Builds</div><div style='font-size: 70%'>[OCI image]</div>" .->44
    76-. "<div>Creates virtual machines from</div><div style='font-size: 70%'>[Cloud or hypervisor API]</div>" .->44
    75-. "<div>Configures</div><div style='font-size: 70%'>[SSH, NETCONF]</div>" .->7
    75-. "<div>Configures, and compares<br />daily</div><div style='font-size: 70%'>[HTTPS]</div>" .->38
    75-. "<div>Applies attack patterns and<br />exceptions to</div><div style='font-size: 70%'>[HTTPS]</div>" .->39
    62-. "<div>Compares intended with actual<br />configuration of</div><div style='font-size: 70%'>[SSH, NETCONF]</div>" .->7
    76-. "<div>Provisions</div><div style='font-size: 70%'>[Cloud APIs]</div>" .->8
    77-. "<div>Pulls and verifies signed<br />policy from</div><div style='font-size: 70%'>[OCI, HTTPS]</div>" .->70
    77-. "<div>Applies network policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->37
    77-. "<div>Applies runtime policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->43
    77-. "<div>Applies admission policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->42
    77-. "<div>Applies routes and WAF rules<br />to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->14
    77-. "<div>Applies the service allowlist<br />to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->29
    77-. "<div>Applies HTTP rules to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->35
    77-. "<div>Applies allowed destinations<br />to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->20
    77-. "<div>Applies request policy to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->36
    77-. "<div>Applies workload<br />registrations to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->25
    77-. "<div>Upgrades cluster nodes to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->44
    78-. "<div>Builds and signs the first<br />version of</div><div style='font-size: 70%'>[OCI image]</div>" .->44
    78-. "<div>Hands over all definitions,<br />with their history, to</div><div style='font-size: 70%'>[Git, HTTPS]</div>" .->69
    77-. "<div>Schedules</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->79
    77-. "<div>Places, and builds again<br />after each use,</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->61
    76-. "<div>Creates and destroys the host<br />of</div><div style='font-size: 70%'>[Cloud or hypervisor API]</div>" .->80
    79-. "<div>Attacks a test copy of</div><div style='font-size: 70%'>[Various]</div>" .->6
    80-. "<div>Attacks an invented copy of</div><div style='font-size: 70%'>[Various]</div>" .->6
    46-. "<div>Reads flows from</div><div style='font-size: 70%'>[gRPC]</div>" .->37
    46-. "<div>Writes flows for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    43-. "<div>Writes events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    44-. "<div>Writes refusals of SELinux or<br />AppArmor for</div><div style='font-size: 70%'>[Audit log, local file]</div>" .->47
    14-. "<div>Writes WAF events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    20-. "<div>Writes refused destinations<br />for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    15-. "<div>Writes sign-in events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    17-. "<div>Writes sign-in events for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    16-. "<div>Writes refused administrators<br />for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    67-. "<div>Reads requirements and<br />exceptions from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->69
    67-. "<div>Reads the results of tests,<br />and settings, from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->52
    67-. "<div>Reads states from</div><div style='font-size: 70%'>[HTTPS, read only]</div>" .->51
    44-. "<div>Writes its own settings for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    60-. "<div>Writes suspensions for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    61-. "<div>Write each touch for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    29-. "<div>Writes refused calls for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    21-. "<div>Writes admission decisions<br />for</div><div style='font-size: 70%'>[Local file]</div>" .->47
    36-. "<div>Writes decisions for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->47
    38-. "<div>Sends refused connections to</div><div style='font-size: 70%'>[Syslog, TLS]</div>" .->49
    39-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Syslog, TLS]</div>" .->49
    45-. "<div>Writes metadata for</div><div style='font-size: 70%'>[JSON, local file]</div>" .->50
    47-. "<div>Collects metrics from</div><div style='font-size: 70%'>[HTTP]</div>" .->43
    47-. "<div>Collects metrics from</div><div style='font-size: 70%'>[HTTP]</div>" .->37
    47-. "<div>Passes logs and metrics to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->48
    48-. "<div>Sends logs and metrics to</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    49-. "<div>Passes accepted events to</div><div style='font-size: 70%'>[OTLP, local]</div>" .->50
    76-. "<div>Creates the machine and<br />places the certificate of</div><div style='font-size: 70%'>[Cloud or hypervisor API]</div>" .->49
    50-. "<div>Writes metrics to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->51
    50-. "<div>Writes logs and events to</div><div style='font-size: 70%'>[OTLP, HTTPS]</div>" .->52
    50-. "<div>Hands security events to</div><div style='font-size: 70%'>[JSON, local file]</div>" .->56
    55-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->51
    55-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->52
    53-. "<div>Queries, and keeps the state<br />of alerts in</div><div style='font-size: 70%'>[HTTPS]</div>" .->51
    53-. "<div>Queries</div><div style='font-size: 70%'>[HTTPS]</div>" .->52
    53-. "<div>Reports alerts to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->54
    54-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->57
    57-. "<div>Asks to wake iPhones through,<br />without the text</div><div style='font-size: 70%'>[HTTPS]</div>" .->20
    77-. "<div>Applies configuration to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->47
    77-. "<div>Applies configuration to</div><div style='font-size: 70%'>[Kubernetes API]</div>" .->48
    56-. "<div>Sends alerts to</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->58
    62-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->59
    28-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->59
    69-. "<div>Sends copies to</div><div style='font-size: 70%'>[HTTPS]</div>" .->59
    1-. "<div>Uses applications through</div><div style='font-size: 70%'>[HTTPS]</div>" .->14
    2-. "<div>Works at</div><div style='font-size: 70%'>[Hardware key]</div>" .->12
    12-. "<div>Connects through</div><div style='font-size: 70%'>[WireGuard]</div>" .->19
    12-. "<div>Shows its certificate and the<br />person's sign-in to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->16
    12-. "<div>Proves itself, and gets its<br />identity from</div><div style='font-size: 70%'>[gRPC, TPM]</div>" .->27
    12-. "<div>Sends events to, through<br />private access</div><div style='font-size: 70%'>[OTLP, mTLS]</div>" .->49
    3-. "<div>Switches on privileged<br />accounts in</div><div style='font-size: 70%'>[LDAPS]</div>" .->18
    20-. "<div>Forwards sign-ins and changes<br />of accounts to</div><div style='font-size: 70%'>[HTTPS]</div>" .->10
    20-. "<div>Forwards questions to</div><div style='font-size: 70%'>[HTTPS]</div>" .->11
    5-. "<div>Connects through</div><div style='font-size: 70%'>[WireGuard, own line]</div>" .->22
    5-. "<div>Repairs through</div><div style='font-size: 70%'>[Password and one-time code]</div>" .->23
    23-. "<div>Warns by itself, on every<br />touch</div><div style='font-size: 70%'>[Mobile network]</div>" .->4
    2-. "<div>Changes network intent in</div><div style='font-size: 70%'>[HTTPS]</div>" .->62
    2-. "<div>Proposes changes in</div><div style='font-size: 70%'>[Git, HTTPS]</div>" .->69
    3-. "<div>Approves changes in</div><div style='font-size: 70%'>[HTTPS]</div>" .->69
    57-. "<div>Notifies</div><div style='font-size: 70%'>[HTTPS]</div>" .->4
    58-. "<div>Notifies</div><div style='font-size: 70%'>[HTTPS]</div>" .->4
    6-. "<div>Call the outside through</div><div style='font-size: 70%'>[HTTP, local]</div>" .->29
    6-. "<div>Call services in the same<br />cluster through</div><div style='font-size: 70%'>[HTTP]</div>" .->35
    45-. "<div>Receives mirrored traffic<br />from</div><div style='font-size: 70%'>[Port mirror]</div>" .->7
    14-. "<div>Passes sign-ins to</div><div style='font-size: 70%'>[OIDC]</div>" .->15
    14-. "<div>Asks whether an identity is<br />suspended</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    36-. "<div>Fetches the signed list of<br />suspended identities from</div><div style='font-size: 70%'>[HTTPS]</div>" .->60
    14-. "<div>Forwards accepted requests to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->29
    29-. "<div>Asks for a decision from</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    29-. "<div>Passes allowed requests to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->6
    29-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    14-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    20-. "<div>Gets certificates from</div><div style='font-size: 70%'>[SDS, Unix socket]</div>" .->26
    29-. "<div>Gets the keys that check user<br />tokens from</div><div style='font-size: 70%'>[HTTPS]</div>" .->15

  end
```

<!-- /c4:Containers -->

</details>

## 5.3 Inside the service proxy

This is one level deeper. The service proxy stands beside a service that is called from outside its cluster, or that needs decisions about users. It asks four questions in a fixed order, and the first "no" ends the request. The cheap checks come first.

<!-- c4:ProxyComponents -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Component View: KINETIC - Service proxy"]
    style diagram fill:#ffffff,stroke:#ffffff

    6["<div style='font-weight: bold'>Protected workloads</div><div style='font-size: 70%; margin-top: 0px'>[Software System]</div><div style='font-size: 80%; margin-top:10px'>The applications and data<br />that KINETIC protects.</div>"]
    style 6 fill:#475569,stroke:#313b49,color:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph 29 ["Service proxy"]
        style 29 fill:#ffffff,stroke:#143697,color:#143697

        30["<div style='font-weight: bold'>TLS listener</div><div style='font-size: 70%; margin-top: 0px'>[Component: Envoy TLS transport]</div><div style='font-size: 80%; margin-top:10px'>Accepts only callers with a<br />valid certificate from the<br />trust domain.</div>"]
        style 30 fill:#1d4ed8,stroke:#143697,color:#ffffff
        31["<div style='font-weight: bold'>Token check</div><div style='font-size: 70%; margin-top: 0px'>[Component: Envoy JWT filter]</div><div style='font-size: 80%; margin-top:10px'>Refuses missing, expired or<br />forged user tokens.</div>"]
        style 31 fill:#1d4ed8,stroke:#143697,color:#ffffff
        32["<div style='font-weight: bold'>Service allowlist</div><div style='font-size: 70%; margin-top: 0px'>[Component: Envoy RBAC filter]</div><div style='font-size: 80%; margin-top:10px'>Refuses services that are not<br />on the list.</div>"]
        style 32 fill:#1d4ed8,stroke:#143697,color:#ffffff
        33["<div style='font-weight: bold'>Decision request</div><div style='font-size: 70%; margin-top: 0px'>[Component: Envoy ext_authz filter]</div><div style='font-size: 80%; margin-top:10px'>Asks the policy engine, and<br />refuses if it does not<br />answer.</div>"]
        style 33 fill:#1d4ed8,stroke:#143697,color:#ffffff
        34["<div style='font-weight: bold'>Router</div><div style='font-size: 70%; margin-top: 0px'>[Component: Envoy router]</div><div style='font-size: 80%; margin-top:10px'>Passes the request to the<br />application on the same host.</div>"]
        style 34 fill:#1d4ed8,stroke:#143697,color:#ffffff
      end

      14["<div style='font-weight: bold'>Edge gateway</div><div style='font-size: 70%; margin-top: 0px'>[Container: Envoy, Coraza]</div><div style='font-size: 80%; margin-top:10px'>Terminates TLS, filters<br />requests and limits rates.</div>"]
      style 14 fill:#1d4ed8,stroke:#143697,color:#ffffff
      15["<div style='font-weight: bold'>Everyday identity provider</div><div style='font-size: 70%; margin-top: 0px'>[Container: Keycloak]</div><div style='font-size: 80%; margin-top:10px'>Signs people in to<br />applications and to the<br />private network. Opens no<br />management interface.</div>"]
      style 15 fill:#1d4ed8,stroke:#143697,color:#ffffff
      36["<div style='font-weight: bold'>Policy engine</div><div style='font-size: 70%; margin-top: 0px'>[Container: Open Policy Agent]</div><div style='font-size: 80%; margin-top:10px'>Decides requests that depend<br />on users or data, and refuses<br />suspended identities.</div>"]
      style 36 fill:#1d4ed8,stroke:#143697,color:#ffffff
    end

    6-. "<div>Ask about users, data and<br />suspensions</div><div style='font-size: 70%'>[HTTP, local]</div>" .->36
    14-. "<div>Asks whether an identity is<br />suspended</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    14-. "<div>Forwards accepted requests to</div><div style='font-size: 70%'>[HTTPS, mTLS]</div>" .->30
    30-. "<div>Then</div><div style='font-size: 70%'>[In process]</div>" .->31
    31-. "<div>Then</div><div style='font-size: 70%'>[In process]</div>" .->32
    32-. "<div>Then</div><div style='font-size: 70%'>[In process]</div>" .->33
    33-. "<div>Asks for a decision from</div><div style='font-size: 70%'>[gRPC, ext_authz]</div>" .->36
    33-. "<div>Then</div><div style='font-size: 70%'>[In process]</div>" .->34
    34-. "<div>Passes allowed requests to</div><div style='font-size: 70%'>[HTTP, local]</div>" .->6
    31-. "<div>Gets the keys that check user<br />tokens from</div><div style='font-size: 70%'>[HTTPS]</div>" .->15

  end
```

<!-- /c4:ProxyComponents -->

| Check | Question | Example of a refusal |
| :-- | :-- | :-- |
| TLS listener | Is this a service we know at all? | No certificate, or one from the test environment |
| Token check | Is the user's sign-in real and still valid? | A **token** (a signed note that says who the user is) that expired |
| Service allowlist | Is this service on the list? | The newsletter service calls payments |
| Decision request | May this user do this, now, to this item? | Another customer's invoice |

## 5.4 Our own code: the intent exporter

**Designed, not written.** It is the first of three programs that KINETIC adds. The others are the suspension controller ([ADR-0029](../adr/0029-suspend-a-suspect-identity-until-it-is-reauthorised.md)) and the gap console ([ADR-0040](../adr/0040-show-every-gap-between-the-architecture-and-what-runs-in-a-console-of-our-own.md)). Their design is not written out like this one.

**Why it is needed.** Nautobot tells others that something changed at the moment it is *saved*, which is before anyone has approved it. If the pipeline then read the live data, it could deploy a rule that nobody has seen. Something must freeze a version, and put it in front of a person.

<!-- c4:ExporterComponents -->

```mermaid
%%{init: {"theme": "default"}}%%
graph LR
  linkStyle default fill:none,stroke:#475569

  subgraph diagram ["Component View: KINETIC - Intent exporter"]
    style diagram fill:#ffffff,stroke:#ffffff

    subgraph 13 ["KINETIC"]
      style 13 fill:#ffffff,stroke:#143697,color:#143697

      subgraph 63 ["Intent exporter"]
        style 63 fill:#ffffff,stroke:#0a524d,color:#0a524d

        64["<div style='font-weight: bold'>Reader</div><div style='font-size: 70%; margin-top: 0px'>[Component: Rust]</div><div style='font-size: 80%; margin-top:10px'>Reads the intent and<br />generated rules from<br />Nautobot.</div>"]
        style 64 fill:#0f766e,stroke:#0a524d,color:#ffffff
        65["<div style='font-weight: bold'>Rule checker</div><div style='font-size: 70%; margin-top: 0px'>[Component: Rust]</div><div style='font-size: 80%; margin-top:10px'>Refuses rules without an<br />owner or a reason.</div>"]
        style 65 fill:#0f766e,stroke:#0a524d,color:#ffffff
        66["<div style='font-weight: bold'>Proposer</div><div style='font-size: 70%; margin-top: 0px'>[Component: Rust]</div><div style='font-size: 80%; margin-top:10px'>Writes a fixed version and<br />opens a pull request.</div>"]
        style 66 fill:#0f766e,stroke:#0a524d,color:#ffffff
      end

      62[("<div style='font-weight: bold'>Network source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Nautobot, Firewall Models, Golden Config]</div><div style='font-size: 80%; margin-top:10px'>Owns sites, devices with<br />their owners, prefixes and L4<br />firewall intent, and reports<br />drift.</div>")]
      style 62 fill:#162436,stroke:#0f1925,color:#ffffff
      69[("<div style='font-weight: bold'>Policy source of truth</div><div style='font-size: 70%; margin-top: 0px'>[Container: Forgejo]</div><div style='font-size: 80%; margin-top:10px'>Owns all policy and code that<br />Nautobot does not, and<br />records approvals.</div>")]
      style 69 fill:#162436,stroke:#0f1925,color:#ffffff
    end

    62-. "<div>Notifies, when intent changes</div><div style='font-size: 70%'>[Webhook, HTTPS]</div>" .->64
    64-. "<div>Reads intent from</div><div style='font-size: 70%'>[REST or GraphQL]</div>" .->62
    64-. "<div>Passes intent to</div><div style='font-size: 70%'>[In process]</div>" .->65
    65-. "<div>Passes checked intent to</div><div style='font-size: 70%'>[In process]</div>" .->66
    66-. "<div>Opens a pull request in</div><div style='font-size: 70%'>[HTTPS]</div>" .->69

  end
```

<!-- /c4:ExporterComponents -->

| It does | It does not |
| :-- | :-- |
| Read intent with an account that can only read | Write to Nautobot |
| Refuse rules without an owner or a reason (NET-05) | Judge whether a rule is wise |
| Write the same input always as the same text, so that a comparison shows only real changes | Deploy anything |
| Open a pull request | Approve one |

If it fails, no new network change is proposed. Nothing that is in force changes.

**Not verified:** that Nautobot's interface gives everything that is needed from Rust. This is risk R11.

The only code that exists today is `xtask`, which checks this repository.
