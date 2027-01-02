---
type: note
scope: Architecture
subject: "KINETIC layer 7, Intent: source of truth and automation"
artifact: layer
status: proposed
owner: "@atterdag"
concepts: [defence-in-depth, intent]
tags: [architecture, kinetic]
sources:
  - "[Capirca: releases](https://github.com/google/capirca/releases)"
  - "[Nautobot Firewall Models: overview](https://docs.nautobot.com/projects/firewall-models/en/latest/user/app_overview/)"
  - "[Nautobot Firewall Models: Capirca](https://docs.nautobot.com/projects/firewall-models/en/latest/user/capirca/)"
  - "[Nautobot Golden Config: overview](https://docs.nautobot.com/projects/golden-config/en/latest/user/app_overview/)"
  - "[GitLab: merge request approvals](https://docs.gitlab.com/user/project/merge_requests/approvals/)"
  - "[Nautobot: webhooks](https://docs.nautobot.com/projects/core/en/stable/user-guide/platform-functionality/webhook/)"
date: 2026-12-24
---

# I — Intent

**Layer 7: Source of truth and automation.** Is the policy right, and still in place?

## Purpose

Hold what should exist, change it only through tests and approval, and report any difference.

**New to this?** [The idea explained](../arc42/08-concepts-explained.md#policy-as-code-and-gitops). **In the design:** [the parts of this layer, drawn](../arc42/05-building-block-view.md#intent).

## Projects

| | Project | Purpose here | Licence | Choice |
| :-: | :-- | :-- | :-- | :-- |
|  | [Nautobot](https://docs.nautobot.com/) | Source of truth for the network, devices with their owners, and L4 firewall intent. Reports drift | Apache-2.0, also for the apps Firewall Models, Golden Config and SSoT | Initial |
|  | [midPoint](https://docs.evolveum.com/midpoint/) | Source of truth for people and AI agents: role, owner and end date. Can close privileged access, and cannot open it ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md)) | EUPL-1.2 | Added |
| <a href="https://git-scm.com/"><img src="../assets/logos/git.svg" alt="Git logo" height="32"></a> | [Git](https://git-scm.com/) | Source of truth for all other policy | GPL-2.0 | Initial |
| <a href="https://forgejo.org/"><img src="../assets/logos/forgejo.svg" alt="Forgejo logo" height="32"></a> | [Forgejo](https://forgejo.org/) | Hosts Git, records approvals, runs the pipeline and stores signed artefacts ([ADR-0012](../adr/0012-host-git-pipeline-and-registry-with-forgejo.md)) | GPL-3.0 | Added |
|  | [GitLab](https://docs.gitlab.com/) | Takes the place of Forgejo where an environment already runs it, under conditions ([ADR-0020](../adr/0020-allow-gitlab-in-place-of-forgejo.md)) | **Mixed, see limits.** Source MIT, enterprise parts not open source | Added, as an alternative |
| <a href="https://fluxcd.io/"><img src="../assets/logos/flux.svg" alt="Flux logo" height="32"></a> | [Flux](https://fluxcd.io/) | Pulls signed policy into each cluster and corrects drift ([ADR-0011](../adr/0011-deploy-to-clusters-with-flux.md)) | Apache-2.0 | Added |
|  | [Batfish](https://batfish.org/) | Checks reachability and shadowed rules before deployment, on supported platforms | Apache-2.0 | Initial |
|  | [Ansible](https://docs.ansible.com/) | Configures devices, and hosts that do not run Kairos | GPL-3.0 | Initial |
| <a href="https://opentofu.org/"><img src="../assets/logos/opentofu.svg" alt="OpenTofu logo" height="32"></a> | [OpenTofu](https://opentofu.org/) | Provisions cloud networks, security groups and virtual machines | MPL-2.0 | Initial |
|  | [Atomic Red Team](https://github.com/redcanaryco/atomic-red-team) | Tries known attack techniques, one at a time. Test environment only | MIT | Added |
|  | [Chaos Mesh](https://chaos-mesh.org/) | Stops parts and cuts connections on purpose. Test environment only | Apache-2.0 | Added |
|  | [ARTEX](https://github.com/BaaRai/ARTEX), the BaaRai fork | Autonomous attacker. **Closed range only, see limits** | AGPL-3.0 | Added |
|  | [Strix](https://github.com/usestrix/strix) | Second autonomous attacker, for applications. Closed range only | Apache-2.0 | Added |

The last four test the other layers, and never run in production ([ADR-0022](../adr/0022-test-every-layer-continuously-in-three-ways.md)).

The runners of Forgejo are in three groups: *test* holds no secret, *release* builds and signs, and *deploy* changes one target ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)).

Two parts are our own, in Rust:

- The **intent exporter** turns saved network intent into a pull request. It is designed in [section 5](../arc42/05-building-block-view.md#54-our-own-code-the-intent-exporter), and not written.
- The **gap console** compares the requirements with what runs, and shows every gap. It only reads. No listed project knows our requirements and our runway. The form that serves the whole platform is not written ([ADR-0040](../adr/0040-show-every-gap-between-the-architecture-and-what-runs-in-a-console-of-our-own.md)).

The [project list](README.md) explains the columns and why some logos are missing.

## Ownership

| Domain | Source of truth | Deployed by |
| :-- | :-- | :-- |
| Sites, devices, prefixes, VLANs, addresses | Nautobot | Ansible inventory, OpenTofu data |
| L4 firewall rules, NAT, zones, address and service objects | Nautobot, Firewall Models | Ansible |
| Intended device configuration and compliance | Nautobot, Golden Config, with templates in Git | Ansible |
| Attack patterns that Suricata uses, and exceptions from them | Git | Ansible |
| Cloud security groups | OpenTofu code in Git, with prefixes from Nautobot | OpenTofu |
| Cilium, Tetragon and Kyverno policy | Git | Flux |
| WAF rules, service allowlists, allowed destinations and OPA policy | Git | Flux |
| Host operating system images | Image definitions in Git | The pipeline builds, OpenTofu creates VMs, Flux upgrades cluster nodes |
| Workload identities | SPIRE registrations in Git | Flux |
| People, their roles and end dates | midPoint, fed by the organisation's list of people | midPoint |
| Privileged accounts | midPoint prepares and closes them | A second person opens them |
| AI agents, their owners and end dates | midPoint | midPoint, as clients in the everyday Keycloak |
| Devices of administrators, and their owners | Nautobot | Prepared by hand or by a tool |
| Who is suspended now | The signed list of the suspension controller. Its end is approved in Git | OPA fetches it |
| Requirements, and exceptions from them | Git | The gap console reads them |
| Emergency and out-of-band accounts | None, on purpose. Kept offline and on the island | By hand, by two people |
| Resilience tests, their targets and time limits | Git | Flux in the test environment, OpenTofu for the closed range |

## Requirements

None is implemented yet. INT-15 was [tried in part](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md#what-the-test-showed-on-30-december-2026) on throwaway containers: midPoint could close a privileged account in OpenLDAP, and not open one.

| ID | Requirement | How to verify |
| :-- | :-- | :-- |
| INT-01 | Every item has exactly one source of truth | Review the ownership table above |
| INT-02 | Every known system is in Nautobot | Compare with a network scan |
| INT-03 | Policy reaches production only through the pipeline | Find changes with no matching pipeline run |
| INT-04 | The pipeline deploys only an approved, exported version of the intent | Save an unapproved change in Nautobot and confirm that nothing deploys |
| INT-05 | Drift is reported within a day | Change a test device by hand |
| INT-06 | Nautobot is reached only through the access path, and stores no device credentials | Search Nautobot for stored secrets |
| INT-07 | A cluster applies only policy signed by the pipeline | Publish an unsigned bundle and confirm that nothing changes |
| INT-08 | A job that tests a proposed change has no secrets and no path to production, and leaves nothing behind | Print the environment and try to connect, from a test job. Look for its traces in the next one |
| INT-09 | Enforcement continues when Nautobot, Forgejo and Flux are down | Stop all three, and repeat one allowed and one refused request |
| INT-10 | Each row of the threat model has a test. It runs with every layer in place, and again without the first barrier. The next layer stops the attack or, where that layer is Telemetry, a person is told | Read the latest two results of each row |
| INT-11 | The closed range cannot reach another environment, or an internet address that is not listed | Try both from the attacker's host |
| INT-12 | A run of an autonomous attacker can be stopped without the help of the tool | Block its console, use the stop switch, and confirm that its traffic ends |
| INT-13 | The platform can be rebuilt from the seed and the backups, and afterwards refuses everything that the seed signed ([ADR-0023](../adr/0023-start-from-a-temporary-seed-and-rebuild-from-it.md)) | Rebuild it in isolation, and offer an image signed by the seed |
| INT-14 | When a person leaves, their accounts in both chains are closed in one run, and their AI agents with them, within a set time. The limit is not set yet ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md)) | Mark an invented person as leaving, and measure until every sign-in is refused |
| INT-15 | midPoint's own credentials cannot open privileged access, change a realm, a sign-in rule or a policy, or issue a token ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md), [ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)) | Try each directly against the directory and Keycloak |
| INT-16 | A run that would close too many accounts stops and asks ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md)) | Empty the list of people in a test, and run |
| INT-17 | An AI agent without an owner, or past its end date, gets no token ([ADR-0031](../adr/0031-govern-the-identities-of-people-and-ai-agents-with-midpoint.md)) | Remove the owner, and let the date pass |
| INT-18 | People who have access keep it while identity management is down ([ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)) | Stop midPoint and Nautobot, and sign in |
| INT-19 | Nobody has a standing administrator role in both identity and access management. Exceptions are written down ([ADR-0033](../adr/0033-separate-identity-management-from-access-management.md)) | Read the roles from the systems themselves, and compare |
| INT-20 | A proposed change passes the gates of the protected branch and cannot alter them, and only a person's approval counts ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)) | Propose a change that removes a check, and approve one as an AI agent |
| INT-21 | A deploy runner reaches only its own target, and can neither build nor sign ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)) | Try a second target, and ask OpenBao for a signature |
| INT-22 | A dependency that is new, too young or changed under the same version is stopped before the merge ([ADR-0037](../adr/0037-treat-every-change-as-hostile-until-it-has-passed-the-gates.md)) | Propose one of each |
| INT-23 | Every requirement has exactly one of five answers in the gap console, and a setting alone never counts as shown ([ADR-0040](../adr/0040-show-every-gap-between-the-architecture-and-what-runs-in-a-console-of-our-own.md)) | Switch one control off, hide the evidence of a second, and add a requirement in Git. The console shows a gap, "Not known", and the new requirement |

## When it fails

| Failure | Effect and response |
| :-- | :-- |
| Nautobot is down | Changes stop. **Enforcement continues** |
| Forgejo or its runners are down | Changes stop. Clusters keep the policy they have. Keep a reviewed emergency procedure |
| midPoint is down | Nobody new, and no leaver is closed automatically: do it by hand. **Everybody keeps working** |
| Flux is down in a cluster | Policy stays as it is, but drift is not corrected. Alert on it |
| A resilience test fails | Treat it as a finding, not as an outage. Restore the layer that was switched off, then repair the one that did not hold |
| An autonomous attacker leaves its targets | Cut the network of the range and destroy its hosts (INT-12). Find out why the range let it through |
| Batfish does not support a platform | Test in a lab instead, and record the gap |
| The gap console is down | Nobody sees the gaps in one place. **Every control and every alert continues** |
| The gap console is stolen | The thief gets a map of our weaknesses, and can change nothing. It is reached only through the management entrance |

## Limits

- Firewall Models covers L4, NAT and zones. It does not push configuration to devices.
- Capirca does not support FQDN or IP-range objects, and supports zones only for Palo Alto and Juniper SRX.
- Neither Capirca nor Batfish lists OPNsense, the firewall of [ADR-0028](../adr/0028-guard-the-zone-borders-with-opnsense-and-suricata.md). The intent exporter must write its rules as data for the Ansible collection, and Ansible's check mode looks for drift.
- Importing existing rules from devices is listed as future development.
- Nautobot's webhook fires when a change is saved, before approval. The intent exporter therefore proposes a fixed version, and never deploys.
- Forgejo holds three roles, so its administrators need close control.
- **GitLab is open core.** Its open-source code can record an approval but not require one. Requiring it needs the Premium tier, which is not open source ([ADR-0020](../adr/0020-allow-gitlab-in-place-of-forgejo.md)).
- Nautobot's apps and Jobs are Python, and Batfish's documented client is too. [ADR-0007](../adr/0007-write-our-own-code-only-in-rust.md) says how the Rust rule treats them.
- Capirca's latest release is from January 2023.
- **ARTEX is an attack tool with a record of misuse.** We found no independent review of the fork, and its own limits have had several flaws. Firewalls outside it set the border ([ADR-0022](../adr/0022-test-every-layer-continuously-in-three-ways.md)).
- An autonomous attacker that finds nothing proves nothing. Only the repeatable tests show that a control works.
- Atomic Red Team is mostly about hosts. Tests for Edge, Identity and Control come from their own requirements.

## Open questions

- Which firewall platforms must Capirca and Batfish support?
- Does OpenBao accept the sign-in tokens that Forgejo issues ([ADR-0012](../adr/0012-host-git-pipeline-and-registry-with-forgejo.md#verification))? An example was published in August 2026, and we have not repeated it.
- How do machines outside a cluster check a signature before they start? Flux and Kyverno read ours from Forgejo, and Kairos' own check does not. See [how the parts connect](../arc42/08-integration.md#1-one-signature-has-four-readers).
