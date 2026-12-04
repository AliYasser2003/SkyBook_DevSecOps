# SkyBook Security

## 1. Scope
This document records security controls for the SkyBook application, AWS infrastructure, Kubernetes environment, and CI/CD workflows. A configured workflow is not proof of a successful security result.

## 2. Secure Development Workflow
The GitHub pull-request workflow is configured with these checks:

| Check | Tool | Purpose | Evidence required |
|---|---|---|---|
| Backend tests/security | GitHub Actions | Backend validation | Latest completed run |
| SAST | Semgrep | Source-code security analysis | Completed scan |
| DAST | OWASP ZAP | Dynamic web application testing | Target and completed scan |
| Secret scanning | Gitleaks | Detect committed secrets | Completed scan |
| AWS authentication | GitHub OIDC | Short-lived AWS credentials | Trust policy and successful run |

A captured PR screenshot showed four checks in progress and AWS OIDC authentication skipped. It does not establish pass/fail results. Replace this status with completed-run evidence.

## 3. Identity and Access Management
Document only IAM roles, policies, and trust relationships that exist. Attach IAM policy evidence, GitHub OIDC trust policy if configured, EKS workload identity/service-account configuration if used, and Kubernetes RBAC evidence. Apply least privilege. Never include access keys or secret values.

## 4. Network and Application Protection
Record actual evidence for VPC/subnet separation, security-group rules, load-balancer exposure, WAF association and enabled rules, application validation/authentication/authorization, and Kubernetes NetworkPolicies. Do not claim API Gateway, Cognito, or rate limiting unless implemented and validated.

## 5. Container and Kubernetes Security
Where implemented, document Docker image practices, ECR scanning, Trivy results, Kubernetes RBAC, service-account permissions, network policies, pod security settings, and image signing/provenance. Claim Cosign only if successfully configured and verified.

## 6. Secrets Management
Describe how secrets are supplied (for example, Secrets Manager, Kubernetes Secrets, or environment configuration). Never paste secret values into documentation or screenshots.

## 7. Findings and Remediation
For each completed scan, record date, workflow/run identifier, tool/version, target or image, severity summary, exclusions/false positives, remediation, and retest result.

## 8. Compliance
This documentation is not a GDPR, HIPAA, or PCI-DSS certification. Any compliance discussion must be presented as a limited control mapping with evidence and gaps, not as a compliance claim.

## 9. Status Definitions
- **Implemented:** exists in code/configuration.
- **Deployed:** active in the target environment.
- **Tested:** validated with a completed test and evidence.
- **Planned:** not yet implemented.

Link every tested claim to evidence.
