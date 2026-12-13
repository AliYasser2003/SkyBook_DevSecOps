# SkyBook Security

## 1. Scope

This document records security controls and security-related engineering work across:

- The primary SkyBook application.
- AWS infrastructure.
- Kubernetes workloads.
- CI/CD workflows.
- Container supply-chain security.
- Supporting EC2 infrastructure.
- AWS identity and access management.
- Security monitoring and notification processing.

Security claims should be supported by source code, configuration, completed scans, deployed resource evidence, or test results.

## 2. Secure Application Development

The primary SkyBook backend includes application-level security mechanisms such as:

- Password hashing with bcrypt.
- JWT-based authentication.
- Role-based administrative authorization.
- Request validation.
- Helmet security headers.
- CORS configuration.
- Rate limiting.
- Database transaction handling for booking operations.

### Frontend and Reverse Proxy

The React frontend uses Nginx within the frontend container.

Nginx provides:

- React frontend delivery.
- Reverse-proxy routing for API requests under `/api/`.
- Internal forwarding to the backend Kubernetes Service.

The reverse-proxy configuration should be reviewed alongside Kubernetes Service names, ports, and application routing rules.

### Application Security Practices

- Protect authentication and authorization endpoints.
- Validate user-supplied input.
- Store passwords using secure password hashing.
- Protect JWT secrets.
- Restrict administrative operations through role-based authorization.
- Avoid exposing database credentials or sensitive application information.
- Use database transactions for operations involving booking and seat reservation.

Never publish authentication tokens, database passwords, JWT secrets, or other credentials.

## 3. CI/CD Security Workflow

GitHub Actions integrates automated security checks into application delivery.

### Security Tools

| Tool | Security Area | Purpose |
|---|---|---|
| Gitleaks | Secret scanning | Detect exposed credentials in repository content |
| Semgrep | SAST | Identify potential source-code security issues |
| OWASP ZAP | DAST | Test application behavior for common web vulnerabilities |
| Trivy | Vulnerability scanning | Scan filesystem dependencies and container images |
| CycloneDX | SBOM | Generate software component inventories |
| Cosign | Image signing | Sign container images using keyless signing |
| npm audit | Dependency security | Identify known dependency vulnerabilities |

### CI Workflow

The configured CI workflow includes:

1. Backend automated tests.
2. JavaScript syntax validation.
3. npm dependency audit.
4. Docker image build.
5. Trivy filesystem scan.
6. Trivy image scan.
7. CycloneDX SBOM generation.
8. Gitleaks scanning.
9. Semgrep analysis.
10. OWASP ZAP baseline testing against a temporary local application environment.
11. AWS OIDC identity verification on pushes to `main`.

Previously completed CI runs were reported as passing. Review actual completed GitHub Actions runs before publishing a current pass status.

### CD Workflow

The deployment workflow includes:

- AWS authentication through GitHub OIDC.
- Container image build and scanning.
- SBOM generation.
- Amazon ECR image publication.
- Keyless Cosign signing.
- Deployment through a CodeBuild-hosted GitHub Actions runner.
- Helm validation and deployment.
- Kubernetes rollout and health verification.

Deployment requires the AWS environment and associated permissions to be available.

### Workflow Status Interpretation

- A completed successful check is a pass.
- A completed unsuccessful check is a failure.
- An in-progress check is not a result.
- A skipped check is not a failure.
- A configured workflow does not prove that it has successfully executed.

AWS OIDC verification is restricted to the appropriate push event in the configured workflow. A skipped pull-request OIDC check should not be reported as a failed authentication test.

## 4. AWS Identity and Access Management

### IAM Roles and Policies

The repository contains IAM configuration for AWS services and application workloads.

Relevant areas include:

- EKS cluster and node roles.
- Application workload permissions.
- Lambda execution permissions.
- EC2 instance profiles.
- GitHub OIDC trust relationships.
- CloudFormation-created IAM resources.
- Security-group and resource permissions.

Apply least-privilege permissions and avoid unnecessary wildcard permissions.

### GitHub OIDC

