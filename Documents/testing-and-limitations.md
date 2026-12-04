# Testing, Implementation Status, and Limitations

## 1. Purpose
This document records what was implemented, deployed, tested, and left incomplete. It prevents planned capabilities from being presented as completed outcomes.

## 2. Captured CI/CD Status
A GitHub pull-request screenshot showed:

| Workflow check | Captured status |
|---|---|
| Backend Tests and Security | In progress |
| DAST – OWASP ZAP | In progress |
| Gitleaks Secret Scanning | In progress |
| SAST – Semgrep | In progress |
| AWS OIDC Authentication | Skipped |

This is a point-in-time status. It does not prove that in-progress checks passed or failed. Add completed run results, dates, run IDs/URLs, and reports before recording final outcomes.

## 3. Test Results Register
Complete using actual results:

| Test area | Test performed | Result | Evidence |
|---|---|---|---|
| Backend | Automated backend tests | Pending verification | Workflow report |
| SAST | Semgrep | Pending verification | Completed scan |
| DAST | OWASP ZAP | Pending verification | Completed scan |
| Secrets | Gitleaks | Pending verification | Completed scan |
| Container security | Trivy, if run | Pending verification | Scan report |
| Deployment | Kubernetes rollout/health | Pending verification | kubectl output |
| Application | Flight search/booking smoke tests | Pending verification | Test evidence |
| Database | Connectivity and backup/restore | Pending verification | Evidence |
| Monitoring | Dashboard/alert validation | Pending verification | Evidence |

Replace “Pending verification” only after checking actual results. Record failures honestly and document remediation/retest.

## 4. Implementation Status Register
Use **Implemented**, **Deployed**, **Tested**, **Planned**, or **Not applicable**.

| Capability | Current documentation status | Required evidence |
|---|---|---|
| React frontend | Verify | Source and deployment |
| Express backend | Monolithic architecture | Source and deployed revision |
| MySQL database | Verify | Database configuration |
| Docker images | Verify | Build/image evidence |
| Amazon EKS | Verify | Cluster/workload evidence |
| Amazon ECR | Verify | Repository/image evidence |
| Terraform | Verify | Validate/plan/apply evidence |
| GitHub Actions security checks | Configured; results pending | Completed run |
| AWS OIDC authentication | Skipped in captured run | Trust configuration and successful run |
| OWASP ZAP / Semgrep / Gitleaks | Configured; results pending | Completed scan reports |
| Prometheus / Grafana | Verify | Dashboards and scrape evidence |
| WAF | Verify | Web ACL association and rules |
| Backup and recovery | Verify | Backup configuration and restore evidence |

## 5. Scope and Limitations
- The current application backend is monolithic Express, not microservices.
- Do not claim API Gateway or Cognito unless actually implemented.
- Do not claim successful AWS OIDC authentication based on a skipped check.
- Do not claim security scans passed while results are pending.
- Distinguish resources defined in templates from resources deployed and tested.
- Supporting AWS logging/security infrastructure belongs to the same capstone documentation, but is not automatically part of the live SkyBook request path.

## 6. Resilience and Recovery Testing
Record only tests actually performed. For each test, include objective, environment, procedure, expected behavior, observed result, recovery behavior, data impact, evidence, and follow-up actions. If no test has been completed, mark it planned.

## 7. Future Improvements
List actual outstanding work. Potential improvements include completing skipped/failed CI checks, automating deployment and rollback, expanding security/resilience testing, formalizing recovery objectives, improving observability/incident response, and considering microservices as a future evolution.

## 8. Final Review Checklist
- [ ] Every implemented claim is supported by code/configuration.
- [ ] Every deployed claim is supported by environment evidence.
- [ ] Every tested claim has a completed test result.
- [ ] Failed and skipped checks are reported honestly.
- [ ] Screenshots and reports are stored in `evidence/`.
- [ ] Secrets and sensitive account details are removed.
- [ ] Architecture diagrams match the actual deployment.
