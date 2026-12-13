# SkyBook Architecture

## 1. Purpose

This document describes the SkyBook flight-booking application, its primary AWS deployment architecture, and the additional AWS infrastructure simulation.

It covers:

- Primary application architecture and request flow.
- React and Nginx frontend.
- Node.js/Express backend and MySQL database.
- Amazon EKS and Kubernetes components.
- AWS infrastructure provisioned using Terraform.
- Asynchronous notification processing.
- Monitoring, logging, and security services.
- Independent CloudFormation infrastructure simulation.

## 2. Primary Application Architecture

SkyBook is a full-stack flight-booking application built using React, Node.js/Express, and MySQL.

The application is deployed using Docker and Kubernetes on Amazon EKS, with AWS services supporting traffic management, database connectivity, security, notifications, and monitoring.

The backend follows a monolithic Express architecture.

### Application Request Path

```text
                 Internet Users
                       |
                       v
                    AWS WAF
                       |
                       v
             Application Load Balancer
                 (Internet-facing)
                       |
                       v
               Kubernetes Ingress
                       |
                       v
                Frontend Service
                 (ClusterIP: 80)
                       |
                       v
               Frontend Pod
                React + Nginx
                       |
                       v
              Nginx Reverse Proxy
                    (/api/)
                       |
                       v
                Backend Service
                 (ClusterIP: 5000)
                       |
                       v
               Backend Deployment
                       |
                       v
              Node.js / Express
                       |
                       v
                Amazon RDS
                   MySQL
```

### Frontend Architecture

The frontend uses React and Nginx.

Nginx has two responsibilities:

- Serves the built React frontend application.
- Acts as a reverse proxy for API requests under `/api/`, forwarding them to the internal Kubernetes backend Service.

This allows the frontend to communicate with the backend through internal Kubernetes service discovery.

### Backend Architecture

The backend is built with Node.js and Express.

It handles:

- User registration and authentication.
- Flight search and availability.
- Seat selection.
- Booking creation and management.
- Simulated payment processing.
- Booking cancellation and simulated refunds.
- PDF e-ticket generation.
- Administrative operations.
- Notification event production.

The backend connects to MySQL hosted on Amazon RDS.

### Database Architecture

Amazon RDS provides managed MySQL database hosting.

The reviewed Terraform configuration includes:

- Private database networking.
- Storage encryption.
- Seven-day automated backup retention.
- Database security-group configuration.
- Single-AZ deployment.

## 3. Application Data Flow

1. A passenger or administrator accesses the SkyBook frontend through a web browser.
2. AWS WAF evaluates incoming web traffic.
3. The Application Load Balancer receives application traffic.
4. Kubernetes Ingress routes requests to the frontend Service.
5. Nginx serves the React application.
6. API requests under `/api/` are forwarded by Nginx to the backend Kubernetes Service.
7. The Node.js/Express backend processes the request and applies application business logic.
8. The backend reads or writes application records in Amazon RDS.
9. The frontend displays the resulting application data.

## 4. Primary AWS Infrastructure

Terraform infrastructure is organized by responsibility.

| Directory | Responsibility |
|---|---|
| `terraform/eks/` | EKS cluster, managed worker node group, and cluster add-ons |
| `terraform/rds/` | Private MySQL RDS instance, subnet group, security group, encryption, and backup settings |
| `terraform/waf/` | Regional AWS WAF Web ACL and ALB association |
| `terraform/notifications/` | SQS queues, Lambda worker, DynamoDB idempotency table, IAM permissions, and CloudWatch alarms |

### Supporting AWS Services

| AWS Service | Responsibility |
|---|---|
| Amazon ECR | Stores application container images |
| AWS Secrets Manager | Stores application secrets |
| External Secrets Operator | Synchronizes AWS secrets into Kubernetes |
| Amazon SQS | Buffers booking notification events |
| Amazon SQS DLQ | Handles messages that exceed retry processing |
| AWS Lambda | Processes notification messages |
| Amazon DynamoDB | Maintains notification idempotency records |
| Amazon SES | Delivers booking emails |
| Amazon CloudWatch | Monitoring, logs, dashboards, and alarms |
| AWS Config | Resource configuration visibility |
| Amazon Inspector | Vulnerability visibility |
| AWS WAF | Web application traffic protection |
| Amazon S3 and Data Firehose | Supporting log delivery and archival |

## 5. Kubernetes Architecture

Amazon EKS orchestrates the application workloads.

The repository contains:

- Frontend workload configuration in `k8s/skybook-frontend.yaml`.
- Backend Helm chart in `helm/skybook-backend/`.
- Kubernetes Services.
- Ingress configuration under `k8s/ingress/`.
- External Secrets configuration under `k8s/external-secrets/`.
- NetworkPolicies under `k8s/security/`.
- Namespace security labels.
- ResourceQuota and LimitRange.
- CloudWatch Agent and Fluent Bit configuration under `k8s/observability/`.
- Database initialization, migration, and verification jobs.

The frontend and backend are separate Kubernetes workloads. The backend itself remains a monolithic Express application.

## 6. Notification Architecture

SkyBook uses asynchronous event processing for booking confirmation and cancellation notifications.

