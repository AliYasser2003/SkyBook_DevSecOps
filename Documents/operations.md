# SkyBook Operations Runbook

## 1. Purpose

This runbook documents operational procedures for the primary SkyBook application and its independent AWS infrastructure simulation.

It covers:

- Local application startup.
- AWS authentication.
- Terraform provisioning.
- CloudFormation operations.
- Kubernetes deployment and troubleshooting.
- CI/CD operations.
- Monitoring and centralized logging.
- Backup and recovery.
- Cost control and safe infrastructure teardown.

Commands are examples. Verify the AWS account, region, profile, cluster name, namespace, repository paths, and Terraform working directory before executing them.

## 2. Prerequisites

### Local Tools

- Git
- Docker Engine
- Docker Compose v2
- AWS CLI
- kubectl
- Terraform
- Helm
- Python where required by supporting scripts

### AWS Access

Use an authorized AWS identity.

Never store AWS access keys, secret keys, session tokens, or populated environment files in the repository.

## 3. Local Application Operations

### Clone the Repository

```bash
git clone https://github.com/AliYasser2003/SkyBook_DevSecOps.git

cd SkyBook_DevSecOps
```

### Configure Environment Variables

```bash
cp .env.example .env
```

Configure local database credentials and the JWT secret.

Do not commit `.env` or real credentials.

### Start the Application

```bash
docker compose up -d --build

docker compose ps
```

### Inspect Application Logs

```bash
docker compose logs -f backend

docker compose logs -f db
```

### Stop the Application

```bash
docker compose down
```

To remove local database volume data:

```bash
docker compose down -v
```

**Warning:** This permanently removes the local database volume.

## 4. AWS CLI Authentication

The project includes AWS IAM Identity Center configuration evidence.

### Configure an SSO Profile

```bash
aws configure sso
```

Use the SSO session, start URL, SSO region, account, and permission set provided by the AWS administrator.

### Authenticate

```bash
aws sso login --profile <PROFILE_NAME>
```

### Verify Identity

```bash
aws sts get-caller-identity --profile <PROFILE_NAME>
```

### Verify Region

```bash
aws configure get region --profile <PROFILE_NAME>
```

Use the correct profile consistently when executing Terraform and AWS CLI commands.

An SSO login proves authentication, not authorization for every infrastructure operation.

## 5. Infrastructure Provisioning with Terraform

The primary SkyBook Terraform infrastructure is separated into:

- `terraform/eks/`
- `terraform/rds/`
- `terraform/waf/`
- `terraform/notifications/`

### Review Before Provisioning

Before applying changes:

1. Verify the AWS account and identity.
2. Verify the AWS region.
3. Confirm the Terraform working directory.
4. Review variables and environment configuration.
5. Verify backend and state configuration.
6. Check whether resources already exist.
7. Review dependencies and expected costs.

### Initialize and Validate

```bash
terraform init

terraform fmt -check

terraform validate
```

### Review the Execution Plan

```bash
terraform plan -out=tfplan
```

Inspect the plan before applying it.

### Apply the Approved Plan

```bash
terraform apply tfplan
```

### Inspect Outputs

```bash
terraform output
```

Protect Terraform state because it may contain sensitive resource metadata and configuration values.

Do not commit state files, plan files, or credentials.

## 6. CloudFormation Operations — Independent Infrastructure Simulation

The independent EC2-based infrastructure implementation is located in:

```text
CloudFormation-ALB-Project/
```

The main template is:

```text
alb-private-ec2.yaml
```

It defines the supporting VPC, public and private subnets, Application Load Balancer, private EC2 web servers, NAT Gateway, security groups, IAM instance profile, and supporting infrastructure.

This CloudFormation environment is separate from the primary SkyBook EKS deployment.

### Validate the Template

From the CloudFormation project directory:

```bash
aws cloudformation validate-template \
  --template-body file://alb-private-ec2.yaml \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

Template validation checks syntax and structure. It does not prove deployment success.

### Create a Change Set

```bash
aws cloudformation create-change-set \
  --stack-name <STACK_NAME> \
  --change-set-name <CHANGE_SET_NAME> \
  --template-body file://alb-private-ec2.yaml \
  --change-set-type CREATE \
  --capabilities CAPABILITY_IAM \
  --parameters \
    ParameterKey=EnvironmentName,ParameterValue=dev \
    ParameterKey=InstanceType,ParameterValue=t3.micro \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

Use parameter names and values actually defined in the template.

### Inspect the Change Set