The deployment workflow uses GitHub OIDC for AWS authentication.

This avoids storing long-lived AWS access keys in GitHub secrets.

Review:

- IAM trust relationships.
- Allowed repository identity.
- Branch or environment conditions.
- Required IAM permissions.
- Successful workflow execution.

### Kubernetes Workload Identity

The SkyBook backend uses a Kubernetes service account associated with an IAM role through IAM Roles for Service Accounts (IRSA).

This provides application workload access to authorized AWS services, including the documented notification and secrets-related integrations.

Workload permissions should be restricted to the operations required by the backend.

### AWS IAM Identity Center

The independent infrastructure implementation includes:

- IAM Identity Center configuration.
- Permission set creation.
- AWS account assignments.
- User assignments.
- AWS CLI SSO configuration.
- Account and role selection during CLI authentication.

The captured evidence includes an AdministratorAccess permission set assigned to a user.

This demonstrates administrative access configuration rather than a least-privilege permission design.

Purpose-specific permission sets should be used for operational roles.

Do not publish account IDs, personal email addresses, user identifiers, or sensitive identity information in public screenshots.

## 5. Network and Infrastructure Protection

### Primary SkyBook Infrastructure

The primary application architecture includes the following security boundaries:

- Public application traffic entry.
- AWS WAF Web ACL.
- Application Load Balancer.
- Kubernetes Ingress and Service routing.
- Frontend and backend workloads.
- Nginx API reverse-proxy routing.
- Private database connectivity.
- Kubernetes ingress and egress controls.
- IAM-based workload permissions.

### AWS WAF

The reviewed WAF Terraform configuration contains:

- A rate-based blocking rule.
- Managed rule groups with COUNT override actions.

The rate-based rule is configured to block traffic exceeding its defined threshold.

Managed rule groups using COUNT override actions record matching requests without actively blocking them.

Verify the active Web ACL association and rule behavior before describing the deployed protection state.

### Security Groups and NetworkPolicies

The repository includes infrastructure and Kubernetes network-security configuration.

Relevant controls include:

- ALB security-group relationships.
- Private database security groups.
- Kubernetes NetworkPolicies.
- Backend ingress and egress restrictions.
- Namespace security labels.
- Workload resource controls.

Validate these controls against the active AWS environment and Kubernetes cluster.

## 6. Kubernetes and Container Security

### Kubernetes Security

The repository contains Kubernetes security-related configuration, including:

- Kubernetes NetworkPolicies.
- Namespace security labels.
- ResourceQuota.
- LimitRange.
- External Secrets integration.
- Service-account permissions.
- Application workload isolation.

### Workload Security

The documented security configuration includes:

- Non-root container execution.
- Read-only root filesystem settings.
- RuntimeDefault seccomp configuration.
- Container resource requests and limits.
- Namespace-level security configuration.
- Kubernetes RBAC permissions.

Validate the actual workload manifests and active pod security contexts when recording deployment status.

### Container Supply-Chain Security

The CI/CD workflow integrates:

- Docker image building.
- Trivy filesystem scanning.
- Trivy container image scanning.
- CycloneDX SBOM generation.
- Cosign keyless image signing.

A generated SBOM or signing configuration is not proof of successful signature verification unless the corresponding result is available.

## 7. Secrets Management

The primary application integrates with controlled secret-management mechanisms.

The repository includes:

- AWS Secrets Manager.
- External Secrets Operator.
- Kubernetes Secrets.
- Local environment configuration through `.env`.

### Security Requirements

- Never commit real `.env` files.
- Never publish database passwords.
- Never expose AWS access keys.
- Never paste JWT secrets into documentation.
- Restrict secret access using IAM permissions.
- Rotate exposed credentials immediately.
- Use example placeholders in configuration documentation.

The documented External Secrets integration synchronizes AWS secrets into Kubernetes for application consumption.

## 8. Supporting AWS Security Monitoring

The independent CloudFormation environment includes additional AWS security-monitoring components.

### Amazon Inspector

Amazon Inspector provides EC2 vulnerability visibility.

