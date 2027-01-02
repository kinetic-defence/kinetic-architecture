/*
 * C4 model of KINETIC: a target design, not a record of what is built.
 * Each container belongs to one layer group. "OwnCode" marks what this project
 * would write itself. Every view has a fixed key and is embedded in arc42/.
 */
workspace "KINETIC" "Open-source defence in depth in seven layers: Kernel, Identity, Network, Edge, Telemetry, Intent, Control." {

    !identifiers hierarchical

    configuration {
        scope softwaresystem
    }

    model {
        user = person "User" "Uses the protected applications."
        engineer = person "Engineer" "Proposes changes to policy, network intent and code."
        approver = person "Approver" "Reviews and approves changes. Not the person who proposed them."
        analyst = person "Security analyst" "Receives alerts and leads the response."
        repairer = person "Named repairer" "One of two to five people who may use the out-of-band road."

        workloads = softwareSystem "Protected workloads" "The applications and data that KINETIC protects." {
            tags "External"
        }
        devices = softwareSystem "Network devices" "Switches, routers and other firewalls that KINETIC configures." {
            tags "External"
        }
        cloud = softwareSystem "Cloud platforms" "Networks, security groups and accounts that KINETIC provisions." {
            tags "External"
        }
        destinations = softwareSystem "External services" "Named destinations that workloads may reach." {
            tags "External"
        }
        orgSignIn = softwareSystem "Sign-in service of the organisation" "Holds the everyday accounts of people." {
            tags "External"
        }
        people = softwareSystem "List of people" "The organisation's own record of who works there." {
            tags "External"
        }
        workstation = softwareSystem "Administrator workstation" "A Linux computer with an identity in its TPM. Runs a SPIRE agent and Tetragon." {
            tags "External"
        }

        kinetic = softwareSystem "KINETIC" "Verifies, limits, watches and governs access to the protected workloads." {
            !adrs adr
            properties {
                // The notes are in arc42/ and layers/. Their frontmatter does not suit !docs.
                "structurizr.inspection.model.softwaresystem.documentation" "ignore"
            }
            group "1. Edge" {
                gateway = container "Edge gateway" "Terminates TLS, filters requests and limits rates." "Envoy, Coraza"
                idp = container "Everyday identity provider" "Signs people in to applications and to the private network. Opens no management interface." "Keycloak"
                manage = container "Management entrance" "Lets a person through to a management interface only together with a listed device." "Envoy"
                idpAdmin = container "Privileged identity provider" "Signs administrators in with hardware keys. Shares nothing with the everyday one." "Keycloak, second installation"
                directory = container "Privileged directory" "Holds the separate accounts of administrators." "LDAP, product not chosen"
                access = container "Private access" "The only daily path towards management interfaces." "NetBird"
                egress = container "Outbound proxy" "Lets each workload reach its own named destinations only." "Envoy"
                nac = container "Network access control" "Admits wired and wireless clients." "FreeRADIUS"
                islandDoor = container "Out-of-band tunnel" "Lets listed computers in, and is invisible to others. Depends on no other part." "WireGuard"
                islandConsole = container "Out-of-band consoles" "Opens and records consoles when the normal road is down. Stores no password of a console." "Apache Guacamole"
            }
            group "2. Identity" {
                spireRoot = container "SPIRE root server" "Holds the root of trust and certifies one server per cluster." "SPIRE"
                spireServer = container "SPIRE cluster server" "Issues short-lived identities in its own cluster." "SPIRE, Controller Manager"
                spireAgent = container "SPIRE agent" "Proves node and workload, and delivers identities locally." "SPIRE"
                spireDevices = container "SPIRE device server" "Issues identities to listed workstations, in a trust domain that no workload accepts." "SPIRE"
                secrets = container "Secrets store" "Holds secrets that an identity cannot replace, and signs images." "OpenBao"
            }
            group "3. Control" {
                proxy = container "Service proxy" "Mutual TLS, tokens and decisions, where a call crosses a cluster border." "Envoy" {
                    listener = component "TLS listener" "Accepts only callers with a valid certificate from the trust domain." "Envoy TLS transport"
                    jwt = component "Token check" "Refuses missing, expired or forged user tokens." "Envoy JWT filter"
                    rbac = component "Service allowlist" "Refuses services that are not on the list." "Envoy RBAC filter"
                    authz = component "Decision request" "Asks the policy engine, and refuses if it does not answer." "Envoy ext_authz filter"
                    router = component "Router" "Passes the request to the application on the same host." "Envoy router"
                }
                mesh = container "Service mesh" "The fallback: lets only listed callers connect inside a cluster. The called service checks the proof." "Cilium, Envoy"
                opa = container "Policy engine" "Decides requests that depend on users or data, and refuses suspended identities." "Open Policy Agent"
            }
            group "4. Network" {
                cilium = container "Cluster network" "Default deny at L3/L4, and encryption between nodes." "Cilium, eBPF"
                firewall = container "Zone firewall" "Refuses every connection between zones that is not listed." "OPNsense"
                inspection = container "Attack detection" "Compares chosen traffic at the zone borders with known attack patterns." "Suricata, on the firewall"
            }
            group "5. Kernel" {
                scanners = container "Build checks" "Find secrets and vulnerabilities in a proposed change." "Gitleaks, Trivy"
                signer = container "Release signing" "Asks for a signature, and records contents and origin of a release." "cosign, Trivy"
                admission = container "Admission control" "Refuses unsigned images and unsafe settings." "Kyverno"
                tetragon = container "Runtime enforcement" "Watches and blocks processes, files and connections." "Tetragon, eBPF"
                hosts = container "Host image" "Immutable operating system of virtual machines and cluster nodes. Replaced, not changed. Limits every program." "Kairos, SELinux or AppArmor"
            }
            group "6. Telemetry" {
                zeek = container "Network sensor" "Records metadata at zone boundaries." "Zeek"
                hubble = container "Flow observer" "Records flows between workloads." "Hubble"
                collector = container "Telemetry collector" "Reads logs and metrics on every node, removes secrets and sends the rest on." "OpenTelemetry Collector"
                sender = container "Telemetry sender" "Proves to the Telemetry zone which node is calling." "Envoy"
                entrance = container "Telemetry entrance" "Accepts listed senders only, and records refusals." "Envoy"
                intake = container "Telemetry gateway" "Receives accepted events, and passes them on to the stores." "OpenTelemetry Collector"
                metrics = container "Metrics store" "Keeps numbers over time." "VictoriaMetrics"
                logs = container "Log store" "Keeps every event, and lets no sender or reader delete one." "VictoriaLogs"
                rules = container "Alert rules" "Asks both stores the questions in the alert rules, and reports what is wrong." "vmalert"
                router = container "Alert routing" "Groups alerts, drops repeats and chooses who is told." "Alertmanager"
                dashboards = container "Dashboards" "Reads both stores and draws dashboards. Raises no alerts." "Perses"
                siem = container "Event correlation" "Joins security events into one story, where needed." "Wazuh"
                push = container "Alert push" "Shows alerts on the phones of people." "ntfy, own server"
                chat = container "Team messages" "Brings correlated alerts and approvals to people." "Mattermost"
                backup = container "Backup store" "Accepts new copies, and lets no sender delete old ones." "restic, append-only"
                suspender = container "Suspension controller" "Reads alerts, and signs the list of suspended identities. Can only take trust away." "Rust, not written yet" {
                    tags "OwnCode"
                }
                decoys = container "Decoys" "Look real and open nothing, so each touch is an alarm. False services only if a trial shows that they help." "Own false credentials, OpenCanary, Cowrie"
            }
            group "7. Intent" {
                nautobot = container "Network source of truth" "Owns sites, devices with their owners, prefixes and L4 firewall intent, and reports drift." "Nautobot, Firewall Models, Golden Config" {
                    tags "SourceOfTruth"
                }
                exporter = container "Intent exporter" "Turns saved network intent into a reviewable, fixed version." "Rust, not written yet" {
                    tags "OwnCode"
                    fetch = component "Reader" "Reads the intent and generated rules from Nautobot." "Rust" {
                        tags "OwnCode"
                    }
                    lint = component "Rule checker" "Refuses rules without an owner or a reason." "Rust" {
                        tags "OwnCode"
                    }
                    propose = component "Proposer" "Writes a fixed version and opens a pull request." "Rust" {
                        tags "OwnCode"
                    }
                }
                gaps = container "Gap console" "Compares the requirements with what runs, and shows every gap. Only reads." "Rust, own code" {
                    tags "OwnCode"
                }
                midpoint = container "Identity governance" "Owns the identities of people and AI agents, their roles, owners and end dates." "midPoint" {
                    tags "SourceOfTruth"
                }
                git = container "Policy source of truth" "Owns all policy and code that Nautobot does not, and records approvals." "Forgejo" {
                    tags "SourceOfTruth"
                }
                registry = container "Artefact registry" "Holds signed images and policy bundles." "Forgejo packages"
                pipeline = container "Test runners" "Check proposed changes. Hold no secret, and cannot sign or deploy." "Forgejo Runner"
                releaser = container "Release runners" "Build approved versions and have them signed. Cannot deploy." "Forgejo Runner"
                deployer = container "Deploy runners" "Apply approved versions, each to one target. Cannot build or sign." "Forgejo Runner"
                batfish = container "Network validation" "Checks reachability and shadowed rules before deployment." "Batfish"
                ansible = container "Host and device deployment" "Applies configuration to devices, and to hosts without Kairos." "Ansible"
                tofu = container "Cloud deployment" "Applies cloud networks, security groups and virtual machines." "OpenTofu"
                gitops = container "Cluster deployment" "Pulls signed policy into its own cluster and corrects drift." "Flux"
                seed = container "Temporary seed" "Builds and signs the first images outside the zones, and is then destroyed." "Forgejo, Forgejo Runner, OpenBao"
                tester = container "Resilience tests" "Try known techniques and remove parts. Test environment only." "Atomic Red Team, Chaos Mesh"
                attacker = container "Autonomous attacker" "Looks for ways in that nobody listed. Closed range only." "ARTEX, Strix"
            }

            // Request path
            gateway -> idp "Passes sign-ins to" "OIDC"
            gateway -> opa "Asks whether an identity is suspended" "gRPC, ext_authz"
            opa -> suspender "Fetches the signed list of suspended identities from" "HTTPS"
            gateway -> proxy.listener "Forwards accepted requests to" "HTTPS, mTLS"
            proxy.listener -> proxy.jwt "Then" "In process"
            proxy.jwt -> proxy.rbac "Then" "In process"
            proxy.rbac -> proxy.authz "Then" "In process"
            proxy.authz -> opa "Asks for a decision from" "gRPC, ext_authz"
            proxy.authz -> proxy.router "Then" "In process"
            proxy.router -> workloads "Passes allowed requests to" "HTTP, local"
            proxy -> spireAgent "Gets certificates from" "SDS, Unix socket"
            gateway -> spireAgent "Gets certificates from" "SDS, Unix socket"
            egress -> spireAgent "Gets certificates from" "SDS, Unix socket"
            proxy.jwt -> idp "Gets the keys that check user tokens from" "HTTPS"
            sender -> spireAgent "Gets certificates from" "SDS, Unix socket"
            workloads -> secrets "Read their own secrets from" "HTTPS"
            workloads -> spireAgent "Get tokens for a call, and the keys that check one, from" "Workload API, Unix socket"
            workloads -> opa "Ask about users, data and suspensions" "HTTP, local"
            spireAgent -> spireServer "Attests to and gets identities from" "gRPC"
            spireServer -> spireRoot "Gets its signing certificate from" "gRPC"
            tetragon -> workloads "Watches and blocks processes in" "eBPF"
            cilium -> workloads "Limits connections of" "eBPF"
            cilium -> mesh "Hands calls with HTTP rules to" "eBPF"
            mesh -> workloads "Passes allowed calls to" "HTTP"
            admission -> workloads "Admits or refuses" "Admission webhook"
            hosts -> workloads "Runs and limits" "Linux, SELinux or AppArmor"
            proxy -> egress "Sends outbound calls through" "HTTPS, mTLS"
            egress -> destinations "Forwards allowed traffic to" "HTTPS"
            nac -> devices "Admits clients on" "RADIUS"
            firewall -> inspection "Sends chosen traffic through" "Divert socket, local"
            firewall -> egress "Gets updates and attack patterns through" "HTTPS"

            // Policy path
            access -> idp "Verifies who joins with" "OIDC"
            access -> manage "Carries administrators to" "WireGuard"
            manage -> spireAgent "Gets certificates from" "SDS, Unix socket"
            manage -> opa "Asks about person, device and suspension" "gRPC, ext_authz"
            manage -> idpAdmin "Passes sign-ins to, and gets keys that check tokens from" "OIDC"
            manage -> nautobot "Lets administrators through to" "HTTPS, mTLS"
            manage -> git "Lets engineers and approvers through to" "HTTPS, mTLS"
            manage -> midpoint "Lets administrators through to" "HTTPS, mTLS"
            manage -> secrets "Lets administrators through to" "HTTPS, mTLS"
            manage -> dashboards "Lets analysts through to" "HTTPS, mTLS"
            manage -> gaps "Lets administrators through to" "HTTPS, mTLS"
            idpAdmin -> directory "Checks administrators against" "LDAPS"
            idp -> idpAdmin "Signs its own administrators in with" "OIDC"

            // Identity governance
            idp -> egress "Reaches the sign-in service of the organisation through" "HTTPS"
            midpoint -> egress "Reads people, and changes everyday accounts, through" "HTTPS"
            midpoint -> directory "Prepares and closes, but cannot open, accounts in" "LDAPS"
            midpoint -> idp "Manages the clients of AI agents in" "HTTPS"
            suspender -> midpoint "Reads who belongs to whom from" "HTTPS, read only"
            suspender -> metrics "Reads the state of alerts from" "HTTPS, read only"
            suspender -> git "Reads approved reauthorisations from" "HTTPS, read only"

            // Out-of-band road. Depends on nothing above.
            islandDoor -> islandConsole "Lets listed computers through to" "HTTPS"
            islandConsole -> firewall "Opens the console of" "Serial or management port"
            islandConsole -> hosts "Opens the console of" "Serial or management port"
            islandConsole -> devices "Opens the console of" "Serial or management port"
            islandDoor -> entrance "Reports every connection to" "OTLP, mTLS"
            islandConsole -> entrance "Reports every sign-in and copies recordings to" "OTLP, mTLS"

            nautobot -> exporter.fetch "Notifies, when intent changes" "Webhook, HTTPS"
            exporter.fetch -> nautobot "Reads intent from" "REST or GraphQL"
            exporter.fetch -> exporter.lint "Passes intent to" "In process"
            exporter.lint -> exporter.propose "Passes checked intent to" "In process"
            exporter.propose -> git "Opens a pull request in" "HTTPS"
            git -> pipeline "Hands proposed changes to" "HTTPS, polled by the runner"
            pipeline -> scanners "Runs" "CLI"
            pipeline -> batfish "Tests rendered configuration with" "API"
            git -> releaser "Hands approved versions to" "HTTPS, polled by the runner"
            releaser -> signer "Runs" "CLI"
            signer -> secrets "Asks for signatures from" "HTTPS"
            releaser -> registry "Stores signed artefacts in" "OCI, HTTPS"
            git -> deployer "Hands approved versions to" "HTTPS, polled by the runner"
            deployer -> registry "Fetches and verifies signed versions from" "OCI, HTTPS"
            deployer -> secrets "Gets short-lived credentials from" "HTTPS"
            deployer -> ansible "Runs" "CLI"
            deployer -> tofu "Runs" "CLI"
            nautobot -> secrets "Reads device credentials at run time from" "HTTPS"
            releaser -> hosts "Builds" "OCI image"
            tofu -> hosts "Creates virtual machines from" "Cloud or hypervisor API"
            ansible -> devices "Configures" "SSH, NETCONF"
            ansible -> firewall "Configures, and compares daily" "HTTPS"
            ansible -> inspection "Applies attack patterns and exceptions to" "HTTPS"
            nautobot -> devices "Compares intended with actual configuration of" "SSH, NETCONF"
            tofu -> cloud "Provisions" "Cloud APIs"
            gitops -> registry "Pulls and verifies signed policy from" "OCI, HTTPS"
            gitops -> cilium "Applies network policy to" "Kubernetes API"
            gitops -> tetragon "Applies runtime policy to" "Kubernetes API"
            gitops -> admission "Applies admission policy to" "Kubernetes API"
            gitops -> gateway "Applies routes and WAF rules to" "Kubernetes API"
            gitops -> proxy "Applies the service allowlist to" "Kubernetes API"
            gitops -> mesh "Applies HTTP rules to" "Kubernetes API"
            gitops -> egress "Applies allowed destinations to" "Kubernetes API"
            gitops -> opa "Applies request policy to" "Kubernetes API"
            gitops -> spireServer "Applies workload registrations to" "Kubernetes API"
            gitops -> hosts "Upgrades cluster nodes to" "Kubernetes API"

            // Start and rebuild. The seed is temporary, so it is not in the reference environment.
            seed -> hosts "Builds and signs the first version of" "OCI image"
            seed -> git "Hands over all definitions, with their history, to" "Git, HTTPS"

            // Tests of the design. Never in production, so not in the reference environment.
            gitops -> tester "Schedules" "Kubernetes API"
            gitops -> decoys "Places, and builds again after each use," "Kubernetes API"
            tofu -> attacker "Creates and destroys the host of" "Cloud or hypervisor API"
            tester -> workloads "Attacks a test copy of" "Various"
            attacker -> workloads "Attacks an invented copy of" "Various"

            // Telemetry
            hubble -> cilium "Reads flows from" "gRPC"
            hubble -> collector "Writes flows for" "JSON, local file"
            tetragon -> collector "Writes events for" "JSON, local file"
            hosts -> collector "Writes refusals of SELinux or AppArmor for" "Audit log, local file"
            gateway -> collector "Writes WAF events for" "JSON, local file"
            egress -> collector "Writes refused destinations for" "JSON, local file"
            idp -> collector "Writes sign-in events for" "JSON, local file"
            idpAdmin -> collector "Writes sign-in events for" "JSON, local file"
            manage -> collector "Writes refused administrators for" "JSON, local file"
            gaps -> git "Reads requirements and exceptions from" "HTTPS, read only"
            gaps -> logs "Reads the results of tests, and settings, from" "HTTPS, read only"
            gaps -> metrics "Reads states from" "HTTPS, read only"
            hosts -> collector "Writes its own settings for" "JSON, local file"
            suspender -> collector "Writes suspensions for" "JSON, local file"
            decoys -> collector "Write each touch for" "JSON, local file"
            proxy -> collector "Writes refused calls for" "JSON, local file"
            nac -> collector "Writes admission decisions for" "Local file"
            opa -> collector "Writes decisions for" "JSON, local file"
            firewall -> entrance "Sends refused connections to" "Syslog, TLS"
            inspection -> entrance "Sends alerts to" "Syslog, TLS"
            zeek -> intake "Writes metadata for" "JSON, local file"
            collector -> tetragon "Collects metrics from" "HTTP"
            collector -> cilium "Collects metrics from" "HTTP"
            collector -> sender "Passes logs and metrics to" "OTLP, local"
            sender -> entrance "Sends logs and metrics to" "OTLP, mTLS"
            entrance -> intake "Passes accepted events to" "OTLP, local"
            tofu -> entrance "Creates the machine and places the certificate of" "Cloud or hypervisor API"
            intake -> metrics "Writes metrics to" "OTLP, HTTPS"
            intake -> logs "Writes logs and events to" "OTLP, HTTPS"
            intake -> siem "Hands security events to" "JSON, local file"
            dashboards -> metrics "Queries" "HTTPS"
            dashboards -> logs "Queries" "HTTPS"
            rules -> metrics "Queries, and keeps the state of alerts in" "HTTPS"
            rules -> logs "Queries" "HTTPS"
            rules -> router "Reports alerts to" "HTTP, local"
            router -> push "Sends alerts to" "Webhook, HTTPS"
            push -> egress "Asks to wake iPhones through, without the text" "HTTPS"
            gitops -> collector "Applies configuration to" "Kubernetes API"
            gitops -> sender "Applies configuration to" "Kubernetes API"
            siem -> chat "Sends alerts to" "Webhook, HTTPS"
            nautobot -> backup "Sends copies to" "HTTPS"
            secrets -> backup "Sends copies to" "HTTPS"
            git -> backup "Sends copies to" "HTTPS"
        }

        user -> kinetic.gateway "Uses applications through" "HTTPS"
        engineer -> workstation "Works at" "Hardware key"
        workstation -> kinetic.access "Connects through" "WireGuard"
        workstation -> kinetic.manage "Shows its certificate and the person's sign-in to" "HTTPS, mTLS"
        workstation -> kinetic.spireDevices "Proves itself, and gets its identity from" "gRPC, TPM"
        workstation -> kinetic.entrance "Sends events to, through private access" "OTLP, mTLS"
        approver -> kinetic.directory "Switches on privileged accounts in" "LDAPS"
        kinetic.egress -> orgSignIn "Forwards sign-ins and changes of accounts to" "HTTPS"
        kinetic.egress -> people "Forwards questions to" "HTTPS"
        repairer -> kinetic.islandDoor "Connects through" "WireGuard, own line"
        repairer -> kinetic.islandConsole "Repairs through" "Password and one-time code"
        kinetic.islandConsole -> analyst "Warns by itself, on every touch" "Mobile network"
        engineer -> kinetic.nautobot "Changes network intent in" "HTTPS"
        engineer -> kinetic.git "Proposes changes in" "Git, HTTPS"
        approver -> kinetic.git "Approves changes in" "HTTPS"
        kinetic.push -> analyst "Notifies" "HTTPS"
        kinetic.chat -> analyst "Notifies" "HTTPS"
        workloads -> kinetic.proxy "Call the outside through" "HTTP, local"
        workloads -> kinetic.mesh "Call services in the same cluster through" "HTTP"
        kinetic.zeek -> devices "Receives mirrored traffic from" "Port mirror"

        reference = deploymentEnvironment "Reference" {
            // Each zone asks its own copy of OPA, so its connections are kept in groups.
            all = deploymentGroup "All"
            atEdge = deploymentGroup "Edge decisions"
            atApp = deploymentGroup "Application decisions"
            list = deploymentGroup "Suspension list"
            edgeZone = deploymentNode "Edge zone" "The only zone that the internet can reach." "Small cluster on Kairos nodes" "" 2 {
                containerInstance kinetic.gateway "reference.all,reference.atEdge"
                containerInstance kinetic.egress "reference.all"
                containerInstance kinetic.manage "reference.all,reference.atEdge"
                containerInstance kinetic.opa "reference.atEdge,reference.list"
                containerInstance kinetic.access "reference.all"
            }
            borders = deploymentNode "Zone borders" "All traffic between zones passes here. One machine takes over from the other." "A pair of OPNsense machines" "" 2 {
                containerInstance kinetic.firewall "reference.all"
                containerInstance kinetic.inspection "reference.all"
            }
            appZone = deploymentNode "Application zone" "Where the protected applications run." "Workload cluster on Kairos nodes" "" 3 {
                deploymentNode "Every node" "Agents that enforce and observe." "Kubernetes DaemonSets" {
                    containerInstance kinetic.cilium "reference.all"
                    containerInstance kinetic.mesh "reference.all"
                    containerInstance kinetic.tetragon "reference.all"
                    containerInstance kinetic.spireAgent "reference.all"
                    containerInstance kinetic.hubble "reference.all"
                    containerInstance kinetic.collector "reference.all,reference.atApp"
                    containerInstance kinetic.sender "reference.all"
                }
                deploymentNode "Cluster services" "The same base, with these agents, also runs in the edge and platform clusters." "Kubernetes Deployments" {
                    containerInstance kinetic.admission "reference.all"
                    containerInstance kinetic.gitops "reference.all,reference.atApp"
                    containerInstance kinetic.spireServer "reference.all"
                }
                deploymentNode "Application pod" "One application, with its own proxy where it needs one." "Kubernetes Pod" {
                    softwareSystemInstance workloads "reference.all,reference.atApp"
                    containerInstance kinetic.proxy "reference.all,reference.atApp"
                    containerInstance kinetic.opa "reference.atApp,reference.list"
                }
            }
            platformZone = deploymentNode "Platform zone" "Roots of trust and sources of truth." "Platform cluster on Kairos nodes" "" 3 {
                containerInstance kinetic.idp "reference.all"
                containerInstance kinetic.idpAdmin "reference.all"
                containerInstance kinetic.directory "reference.all"
                containerInstance kinetic.nac "reference.all"
                containerInstance kinetic.spireRoot "reference.all"
                containerInstance kinetic.spireDevices "reference.all"
                containerInstance kinetic.secrets "reference.all"
                containerInstance kinetic.nautobot "reference.all"
                containerInstance kinetic.midpoint "reference.all"
                containerInstance kinetic.suspender "reference.all,reference.list"
                containerInstance kinetic.exporter "reference.all"
                containerInstance kinetic.gaps "reference.all"
                containerInstance kinetic.git "reference.all"
                containerInstance kinetic.registry "reference.all"
            }
            deployZone = deploymentNode "Deployment zone" "The only zone that may change devices and clouds." "Kairos virtual machines" {
                deploymentNode "Test hosts" "Replaced after each job." "Kairos virtual machines" {
                    containerInstance kinetic.pipeline "reference.all"
                    containerInstance kinetic.scanners "reference.all"
                    containerInstance kinetic.batfish "reference.all"
                }
                deploymentNode "Release hosts" "Build and sign approved versions. Replaced after each job." "Kairos virtual machines" {
                    containerInstance kinetic.releaser "reference.all"
                    containerInstance kinetic.signer "reference.all"
                }
                deploymentNode "Deploy hosts" "One target for each job. Replaced after each job." "Kairos virtual machines" {
                    containerInstance kinetic.deployer "reference.all"
                    containerInstance kinetic.ansible "reference.all"
                    containerInstance kinetic.tofu "reference.all"
                }
            }
            telemetryZone = deploymentNode "Telemetry zone" "Receives. Opens connections only to deliver alerts." "Kairos virtual machines" {
                containerInstance kinetic.zeek "reference.all"
                containerInstance kinetic.entrance "reference.all"
                containerInstance kinetic.intake "reference.all"
                containerInstance kinetic.metrics "reference.all"
                containerInstance kinetic.logs "reference.all"
                containerInstance kinetic.rules "reference.all"
                containerInstance kinetic.router "reference.all"
                containerInstance kinetic.dashboards "reference.all"
                containerInstance kinetic.siem "reference.all"
                containerInstance kinetic.push "reference.all"
                containerInstance kinetic.chat "reference.all"
                containerInstance kinetic.backup "reference.all"
            }
            adminDesk = deploymentNode "Desk of an administrator" "Outside the zones. Installed again from a signed image at any time." "Linux computer with a TPM" {
                softwareSystemInstance workstation "reference.all"
            }
            island = deploymentNode "Out-of-band island" "Outside the zones: own line, firewall, clock and accounts." "One small machine" {
                containerInstance kinetic.islandDoor "reference.all"
                containerInstance kinetic.islandConsole "reference.all"
            }
        }
    }

    views {
        systemContext kinetic "Context" "KINETIC, its people and the systems around it." {
            include *
            autoLayout tb
        }
        container kinetic "Containers" "Every component, grouped by layer." {
            include *
            autoLayout lr
        }
        container kinetic "EdgeLayer" "The parts of the Edge layer and what they touch." {
            include user workstation kinetic.gateway kinetic.idp kinetic.access kinetic.manage kinetic.egress kinetic.nac kinetic.proxy destinations devices orgSignIn
            exclude "kinetic.proxy -> kinetic.idp"
            autoLayout lr
        }
        container kinetic "PrivilegedAccess" "How an administrator reaches a management interface." {
            include engineer approver workstation kinetic.access kinetic.manage kinetic.opa kinetic.idpAdmin kinetic.directory kinetic.spireDevices kinetic.nautobot kinetic.git kinetic.secrets kinetic.midpoint kinetic.dashboards kinetic.gaps
            exclude "engineer -> kinetic.git"
            exclude "engineer -> kinetic.nautobot"
            exclude "approver -> kinetic.git"
            exclude "kinetic.nautobot -> kinetic.secrets"
            autoLayout lr
        }
        container kinetic "OutOfBand" "The road that works when everything else is down." {
            include repairer analyst kinetic.islandDoor kinetic.islandConsole kinetic.firewall kinetic.hosts devices kinetic.entrance
            exclude "kinetic.firewall -> kinetic.entrance"
            autoLayout lr
        }
        container kinetic "Governance" "Who says that a person or an AI agent exists, and who says that it is trusted now." {
            include approver people orgSignIn kinetic.egress kinetic.midpoint kinetic.directory kinetic.idp kinetic.idpAdmin kinetic.suspender kinetic.opa kinetic.metrics kinetic.git
            exclude "approver -> kinetic.git"
            autoLayout lr
        }
        container kinetic "GapConsole" "Where the console that shows the gaps gets its answers." {
            include engineer workstation kinetic.manage kinetic.gaps kinetic.git kinetic.logs kinetic.metrics kinetic.intake kinetic.entrance kinetic.sender kinetic.collector kinetic.hosts
            exclude "engineer -> kinetic.git"
            exclude "kinetic.manage -> kinetic.git"
            exclude "kinetic.manage -> kinetic.collector"
            exclude "workstation -> kinetic.entrance"
            autoLayout lr
        }
        container kinetic "IdentityLayer" "How identities and secrets are issued." {
            include kinetic.gateway kinetic.proxy kinetic.egress kinetic.spireAgent kinetic.spireServer kinetic.spireRoot kinetic.spireDevices workstation kinetic.secrets kinetic.deployer kinetic.signer kinetic.nautobot kinetic.gitops kinetic.sender workloads
            exclude "kinetic.proxy -> workloads"
            exclude "workloads -> kinetic.proxy"
            exclude "kinetic.gitops -> kinetic.sender"
            exclude "kinetic.gateway -> kinetic.proxy"
            exclude "kinetic.proxy -> kinetic.egress"
            exclude "kinetic.gitops -> kinetic.gateway"
            exclude "kinetic.gitops -> kinetic.proxy"
            exclude "kinetic.gitops -> kinetic.egress"
            autoLayout lr
        }
        container kinetic "ControlLayer" "How one service decides about a request." {
            include kinetic.gateway kinetic.proxy kinetic.mesh kinetic.opa kinetic.spireAgent workloads kinetic.gitops kinetic.egress kinetic.idp kinetic.suspender
            exclude "kinetic.idp -> kinetic.egress"
            autoLayout lr
        }
        container kinetic "NetworkLayer" "What limits connections inside and between zones." {
            include kinetic.cilium kinetic.mesh kinetic.firewall kinetic.inspection workloads devices kinetic.hubble kinetic.gitops kinetic.ansible kinetic.zeek kinetic.nac
            autoLayout lr
        }
        container kinetic "KernelLayer" "What is checked before software runs, and while it runs." {
            include kinetic.pipeline kinetic.scanners kinetic.releaser kinetic.signer kinetic.secrets kinetic.registry kinetic.admission kinetic.tetragon kinetic.hosts workloads kinetic.gitops kinetic.tofu kinetic.seed
            exclude "workloads -> kinetic.secrets"
            autoLayout lr
        }
        container kinetic "TelemetryLayer" "How signals reach a person, and copies reach the backup store." {
            include kinetic.gateway kinetic.idp kinetic.proxy kinetic.tetragon kinetic.cilium kinetic.hubble kinetic.zeek kinetic.firewall kinetic.inspection kinetic.collector kinetic.sender kinetic.entrance kinetic.intake kinetic.metrics kinetic.logs kinetic.rules kinetic.router kinetic.dashboards kinetic.siem kinetic.push kinetic.chat analyst kinetic.backup kinetic.nautobot kinetic.secrets kinetic.git kinetic.suspender kinetic.decoys
            exclude "kinetic.gateway -> kinetic.idp"
            exclude "kinetic.gateway -> kinetic.proxy"
            exclude "kinetic.proxy -> kinetic.idp"
            exclude "kinetic.nautobot -> kinetic.secrets"
            autoLayout lr
        }
        container kinetic "IntentLayer" "How a change is proposed, approved and applied." {
            include engineer approver kinetic.nautobot kinetic.exporter kinetic.git kinetic.registry kinetic.pipeline kinetic.releaser kinetic.deployer kinetic.batfish kinetic.ansible kinetic.tofu kinetic.gitops kinetic.seed kinetic.tester kinetic.attacker workloads kinetic.firewall devices cloud
            autoLayout lr
        }
        component kinetic.proxy "ProxyComponents" "The checks inside the service proxy, in order." {
            include kinetic.gateway kinetic.proxy.listener kinetic.proxy.jwt kinetic.proxy.rbac kinetic.proxy.authz kinetic.proxy.router kinetic.opa kinetic.idp workloads
            exclude "kinetic.gateway -> kinetic.idp"
            autoLayout lr
        }
        component kinetic.exporter "ExporterComponents" "The one program that this project would write for the controls." {
            include kinetic.nautobot kinetic.exporter.fetch kinetic.exporter.lint kinetic.exporter.propose kinetic.git
            autoLayout lr
        }
        dynamic kinetic "Request" "One user request, from the edge to the application." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            user -> kinetic.gateway "Opens the application"
            kinetic.gateway -> kinetic.idp "Passes the sign-in on"
            kinetic.gateway -> kinetic.proxy "Forwards the request over mutual TLS"
            kinetic.proxy -> kinetic.opa "Asks whether this user may do this"
            kinetic.proxy -> workloads "Passes the allowed request"
            autoLayout lr
        }
        dynamic kinetic "AdminRequest" "An administrator opens a management interface." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            workstation -> kinetic.access "Joins the private network with an everyday sign-in"
            workstation -> kinetic.manage "Opens Nautobot, and shows the certificate of the device"
            kinetic.manage -> kinetic.idpAdmin "Passes the privileged sign-in on"
            kinetic.idpAdmin -> kinetic.directory "Checks the separate account"
            kinetic.manage -> kinetic.opa "Asks about person, device and suspension"
            kinetic.manage -> kinetic.nautobot "Passes the allowed request"
            autoLayout lr
        }
        dynamic kinetic "Suspend" "An identity left its role, and is refused at its next request." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            kinetic.rules -> kinetic.metrics "Keeps the alerts of two different sources"
            kinetic.suspender -> kinetic.metrics "Reads both alerts"
            kinetic.suspender -> kinetic.midpoint "Reads which other identities belong to it"
            kinetic.opa -> kinetic.suspender "Fetches the new signed list within seconds"
            kinetic.gateway -> kinetic.opa "Asks about the next request, and gets a refusal"
            approver -> kinetic.git "Approves the reauthorisation later"
            kinetic.suspender -> kinetic.git "Reads the approval, and takes the identity off the list"
            autoLayout lr
        }
        dynamic kinetic "InternalCall" "One call between two services in the same cluster." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            kinetic.gitops -> kinetic.mesh "Applied the list of callers and paths earlier"
            workloads -> kinetic.spireAgent "The web service gets a token that is valid for the stock service only"
            workloads -> kinetic.mesh "It asks for the stock level, and shows the token"
            kinetic.mesh -> workloads "Lets the call through to the stock service, if the caller is listed"
            workloads -> kinetic.opa "The stock service checks the token, and asks whether the caller is suspended"
            autoLayout lr
        }
        dynamic kinetic "IdentityIssue" "How a service gets its certificate." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            kinetic.spireServer -> kinetic.spireRoot "Gets a signing certificate for this cluster"
            kinetic.gitops -> kinetic.spireServer "Registers which workload gets which name"
            kinetic.proxy -> kinetic.spireAgent "Asks who am I"
            kinetic.spireAgent -> kinetic.spireServer "Proves the node, and requests the identity"
            kinetic.proxy -> kinetic.spireAgent "Receives a certificate that expires in hours"
            autoLayout lr
        }
        dynamic kinetic "OutboundCall" "One call from an application to an outside service." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            workloads -> kinetic.proxy "Calls an outside service"
            kinetic.proxy -> kinetic.egress "Forwards the call over mutual TLS"
            kinetic.egress -> destinations "Connects, if this service may use this destination"
            kinetic.egress -> kinetic.collector "Reports a refused destination"
            autoLayout lr
        }
        dynamic kinetic "FirewallPropose" "A firewall change, from intent to approval." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            engineer -> kinetic.nautobot "Saves a new rule"
            kinetic.nautobot -> kinetic.exporter "Notifies"
            kinetic.exporter -> kinetic.nautobot "Reads the intent"
            kinetic.exporter -> kinetic.git "Opens a pull request with a fixed version"
            kinetic.git -> kinetic.pipeline "Starts the checks"
            kinetic.pipeline -> kinetic.batfish "Tests the rendered rules"
            approver -> kinetic.git "Approves that version"
            autoLayout lr
        }
        dynamic kinetic "FirewallDeploy" "A firewall change, from approval to device." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            kinetic.git -> kinetic.deployer "Starts the deployment of that version"
            kinetic.deployer -> kinetic.secrets "Gets a credential for this job"
            kinetic.deployer -> kinetic.ansible "Deploys that version"
            kinetic.ansible -> kinetic.firewall "Configures the firewall"
            kinetic.ansible -> kinetic.firewall "Compares later, and reports drift"
            autoLayout lr
        }
        dynamic kinetic "SoftwareBuild" "A new version, from proposal to signed artefact." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            engineer -> kinetic.git "Proposes a change"
            kinetic.git -> kinetic.pipeline "Starts the checks"
            kinetic.pipeline -> kinetic.scanners "Looks for secrets and vulnerabilities"
            approver -> kinetic.git "Approves the change"
            kinetic.git -> kinetic.releaser "Starts the build of the approved version on a clean machine"
            kinetic.releaser -> kinetic.signer "Records contents and origin"
            kinetic.signer -> kinetic.secrets "Requests a signature"
            kinetic.releaser -> kinetic.registry "Stores the signed artefact"
            autoLayout lr
        }
        dynamic kinetic "SoftwareDeploy" "A new version, from the registry to the running program." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            kinetic.gitops -> kinetic.registry "Pulls it and verifies the signature"
            kinetic.gitops -> kinetic.admission "Applies policy in the cluster"
            kinetic.admission -> workloads "Admits the signed image"
            autoLayout lr
        }
        dynamic kinetic "AlertFlow" "One blocked action, from the kernel to a person." {
            properties {
                "mermaid.sequenceDiagram" "true"
            }
            kinetic.tetragon -> workloads "Blocks a shell in a web service"
            kinetic.tetragon -> kinetic.collector "Writes the event"
            kinetic.hubble -> kinetic.collector "Writes the related flows"
            kinetic.collector -> kinetic.sender "Passes both on, without secrets"
            kinetic.sender -> kinetic.entrance "Sends them over mutual TLS"
            kinetic.entrance -> kinetic.intake "Passes them on, because the sender is listed"
            kinetic.intake -> kinetic.logs "Keeps them as evidence"
            kinetic.intake -> kinetic.siem "Hands them over for correlation"
            kinetic.siem -> kinetic.chat "Raises one correlated alert"
            kinetic.chat -> analyst "Notifies a named person"
            autoLayout lr
        }
        deployment kinetic reference "DeploymentWorkloads" "Reference environment: the zones that carry user traffic." {
            include reference.edgeZone reference.borders reference.appZone
            exclude "kinetic.gitops -> *"
            exclude "kinetic.collector -> *"
            exclude "kinetic.gateway -> kinetic.collector"
            exclude "kinetic.egress -> kinetic.collector"
            exclude "kinetic.manage -> kinetic.collector"
            exclude "workloads -> kinetic.proxy"
            autoLayout lr
        }
        deployment kinetic reference "DeploymentManagement" "Reference environment: the zones that govern and watch." {
            include reference.platformZone reference.deployZone reference.telemetryZone reference.adminDesk reference.island
            exclude "kinetic.exporter -> kinetic.nautobot"
            autoLayout lr
        }
        styles {
            element "Element" {
                color #ffffff
            }
            element "Person" {
                shape person
                background #162436
            }
            element "Software System" {
                background #1d4ed8
            }
            element "Container" {
                background #1d4ed8
            }
            element "Component" {
                background #1d4ed8
            }
            element "SourceOfTruth" {
                background #162436
                shape cylinder
            }
            element "External" {
                background #475569
            }
            element "Deployment Node" {
                color #162436
            }
            element "Group" {
                color #475569
            }
            element "OwnCode" {
                background #0f766e
            }
        }
    }
}