```bash
aws cloudformation describe-change-set \
  --stack-name <STACK_NAME> \
  --change-set-name <CHANGE_SET_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

Review resource additions, modifications, removals, and IAM changes before execution.

### Execute an Approved Change Set

```bash
aws cloudformation execute-change-set \
  --stack-name <STACK_NAME> \
  --change-set-name <CHANGE_SET_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

### Verify Stack Status

```bash
aws cloudformation describe-stacks \
  --stack-name <STACK_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

### Inspect Stack Resources

```bash
aws cloudformation list-stack-resources \
  --stack-name <STACK_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

### Inspect Stack Events

```bash
aws cloudformation describe-stack-events \
  --stack-name <STACK_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

Check stack events when provisioning fails or resources enter rollback states.

## 7. Kubernetes Operations — Primary SkyBook Application

### Configure EKS Access

```bash
aws eks update-kubeconfig \
  --region <AWS_REGION> \
  --name <EKS_CLUSTER_NAME> \
  --profile <PROFILE_NAME>
```

### Verify Cluster Access

```bash
kubectl cluster-info

kubectl get nodes

kubectl get pods -A
```

### Inspect Application Resources

```bash
kubectl get deployments -n <NAMESPACE>

kubectl get services -n <NAMESPACE>

kubectl get ingress -n <NAMESPACE>

kubectl get pods -n <NAMESPACE>
```

### Inspect Frontend and Backend Workloads

```bash
kubectl get deployments -n <NAMESPACE>

kubectl get pods -n <NAMESPACE> -o wide

kubectl get services -n <NAMESPACE>
```

Verify the frontend and backend Services and their corresponding workload selectors.

### Inspect Nginx Frontend Logs

Use the actual frontend Deployment and container names:

```bash
kubectl logs deployment/<FRONTEND_DEPLOYMENT> \
  -n <NAMESPACE> \
  --tail=100
```

### Inspect Backend Logs

```bash
kubectl logs deployment/<BACKEND_DEPLOYMENT> \
  -n <NAMESPACE> \
  --tail=100
```

### Check Deployment Status

```bash
kubectl rollout status \
  deployment/<DEPLOYMENT_NAME> \
  -n <NAMESPACE>
```

### Inspect Helm Releases

```bash
helm list -n <NAMESPACE>

helm status <RELEASE_NAME> -n <NAMESPACE>
```

### Inspect Helm Configuration

```bash
helm get values <RELEASE_NAME> -n <NAMESPACE>

helm get manifest <RELEASE_NAME> -n <NAMESPACE>
```

Use the deployment method established in the repository.

## 8. CI/CD Operations

The repository contains separate CI and deployment workflows.

### Continuous Integration

Inspect the GitHub Actions workflow history for:

- Backend tests.
- JavaScript syntax validation.
- Dependency auditing.
- Docker builds.
- Trivy scans.
- SBOM generation.
- Gitleaks.
- Semgrep.
- OWASP ZAP.
- AWS OIDC verification.

A completed successful run is required before recording a check as passing.

### Continuous Deployment

The deployment workflow depends on:

- Successful CI completion.
- GitHub OIDC configuration.
- AWS IAM trust configuration.
- Amazon ECR.
- EKS connectivity.
- CodeBuild-hosted runner availability.
- Correct Helm configuration.

Stopping EKS affects deployment availability but does not inherently prevent independent CI checks from executing.

### Post-Deployment Verification

```bash
kubectl get pods -n <NAMESPACE>

kubectl rollout status deployment/<DEPLOYMENT_NAME> \
  -n <NAMESPACE>
```

Verify:

- Frontend workload readiness.
- Backend workload readiness.
- Kubernetes Service endpoints.
- Ingress configuration.
- Nginx API reverse-proxy behavior.
- Backend health endpoint.
- Database connectivity.
- CloudWatch monitoring.

## 9. Monitoring and Troubleshooting

### Kubernetes Troubleshooting

```bash
kubectl get pods -n <NAMESPACE>

kubectl describe pod <POD_NAME> -n <NAMESPACE>

kubectl logs deployment/<DEPLOYMENT_NAME> \
  -n <NAMESPACE> --tail=100

kubectl get events -n <NAMESPACE> \
  --sort-by=.metadata.creationTimestamp
