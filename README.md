# The Keycloak Journey - Code Examples

Code repository for the e-book **The Keycloak Journey: From Authentication Chaos to Enterprise IAM**, covering Keycloak 26.8.2.

Each directory maps to a chapter in the book. The examples follow the story of **Mediterranean Holdings**, a fictional corporation whose subsidiaries progressively adopt Keycloak as their centralized identity platform.

## Repository Structure

### Part I -- The Problem and Discovery

| Directory | Chapter | Description |
|-----------|---------|-------------|
| [`ch02/`](ch02/) | Getting to Know Keycloak | JavaScript frontend (Mediterranean Digital) authenticating via `keycloak-js`. Realm export. |
| [`ch03/`](ch03/) | Proof of Concept | Four applications, three teams: Digital frontend (JS + keycloak-js), Digital backend (Quarkus OIDC), Finance (Python + Flask + Authlib), Logistics (Spring Boot + SAML2). |

### Part II -- Building the Foundation

| Directory | Chapter | Description |
|-----------|---------|-------------|
| [`ch04/`](ch04/) | The First Infrastructure | VM deployment: PostgreSQL, TLS, hostname, systemd, HAProxy (3 VMs). Application manifests. [OpenShift guide](ch04/final/openshift/guide/) with validated RHBK config. |
| [`ch05/`](ch05/) | The Shared Environment and the SSO Surprise | Kubernetes deployment: Keycloak Operator, cert-manager TLS, PostgreSQL StatefulSet, namespace configuration. SSO discovery. |
| [`ch06/`](ch06/) | Who Can Do What | RBAC: realm roles, client roles, unified-roles client scope. Digital frontend (JS) and backend (Quarkus) enforcement. Realm export. |
| [`ch07/`](ch07/) | Authorization Scales | Groups, Mediterranean Health (.NET 10), GBAC, SAML roles. Health and Logistics apps. Realm export. |
| [`ch08/`](ch08/) | Each Token in Its Place | Service Accounts (Client Credentials), OAuth2 Scopes, composite roles, Full Scope Allowed, token security. Finance (Flask) app. Realm export. |
| [`ch09/`](ch09/) | Bringing Everyone In | User Federation (LDAP/AD), Identity Providers (Entra ID, Google). First production go-live. Realm export. |
| [`ch10/`](ch10/) | Making It Ours | Themes and branding: login, account, email templates. Theme deployment. Realm export. |
| [`ch11/`](ch11/) | Friction by Design | Authentication flows, MFA (OTP), Step-up Authentication (ACR/LoA). Realm export. |

### Part III -- Advanced Security and Customization

| Directory | Chapter | Description |
|-----------|---------|-------------|
| [`ch12/`](ch12/) | When Roles Are Not Enough | Authorization Services: resources, scopes, policies, permissions. Evaluation API. Realm export. |
| [`ch13/`](ch13/) | When Configuration Is Not Enough | SPIs: Custom User Storage, Authenticator (geo-velocity), Event Listener. Realm export. |
| [`ch14/`](ch14/) | The Night Shift | Offline Tokens, Token Exchange V2, FAPI 1.0 Baseline. Realm export. |
| [`ch15/`](ch15/) | Watching the Watchers | Observability: metrics, events, Event Listener SPI for audit/SIEM, Grafana dashboards. Realm export. |

### Part IV -- Operations and Scale

| Directory | Chapter | Description |
|-----------|---------|-------------|
| [`ch16/`](ch16/) | The Enterprise Path | Hybrid multi-realm architecture (Organizations + separate realms). Identity Brokering. Three realm exports. |
| [`ch17/`](ch17/) | Running the Platform | KeycloakRealmImport CR, Admin REST API automation, upgrade procedures, backup/recovery. Kubernetes manifests, automation scripts. Three realm exports. |
| [`ch18/`](ch18/) | What If This Goes Down? | HA single-cluster, Infinispan Server 15 cross-site, multi-site architecture. Kubernetes manifests, custom Containerfile. Three realm exports. |
| [`ch19/`](ch19/) | Keeping It Alive | Multi-site operations: fencing, recovery, health checks, sizing, upgrade procedures. Kubernetes manifests, operational scripts. Three realm exports. |

From Chapter 3 onwards, each chapter provides a `starter/` directory (before integration) and a `final/` directory (after all steps) where applicable.

## General Prerequisites

| Software | Version | Notes |
|----------|---------|-------|
| Keycloak | 26.8.2 (community) | For local development and Kubernetes deployment. |
| OpenJDK | 17, 21, or 25 | 21 recommended. 25 required for ZIP distribution. |
| Node.js | 22+ LTS | For JavaScript examples. |
| Python | 3.12+ | For Flask examples (Chapter 3+). |
| .NET | 10 | For ASP.NET Core examples (Chapter 7+). |
| Podman | Latest | Container runtime. Used from Chapter 3 onwards. |
| Maven | 3.9+ | For Java examples. Wrapper (`mvnw`) included in each project. |
| Kubernetes | 1.30+ | For Chapter 5 onwards. |
| Helm | 3.x | For cert-manager installation. |

Chapter-specific prerequisites and quick start instructions are in each chapter's README.

## OpenShift Users

Organizations using Red Hat OpenShift and Red Hat Build of Keycloak (RHBK) can follow the [OpenShift deployment guide](ch04/final/openshift/guide/) in Chapter 4. The guide includes validated YAML manifests and screenshots for deploying RHBK via the OperatorHub on OpenShift.

## About the Book

Mediterranean Holdings is a fictional company with subsidiaries in e-commerce (Digital), financial services (Finance), logistics (Logistics), corporate services (Corporate), insurance (Insurance), and healthcare (Health). The book follows their journey from fragmented, homegrown authentication to a mature identity platform built on Keycloak. Each chapter introduces Keycloak capabilities through the real problems the company faces, not as a feature reference.

**Target product:** Keycloak 26.8.2 (community edition)

**Author:** Marcelo Sales

## License

See [LICENSE](LICENSE).
