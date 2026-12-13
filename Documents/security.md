# SkyBook — Security Testing and Validation

## 1. Overview

SkyBook integrates security practices throughout application development, AWS infrastructure, Kubernetes workloads, and CI/CD automation.

This document describes the security controls implemented across the project, the security tools integrated into GitHub Actions, and the validation evidence used to assess their operation.

The security implementation covers:

- Application security.
- Automated CI/CD security testing.
- Container and supply-chain security.
- AWS identity and access management.
- Network and infrastructure protection.
- Kubernetes workload security.
- Secrets management.
- AWS security monitoring and logging.

## 2. Automated CI/CD Security

GitHub Actions integrates automated security checks into the application development and delivery workflow.

### Integrated Security Tools

| Tool | Security Category | Purpose |
|---|---|---|
| npm audit | Dependency Security | Identifies known vulnerabilities in Node.js dependencies |
| Gitleaks | Secret Scanning | Detects exposed credentials and sensitive information |
| Semgrep | SAST | Analyzes application source code for potential security issues |
| Trivy | Vulnerability Scanning | Scans filesystem dependencies and Docker images |
| OWASP ZAP | DAST | Tests application behavior for common web vulnerabilities |
| CycloneDX | SBOM | Generates a Software Bill of Materials |
| Cosign | Supply-Chain Security | Performs keyless container image signing |

### CI Security Workflow

The configured GitHub Actions workflow integrates:

1. Backend automated tests.
2. JavaScript syntax validation.
3. npm dependency auditing.
4. Docker image building.
5. Trivy filesystem scanning.
6. Trivy container image scanning.
7. CycloneDX SBOM generation.
8. Gitleaks secret scanning.
9. Semgrep static analysis.
10. OWASP ZAP baseline testing against a temporary local application environment.
11. AWS OIDC identity verification on pushes to `main`.

### Security Pipeline

```text
             GitHub Repository
                     |
                     v
              GitHub Actions
                     |
          +----------+----------+
          |          |          |
          v          v          v
       Gitleaks   Semgrep    npm audit
          |          |          |
          +----------+----------+
                     |
                     v
                 Trivy
            Filesystem / Image
                     |
                     v
                OWASP ZAP
                DAST Testing
                     |
                     v
              CycloneDX SBOM
                     |
                     v
                Docker Image
                     |
                     v
                Amazon ECR
                     |
                     v
              Cosign Signing
```

### Continuous Deployment Security

The deployment workflow extends security practices into application delivery.

It includes:

- AWS authentication through GitHub OIDC.
- Container image building and scanning.
- SBOM generation.
- Amazon ECR image publication.
- Keyless Cosign image signing.
- Deployment through a CodeBuild-hosted GitHub Actions runner.
- Helm validation and Kubernetes deployment.
- Kubernetes rollout and health verification.

GitHub OIDC provides temporary AWS credentials through an IAM trust relationship instead of requiring long-lived AWS access keys in GitHub secrets.

### Validation and Results

The security tools are integrated into the GitHub Actions workflows.

Validation evidence includes:

- Completed workflow execution results.
- Gitleaks scan reports.
- Semgrep analysis reports.
- Trivy filesystem and image scan results.
- OWASP ZAP reports.
- npm audit results.
- Generated CycloneDX SBOM artifacts.
- Container image publishing results.
- Cosign signing and verification evidence.
- AWS OIDC authentication and deployment results.

Previously completed CI runs were reported as passing. Actual completed workflow runs and their reports should be linked when publishing individual security results.

A configured scanner, generated SBOM, or signing configuration should not be treated as proof of a successful scan or signature verification without its corresponding result.

## 3. Application Security

The primary SkyBook backend uses Node.js and Express and includes application-level security controls.

| Security Control | Implementation | Purpose |
|---|---|---|
| Password Protection | bcrypt | Secure password hashing |
| Authentication | JWT | Authenticated application access |
| Authorization | Role-based authorization | Restricts administrative operations |
| HTTP Security Headers | Helmet | Adds HTTP security headers |
| Cross-Origin Configuration | CORS | Controls cross-origin requests |
| Request Protection | Rate Limiting | Restricts excessive requests |
| Input Handling | Request Validation | Validates incoming application data |
| Database Operations | Transactions | Protects booking and seat-reservation operations |

### Frontend and Nginx Security

The React frontend runs inside a container using Nginx.

Nginx provides:

- React frontend delivery.
- Reverse-proxy routing for `/api/` requests.
- Internal forwarding to the backend Kubernetes Service.

This keeps frontend-to-backend API communication within the intended application routing architecture.

## 4. AWS Security and Identity Management

### AWS WAF

AWS WAF is integrated into the primary SkyBook application traffic architecture.

The reviewed configuration includes:

- A rate-based blocking rule.
- AWS managed rule groups.
- Web ACL association with the Application Load Balancer.

The rate-based rule uses a blocking action.

The managed rule groups use COUNT override actions, allowing matching requests to be recorded without actively blocking them.

### IAM Roles and Permissions

The project uses AWS IAM to control access for infrastructure, application workloads, and automation.

Relevant IAM components include:

- EKS cluster and node roles.
- Application workload permissions.
- Lambda execution roles.
- EC2 instance profiles.
- GitHub OIDC trust relationships.
- CloudFormation-created IAM resources.

### Kubernetes Workload Identity — IRSA

The SkyBook backend uses IAM Roles for Service Accounts (IRSA).

A Kubernetes service account is associated with an IAM role, allowing the backend to access authorized AWS services without embedding long-lived AWS credentials in the application.

### GitHub OIDC