The supporting environment includes Inspector resource-coverage configuration.

The captured Inspector evidence showed two virtual machines, with zero scanning and two not scanning at the captured moment.

This evidence represents resource inventory and monitoring configuration, not completed vulnerability scans or clean vulnerability results.

### Amazon EventBridge

EventBridge is included in the supporting security notification design.

Its role is to receive and route relevant AWS events.

The captured evidence includes the default event bus and configured managed rules.

### Amazon SNS

SNS provides notification distribution for security-related events.

The captured evidence showed:

- Two confirmed email subscriptions.
- One pending confirmation.

A pending subscription must be confirmed before it can receive notifications.

### Security Notification Flow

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
       Email Subscription
```

The intended purpose is to provide security-event visibility through notification delivery.

### Security Monitoring Evidence

The captured configuration demonstrates the supporting monitoring components. Successful end-to-end notification delivery should be recorded separately when validated.

## 9. Logging and Security Visibility

### Primary EKS Environment

The primary application includes CloudWatch-based monitoring and logging configuration.

Documented components include:

- CloudWatch Agent configuration.
- EKS node and pod telemetry.
- Application and system logging.
- CloudWatch dashboards.
- Notification-worker alarms.

### Supporting EC2 Logging Pipeline

The separate CloudFormation environment includes centralized web-server logging.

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
| Amazon S3 | Log archival |

This is the supporting EC2 infrastructure logging pipeline, separate from the primary EKS application monitoring configuration.

### Logging Security

Review:

- Log-group retention.
- S3 bucket permissions.
- Encryption configuration.
- Firehose delivery status.
- Access policies.
- Sensitive information in application logs.

## 10. Findings and Remediation

For every completed security scan, record:

| Field | Required information |
|---|---|
| Date | Scan execution date |
| Workflow | Workflow name and run ID |
| Tool | Security tool and version |
| Target | Application, filesystem, image, or infrastructure |
| Result | Completed status |
| Severity | Finding counts by severity |
| Exclusions | Documented exclusions and false positives |
| Remediation | Corrective action |
| Retest | Verification of remediation |
| Evidence | Report or workflow URL |

Do not claim zero vulnerabilities based only on a configured scanning tool.

## 11. Compliance Boundaries

This project demonstrates security engineering practices and AWS security controls.

It is not a formal GDPR, HIPAA, or PCI-DSS certification.

Compliance discussions should be limited to documented technical controls, supporting evidence, identified gaps, and potential improvements.

The use of security tools does not automatically establish regulatory compliance.

## 12. Security Status Definitions

Use these definitions throughout the repository:

- **Configured:** Security configuration exists in code or infrastructure definitions.
- **Implemented:** The functionality or control exists in the application or infrastructure.
- **Deployed:** The control is active in the target environment.
- **Tested:** A completed test validates the intended behavior.
- **Planned:** The capability has not yet been implemented.

Every deployed or tested security claim should reference supporting evidence.

## 13. Security Evidence

Store evidence in the existing repository structure.

Recommended evidence includes:

- Completed GitHub Actions security workflows.
- Semgrep reports.
- OWASP ZAP reports.
- Gitleaks results.
- Trivy reports.
- SBOM artifacts.
- Cosign verification evidence.
- GitHub OIDC trust configuration.
- IAM role and policy configuration.
- Kubernetes NetworkPolicy evidence.
- WAF association and rule configuration.
- Inspector scan results.
- EventBridge configuration.
- SNS subscription status.
- CloudWatch logging configuration.

Before publishing evidence, remove credentials, account identifiers, email addresses, personal information, and other sensitive values.

## 14. Future Security Improvements

Potential future improvements include:

- More granular IAM permission sets.
- Complete least-privilege workload identity.
- Automated image signature verification.
- Additional Kubernetes admission controls.
- Expanded runtime security monitoring.
- Security incident response exercises.
- Improved vulnerability remediation tracking.
- Tested disaster recovery and resilience procedures.
- Advanced security integration across independently deployed Azure microservices.

These improvements should be classified as planned until implemented and validated.
