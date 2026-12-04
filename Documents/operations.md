# SkyBook Operations Runbook

## 1. Purpose
This runbook covers local startup, infrastructure provisioning, Kubernetes operations, CI/CD, monitoring, backup/recovery, and safe teardown. Commands are examples: verify paths, AWS region, cluster name, namespace, and Terraform working directory first.

## 2. Prerequisites
Git, Docker, Docker Compose, AWS CLI, kubectl, Terraform, and Helm if used. Use an authorized AWS identity. Never put credentials in source files or committed configuration.

## 3. Local Application
```bash
git clone <REPOSITORY_URL>
cd <REPOSITORY_DIRECTORY>
docker compose up -d --build
docker compose ps
```
Use the repository's environment example and application-specific instructions. Verify actual frontend/backend URLs and health endpoints.

## 4. Infrastructure Provisioning
Review the Terraform root/module, account, region, variables, and workspace before applying:
```bash
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```
Run from the correct Terraform directory. Protect Terraform state because it may contain sensitive metadata.

## 5. Kubernetes Operations
```bash
aws eks update-kubeconfig --region <AWS_REGION> --name <EKS_CLUSTER>
kubectl get nodes
kubectl get pods -A
kubectl get services -n <NAMESPACE>
kubectl rollout status deployment/<DEPLOYMENT> -n <NAMESPACE>
```
For Helm-managed deployments:
```bash
helm list -n <NAMESPACE>
helm status <RELEASE> -n <NAMESPACE>
```
Use the deployment method already established in the repository.

## 6. CI/CD Operations
Review completed GitHub Actions runs before merging. Configured checks include backend tests/security, OWASP ZAP, Gitleaks, and Semgrep. In-progress or skipped checks are not successful results. Document the actual image build, ECR push, and EKS deployment steps from the active workflows. Do not claim AWS OIDC authentication if it is skipped or not configured.

## 7. Monitoring and Troubleshooting
Where configured, use Prometheus/Grafana for metrics and CloudWatch for AWS logs, metrics, and alarms.

```bash
kubectl get pods -n <NAMESPACE>
kubectl describe pod <POD_NAME> -n <NAMESPACE>
kubectl logs deployment/<DEPLOYMENT> -n <NAMESPACE> --tail=100
kubectl get events -n <NAMESPACE> --sort-by=.metadata.creationTimestamp
```

Incident procedure:
1. Identify affected functionality or component.
2. Check application health, pod status, events, and logs.
3. Check load-balancer target health and database connectivity.
4. Identify recent deployments or infrastructure changes.
5. Apply a controlled rollback or fix.
6. Verify recovery and record the incident.

## 8. Backup and Recovery
Record actual RDS backup retention, snapshot schedule, and restore procedure. Before restoring, identify the snapshot, target environment, recovery point, and data impact. Validate connectivity and data consistency afterward. Do not claim tested RPO/RTO values unless measured.

## 9. Teardown and Cost Control
Before destroying resources, confirm account, region, Terraform workspace/state, resources to be removed, snapshots/logs/evidence to preserve, and resources created outside Terraform. Review a destroy plan and obtain approval before removing shared or production resources.

```bash
terraform plan -destroy
terraform destroy
```
Run only from the correct Terraform directory and environment. Verify billable resources have been removed.

## 10. Operational Evidence
Store deployment logs, rollout results, health checks, backup evidence, monitoring screenshots, and teardown verification in `evidence/`.