```text
              SkyBook Backend
                     |
                     v
               Amazon SQS
             Notifications Queue
                     |
                     v
                AWS Lambda
             Python 3.12 Worker
                /         \
               v           v
          DynamoDB       Amazon SES
        Idempotency     Email Delivery
               |
               v
            CloudWatch
          Logs and Alarms

          Amazon SQS DLQ
        Failed-Message Handling
```

| Component | Responsibility |
|---|---|
| Backend | Produces booking notification events |
| Amazon SQS | Buffers notification messages |
| Dead-letter queue | Handles messages exceeding retry processing |
| AWS Lambda | Processes notification messages |
| DynamoDB | Maintains idempotency records |
| Amazon SES | Sends booking emails |
| CloudWatch | Provides logs, metrics, and alarms |

This design separates booking event production from asynchronous notification delivery.

## 7. CI/CD Architecture

GitHub Actions automates application validation, security checks, image building, and deployment.

### Continuous Integration

The configured CI workflow includes:

- Node.js dependency installation.
- Backend automated tests.
- JavaScript syntax validation.
- npm dependency auditing.
- Docker image building.
- Trivy filesystem and image scanning.
- CycloneDX SBOM generation.
- Gitleaks secret scanning.
- Semgrep static analysis.
- OWASP ZAP baseline testing.
- AWS OIDC identity verification on pushes to `main`.

### Continuous Deployment

The deployment workflow includes:

1. Successful CI completion.
2. AWS authentication through GitHub OIDC.
3. Backend image building and scanning.
4. CycloneDX SBOM generation.
5. Amazon ECR image publishing.
6. Keyless Cosign image signing.
7. CodeBuild-hosted GitHub Actions runner connectivity to EKS.
8. Helm chart validation and deployment.
9. Kubernetes rollout and backend health verification.

## 8. Monitoring and Logging

The primary EKS environment includes CloudWatch-based observability.

Documented components include:

- CloudWatch Agent configuration for EKS node and pod telemetry.
- CloudWatch logging.
- Kubernetes workload and resource visibility.
- CloudWatch dashboards.
- Notification-worker alarms.

The supporting EC2 environment has a separate centralized logging pipeline, documented below.

## 9. Independent CloudFormation Infrastructure Simulation

The repository also contains a second AWS infrastructure environment in a separate AWS account.

Location:

`CloudFormation-ALB-Project/`

This environment was created to demonstrate selected SkyBook infrastructure concepts through an alternative EC2-based architecture.

It is independent of the primary EKS deployment and does not host the live SkyBook application.

### Architecture Comparison

| Primary SkyBook | Independent Simulation |
|---|---|
| Amazon EKS | Amazon EC2 |
| Kubernetes workloads | Apache web servers |
| Docker containers | EC2-based hosting |
| Helm deployment | CloudFormation provisioning |
| Kubernetes networking | VPC and subnet networking |
| Application ingress and ALB | Application Load Balancer |
| Terraform | AWS CloudFormation |

### CloudFormation Infrastructure

The CloudFormation template provisions:

- Dedicated VPC.
- Public and private subnets across two Availability Zones.
- Internet Gateway.
- NAT Gateway and Elastic IP.
- Internet-facing Application Load Balancer.
- Two private EC2 web servers.
- Apache HTTP Server.
- ALB target group and HTTP listener configuration.
- Security groups restricting web traffic to the ALB.
- IAM instance profile.
- Systems Manager permissions.
- CloudWatch permissions.

The intended traffic architecture places the two EC2 web servers in private subnets behind the public Application Load Balancer.

### Centralized Logging

```text
       EC2 Web Server 1 and 2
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

The pipeline collects web-server logs, forwards them through CloudWatch Logs and Amazon Data Firehose, and archives them in S3.

### Security Monitoring

The supporting environment also includes:

- Amazon Inspector for EC2 vulnerability visibility.
- Amazon EventBridge for event routing.
- Amazon SNS for security notifications.
- CloudWatch for infrastructure monitoring.

### Identity and Access Management

AWS IAM Identity Center was configured to demonstrate centralized AWS account access.

The implementation includes permission sets, account assignments, AWS CLI SSO configuration, and developer authentication.

The captured permission-set evidence includes AdministratorAccess; this demonstrates administrative access configuration rather than a least-privilege permission model.

## 10. Architecture Boundaries

The primary SkyBook application and the independent CloudFormation environment are separate deployment environments.

The primary application uses Amazon EKS, Kubernetes, React, Nginx, Express, and Amazon RDS.

The second environment demonstrates EC2-based infrastructure, Apache web servers, multi-AZ networking, Application Load Balancing, and centralized logging.

The two environments should be documented separately when describing deployment paths, runtime evidence, and availability characteristics.

## 11. Architecture Evidence

Relevant evidence is stored in `PROOF_of_WORK/`.

Examples include:

- Primary AWS architecture diagram.
- EKS cluster and Kubernetes workloads.
- Frontend and backend deployment configuration.
- ALB, ingress, and WAF configuration.
- RDS configuration.
- Terraform provisioning evidence.
- CI/CD workflow evidence.
- Notification infrastructure.
- CloudFormation template and EC2 infrastructure.
- CloudWatch logging and S3 archival.
- Inspector, EventBridge, SNS, and IAM Identity Center evidence.