The deployment workflow uses GitHub OIDC for AWS authentication.

The integration includes:

- GitHub identity provider configuration.
- IAM role trust relationships.
- Repository identity restrictions.
- Branch or environment conditions.
- Temporary AWS credential access.

### AWS IAM Identity Center

The independent AWS infrastructure implementation also includes IAM Identity Center configuration.

The work includes:

- Permission set creation.
- AWS account assignments.
- User assignments.
- AWS CLI SSO configuration.
- Account and role selection during CLI authentication.

The captured evidence includes an AdministratorAccess permission set assignment.

## 5. Kubernetes and Container Security

The primary application uses Kubernetes security configurations to support workload isolation and controlled resource consumption.

### Kubernetes Security Controls

The repository includes:

- Kubernetes NetworkPolicies.
- Namespace security labels.
- Kubernetes RBAC.
- Service-account permissions.
- External Secrets integration.
- ResourceQuota.
- LimitRange.
- Application workload isolation.

### Container Runtime Security

The documented workload configuration includes:

- Non-root container execution.
- Read-only root filesystem settings.
- RuntimeDefault seccomp configuration.
- Container resource requests and limits.
- Namespace-level security configuration.

These controls help restrict container privileges and establish resource boundaries.

### Container Supply-Chain Security

The CI/CD pipeline integrates:

- Docker image building.
- Trivy filesystem scanning.
- Trivy image scanning.
- CycloneDX SBOM generation.
- Cosign keyless image signing.

Together, these practices improve visibility into container dependencies and support image integrity verification.

## 6. Secrets Management

The primary application integrates AWS Secrets Manager with Kubernetes through External Secrets Operator.

The documented components include:

- AWS Secrets Manager.
- External Secrets Operator.
- Kubernetes Secrets.
- Local environment configuration through `.env`.

External Secrets Operator synchronizes configured AWS secrets into Kubernetes for application consumption.

### Secrets Security Practices

- Never commit real `.env` files.
- Never publish database passwords.
- Never expose AWS access keys.
- Protect JWT secrets.
- Restrict secret access through IAM permissions.
- Rotate exposed credentials.
- Use example placeholders in public configuration files.

## 7. AWS Security Monitoring

The independent CloudFormation infrastructure includes additional AWS security-monitoring components.

| AWS Service | Responsibility |
|---|---|
| Amazon Inspector | EC2 vulnerability visibility |
| Amazon EventBridge | Security-event routing |
| Amazon SNS | Security notification distribution |
| Amazon CloudWatch | Logs, metrics, and alarms |

### Security Notification Architecture

```text
        Amazon Inspector
                |
                v
           EventBridge
                |
                v
            Amazon SNS
                |
                v
         Email Notification
```

Amazon Inspector provides EC2 vulnerability visibility, EventBridge routes relevant AWS events, and SNS distributes notifications to configured email subscriptions.

### Monitoring Evidence

The supporting infrastructure evidence includes:

- Inspector resource coverage.
- EventBridge rules.
- SNS subscription configuration.
- CloudWatch monitoring and logging.

These components demonstrate the security-monitoring architecture. Successful end-to-end notification delivery and completed Inspector scans should be supported by their respective execution results.

## 8. Logging and Security Visibility

### Primary EKS Environment

The primary SkyBook application includes CloudWatch-based observability configuration.

Documented components include:

- CloudWatch Agent.
- EKS node and pod telemetry.
- Application and system logging.
- CloudWatch dashboards.
- Notification-worker alarms.

### Independent EC2 Infrastructure Logging

The separate CloudFormation implementation includes centralized logging for its private EC2 web servers.

```text
        Private EC2 Instances
                  |
                  v
           CloudWatch Agent
                  |
                  v
            CloudWatch Logs
                  |
                  v
          Amazon Data Firehose
                  |
                  v
               Amazon S3
```

| Component | Responsibility |
|---|---|
| CloudWatch Agent | Collects configured web-server logs |
| CloudWatch Logs | Centralized log ingestion |
| Amazon Data Firehose | Buffers and delivers log records |
| Amazon S3 | Long-term log archival |

This logging pipeline belongs to the independent EC2 infrastructure environment and is separate from the primary EKS application monitoring configuration.

## 9. Security Evidence

Security implementation and validation evidence is maintained in the repository.

Relevant evidence includes:

| Security Area | Evidence |
|---|---|
| CI/CD Security | GitHub Actions workflow results |
| Secret Scanning | Gitleaks reports |
| SAST | Semgrep reports |
| DAST | OWASP ZAP reports |
| Vulnerability Scanning | Trivy reports |
| Dependency Security | npm audit results |
| SBOM | CycloneDX artifacts |
| Image Signing | Cosign signing and verification results |
| AWS Authentication | GitHub OIDC trust configuration and workflow results |
| IAM | Roles, policies, and service-account configuration |
| WAF | Web ACL and rule configuration |
| Kubernetes Security | NetworkPolicies and workload security settings |
| Secrets Management | Secrets Manager and External Secrets configuration |
| AWS Security Monitoring | Inspector, EventBridge, and SNS evidence |
| Logging | CloudWatch, Firehose, and S3 configuration |

Before publishing evidence, remove credentials, AWS account identifiers, personal email addresses, user identifiers, and other sensitive information.

## 10. Future Security Improvements

Potential future improvements include:

- Automated container signature verification before deployment.
- More granular IAM permission policies.
- Additional Kubernetes admission controls.
- Expanded runtime security monitoring.
- Security incident-response exercises.
- Improved vulnerability remediation tracking.
- Additional automated security validation across deployment environments.