```

### Frontend and Nginx Troubleshooting

When frontend pages load but API requests fail, inspect:

1. Frontend pod readiness.
2. Nginx container logs.
3. Nginx reverse-proxy configuration.
4. Backend Kubernetes Service name and port.
5. Backend Service endpoints.
6. NetworkPolicies.
7. Backend pod readiness and logs.

Check whether `/api/` requests are forwarded to the expected internal backend Service.

### Backend Troubleshooting

Inspect:

- Pod status and restart count.
- Backend logs.
- Service endpoints.
- Database connectivity.
- Secret synchronization.
- NetworkPolicies.
- Application health endpoint.

### EC2 Troubleshooting — Independent Simulation

For the separate CloudFormation environment:

- Inspect EC2 instance status checks.
- Review ALB listener configuration.
- Review target group health.
- Check security-group relationships.
- Review CloudWatch Agent status.
- Inspect CloudWatch log streams.
- Review Systems Manager connectivity.

### CloudWatch Monitoring

Review:

- EKS node and pod telemetry.
- EC2 CPU utilization.
- Network metrics.
- CloudWatch Agent log streams.
- Application and web-server error logs.
- Lambda errors and throttling.
- SQS message backlog.
- Dead-letter queue messages.
- Configured CloudWatch alarms.

### S3 Log Archive Verification

```bash
aws s3 ls s3://<LOG_ARCHIVE_BUCKET>/ \
  --recursive \
  --profile <PROFILE_NAME>
```

Verify object prefixes, dates, storage class, and retention configuration.

### EventBridge and SNS Troubleshooting

```bash
aws events list-rules \
  --event-bus-name default \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

```bash
aws sns list-subscriptions \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

A pending SNS email subscription must be confirmed before it can receive notifications.

## 10. Incident Response Procedure

For an application or infrastructure incident:

1. Identify the affected functionality or infrastructure component.
2. Determine whether the issue affects the primary EKS application or the independent EC2 simulation.
3. Inspect workload health, instance status, and service events.
4. Review application, CloudWatch, and infrastructure logs.
5. Check ALB target health and security-group relationships.
6. Inspect Nginx reverse-proxy behavior when API routing is affected.
7. Check database connectivity and resource availability.
8. Review recent deployments and infrastructure changes.
9. Apply a controlled rollback or corrective action.
10. Verify recovery.
11. Record the incident, impact, root cause, and remediation.

Do not perform destructive changes during an incident without understanding their impact.

## 11. Backup and Recovery

### Amazon RDS

The reviewed RDS Terraform configuration enables storage encryption and seven-day backup retention.

Before restoring:

1. Identify the source snapshot or recovery point.
2. Confirm the target database and environment.
3. Understand the data-loss implications.
4. Verify security groups and subnet configuration.
5. Restore the database.
6. Validate connectivity and application functionality.
7. Verify data consistency.

### S3 Log Archive

Review bucket retention, versioning, lifecycle rules, and access permissions where configured.

### Recovery Objectives

Record RTO and RPO values only after actual recovery exercises have measured them.

## 12. Cost Control and Safe Teardown

Before destroying AWS infrastructure:

1. Confirm the AWS account and profile.
2. Confirm the region.
3. Identify the Terraform state or CloudFormation stack.
4. Review dependencies.
5. Identify resources created outside infrastructure automation.
6. Preserve required evidence, snapshots, logs, and backups.
7. Inspect expected deletion actions.
8. Obtain approval before deleting shared or important resources.

### Terraform Review

```bash
terraform plan -destroy
```

Execute only after reviewing the plan:

```bash
terraform destroy
```

### CloudFormation Teardown

Review the stack and dependent resources before deletion:

```bash
aws cloudformation describe-stacks \
  --stack-name <STACK_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

Delete only after reviewing the affected resources:

```bash
aws cloudformation delete-stack \
  --stack-name <STACK_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

Verify completion:

```bash
aws cloudformation describe-stacks \
  --stack-name <STACK_NAME> \
  --region <AWS_REGION> \
  --profile <PROFILE_NAME>
```

### Important Cost Considerations

Review potentially billable resources, including:

- NAT Gateways.
- Elastic IP addresses.
- EC2 instances.
- EKS clusters and worker nodes.
- RDS instances and storage.
- Load balancers.
- CloudWatch log ingestion and retention.
- Firehose delivery.
- S3 storage.

Stopping EC2 instances or deleting an EKS workload does not automatically remove every billable resource.

Verify resource removal in the AWS console and through the AWS CLI.

## 13. Operational Evidence

Store operational evidence in the appropriate existing repository folders.

Examples include:

- Terraform plan and apply results.
- CloudFormation validation and change-set results.
- EC2 instance and ALB health.
- Kubernetes rollout results.
- Frontend and backend workload evidence.
- CI/CD workflow results.
- CloudWatch monitoring evidence.
- S3 archival objects.
- IAM Identity Center configuration.
- Inspector findings and security notification evidence.
- Backup and recovery results.
- Teardown verification.

Remove credentials, access keys, sensitive account details, and personal information from screenshots before publishing them.
