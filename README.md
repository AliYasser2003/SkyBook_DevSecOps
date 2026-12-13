# SkyBook — Cloud-Native Flight Booking & AWS DevSecOps Platform

<p align="center">
  <img src="Inphographic/SkyBook%20AWS%20Infographic.png" alt="SkyBook AWS DevSecOps infographic" width="900" />
</p>

<p align="center">
  <strong>A full-stack flight-booking application deployed on Amazon EKS, supported by Terraform, automated CI/CD, security controls, event-driven notifications, and cloud infrastructure monitoring.</strong>
</p>

<p align="center">
  <strong>DevSecOps</strong> • <strong>AWS</strong> • <strong>Kubernetes</strong> • <strong>Terraform</strong> • <strong>Docker</strong> • <strong>Helm</strong> • <strong>GitHub Actions</strong>  
</p>

---

## Table of Contents

- [Project Overview](#project-overview)
- [Application Features](#application-features)
- [Architecture](#architecture)
- [Technology Stack](#technology-stack)
- [AWS Infrastructure](#aws-infrastructure)
- [Kubernetes and Workload Security](#kubernetes-and-workload-security)
- [CI/CD and DevSecOps](#cicd-and-devsecops)
- [Notifications and Event Processing](#notifications-and-event-processing)
- [Monitoring and Logging](#monitoring-and-logging)
- [Supporting AWS Infrastructure and Security Engineering](#supporting-aws-infrastructure-and-security-engineering)
- [Repository Structure](#repository-structure)
- [Run Locally](#run-locally)
- [Deployment Overview](#deployment-overview)
- [Evidence and Technical Documentation](#evidence-and-technical-documentation)
- [Implementation Boundaries and Future Architecture](#implementation-boundaries-and-future-architecture)
- [Acknowledgements](#acknowledgements)

---

## Project Overview

SkyBook is a web-based flight-booking platform that allows passengers to explore flights, select seats, create bookings, complete a simulated payment workflow, manage booking status, and download PDF e-tickets.

Administrators can manage flight information and booking records through protected administrative functionality.

The project combines two major engineering areas:

1. **Application platform:** React, Node.js/Express, and MySQL, packaged with Docker and deployed to Kubernetes on Amazon EKS.
2. **Cloud and DevSecOps platform:** AWS infrastructure provisioned using Terraform, GitHub Actions automation, security scanning, container supply-chain controls, event-driven notifications, and operational monitoring.

The primary application backend currently follows a **monolithic architecture**. Kubernetes provides application orchestration and deployment management; the backend is not represented as independently deployable microservices.

In addition to the main application, the repository contains a separate CloudFormation-based infrastructure implementation demonstrating private EC2 deployment, Application Load Balancing, centralized logging, and AWS security monitoring.

## Application Features

### Passenger Experience

- User registration and authentication.
- Password hashing and JWT-based sessions.
- Flight search with origin, destination, travel date, and passenger filters.
- Flight availability and seat selection.
- Booking creation with database transactions and seat reservation.
- Simulated payment processing and transaction records.
- Booking cancellation and simulated refund handling.
- Automatic expiration of unpaid bookings and release of reserved seats.
- PDF e-ticket generation for confirmed bookings.
- Booking history and booking details.

### Administration

- Role-protected administrative endpoints.
- Flight creation and management.
- Administrative flight and booking views.

**Payment limitation:** Payment and refund workflows are simulated. The application does not integrate with a real payment provider or process real financial transactions.

## Architecture

The following diagram represents the primary SkyBook application and its supporting AWS environment. Supporting infrastructure projects are documented separately from the main application request path.

<p align="center">
  <a href="PROOF_of_WORK/diagram/SkyBook%20AWS%20Security%20Diagram%20Architecture.png">
    <img src="PROOF_of_WORK/diagram/SkyBook%20AWS%20Security%20Diagram%20Architecture.png" alt="SkyBook AWS architecture diagram" width="1000" />
  </a>
</p>

### Main Application Request Path

```text
Passenger / Administrator
          |
      Web Browser
          |
    React Frontend
          |
 Application Load Balancer
          |
 Kubernetes Ingress / Service
          |
 Node.js / Express Backend
          |
      MySQL / RDS
```

### Application Request Flow

1. A passenger or administrator accesses the React application.
2. Application traffic reaches the configured AWS load-balancing and web-protection layer.
3. Kubernetes ingress and service routing direct requests to the backend workload on Amazon EKS.
4. Express validates and processes application requests.
5. The backend reads and writes application records in MySQL hosted on Amazon RDS.
6. The frontend displays the resulting flight, seat, booking, or account information.

### Supporting AWS Services

The primary application is supported by additional AWS services and configurations:

| Service | Responsibility |
|---|---|
| Amazon ECR | Container image storage |
| AWS Secrets Manager | Application secret storage |
| External Secrets Operator | Kubernetes secrets integration |
| Amazon SQS | Booking notification messaging |
| Amazon SQS DLQ | Failed-message handling |
| AWS Lambda | Notification processing |
| Amazon DynamoDB | Notification idempotency records |
| Amazon SES | Booking email delivery |
| Amazon CloudWatch | Logs, metrics, dashboards, and alarms |
| AWS Config | Resource configuration visibility |
| Amazon Inspector | Vulnerability visibility |
| AWS WAF | Web application protection where associated |
| Amazon S3 / Firehose | Supporting log delivery and archival |

Configuration in Terraform or Kubernetes does not automatically prove that every resource is currently deployed or active.

## Technology Stack

| Area | Technologies |
|---|---|
| Frontend | React, Nginx |
| Backend | Node.js 22, Express |
| Database | MySQL 8.4, Amazon RDS |
| Application security | Helmet, CORS, bcrypt, JWT, rate limiting |
| Containers | Docker |
| Orchestration | Kubernetes, Amazon EKS |
| Packaging and deployment | Helm |
| Container registry | Amazon ECR |
| Infrastructure as Code | Terraform, AWS CloudFormation |
| CI/CD | GitHub Actions, AWS CodeBuild-hosted runner |
| SAST | Semgrep |
| DAST | OWASP ZAP |
| Secret scanning | Gitleaks |
| Vulnerability scanning | Trivy, Amazon Inspector configuration |
| Supply-chain security | CycloneDX SBOM, Cosign |
| Secrets integration | AWS Secrets Manager, External Secrets Operator |
| Messaging | Amazon SQS, DLQ |
| Serverless notifications | AWS Lambda, Amazon SES, DynamoDB |
| Monitoring and logging | Amazon CloudWatch, CloudWatch Agent |
| Supporting infrastructure | ALB, EC2, NAT Gateway, Firehose, S3 |
| Identity management | AWS IAM Identity Center |

## AWS Infrastructure

Terraform code is separated by responsibility.

| Directory | Responsibility |
|---|---|
| `terraform/eks/` | EKS control plane, managed worker node group, and cluster add-ons |
| `terraform/rds/` | Private MySQL RDS instance, subnet group, security group, encryption, and backup settings |
| `terraform/waf/` | Regional AWS WAF Web ACL and ALB association |
| `terraform/notifications/` | SQS queues, Lambda worker, DynamoDB idempotency table, IAM permissions, and CloudWatch alarms |

### Important Infrastructure Details

- The EKS Terraform configuration references existing IAM roles and accepts subnet IDs and public endpoint CIDRs as variables.
- The RDS configuration enables storage encryption and seven-day backup retention.
- The current RDS Terraform configuration disables Multi-AZ deployment.
- The WAF configuration contains a rate-based blocking rule.
- Managed WAF rule groups use COUNT override actions in the reviewed Terraform configuration.
- Infrastructure operations require checking the AWS account, region, Terraform state, and existing resources before applying or destroying changes.

## Kubernetes and Workload Security

The repository contains Kubernetes and Helm configuration for:

- Backend deployment and ClusterIP service through `helm/skybook-backend/`.
- Frontend workload configuration in `k8s/skybook-frontend.yaml`.
- Ingress configuration in `k8s/ingress/`.
- External Secrets integration in `k8s/external-secrets/`.
- Backend ingress and egress NetworkPolicies in `k8s/security/`.
- Namespace security labels, resource quotas, and LimitRange.
- CloudWatch Agent and Fluent Bit configuration in `k8s/observability/`.
- Database initialization, migration, and verification jobs.
  
Repository manifests document the intended Kubernetes configuration. Deployment and runtime behavior are verified separately using cluster evidence.

## CI/CD and DevSecOps

Automation is defined in `.github/workflows/`.

### Continuous Integration — `ci.yml`

The CI workflow is triggered by pushes and pull requests targeting `main`.

Its configured stages include:

1. Node.js 22 dependency installation.
2. Backend automated tests.
3. JavaScript syntax validation.
4. npm dependency audit.
5. Backend Docker image build.
6. Trivy filesystem and image scanning.
7. CycloneDX SBOM generation and artifact upload.
8. Gitleaks secret scanning.
9. Semgrep static analysis.
10. OWASP ZAP baseline DAST against a temporary local application environment.
11. AWS OIDC identity verification on pushes to `main`.

Previously completed CI runs were reported as passing. Current results should be checked in the [GitHub Actions workflow history](https://github.com/AliYasser2003/SkyBook_DevSecOps/actions).

Stopping the EKS cluster does not inherently prevent the independent CI stages from running. The deployment workflow has separate infrastructure dependencies.

### Continuous Deployment — `deploy.yml`

The deployment workflow listens for completion of the SkyBook CI workflow.

Its configured deployment process includes:

1. Continue only after successful CI on the repository's `main` branch.
2. Authenticate to AWS using GitHub OIDC.
3. Build and scan the backend container image.
4. Generate a CycloneDX SBOM.
5. Push the image to Amazon ECR.
6. Sign the image using keyless Cosign.
7. Use a CodeBuild-hosted GitHub Actions runner to connect to EKS.
8. Validate and deploy the Helm chart.
9. Verify Kubernetes rollout status and the backend health endpoint.

Successful deployment requires the appropriate AWS IAM trust configuration, GitHub configuration, ECR repository, active EKS infrastructure, and CodeBuild runner.

## Notifications and Event Processing

SkyBook uses an event-driven notification design for booking confirmation and cancellation events.

The notification infrastructure includes:

- Amazon SQS main notification queue.
- Encrypted dead-letter queue with redrive policy.
- Python 3.12 AWS Lambda notification worker.
- DynamoDB notification idempotency records.
- Amazon SES email delivery.
- CloudWatch log groups and monitoring.
- Metric filters and alarms for processing failures, queue backlog, message age, throttling, and Lambda errors.

The notification architecture separates message production from asynchronous email processing.

## Monitoring and Logging

The project includes monitoring and logging across application workloads and supporting AWS infrastructure.

### Application and Kubernetes Monitoring

- CloudWatch Agent configuration for EKS node and pod telemetry.
- CloudWatch dashboard and notification-worker alarms.
- Kubernetes workload and resource visibility.

 ## Supporting AWS Infrastructure and Security Engineering

### Independent SkyBook Infrastructure Simulation

As an additional part of the SkyBook DevSecOps capstone, I created a second AWS infrastructure environment in a separate AWS account using AWS CloudFormation.

The objective was to simulate selected infrastructure and networking concepts of the SkyBook platform through an alternative deployment architecture, exploring how similar application infrastructure can be provisioned and organized using traditional EC2-based hosting rather than the primary Kubernetes-based deployment.

While the main SkyBook environment uses Amazon EKS to orchestrate containerized workloads, this independent environment demonstrates a different approach using an Application Load Balancer and private EC2 web servers.

This allowed me to explore and compare two infrastructure approaches within the same project:

| Main SkyBook Environment | Independent AWS Simulation |
|---|---|
| Amazon EKS | Amazon EC2 |
| Kubernetes workloads | Apache web servers |
| Helm deployments | CloudFormation provisioning |
| Container-based deployment | Instance-based deployment |
| Kubernetes networking | VPC and subnet networking |
| EKS ingress/load balancing | Application Load Balancer |
| Terraform | AWS CloudFormation |

**Architecture boundary:** The second environment is an independent simulation of selected SkyBook infrastructure concepts, provisioned in another AWS account. It is not connected to the primary EKS environment and does not host the live SkyBook application.

### Private EC2 Infrastructure with Application Load Balancing

The CloudFormation implementation provisions:

- Dedicated VPC.
- Public and private subnets across two Availability Zones.
- Internet Gateway.
- NAT Gateway and Elastic IP.
- Internet-facing Application Load Balancer.
- Two private EC2 web servers.
- Apache HTTP Server installation.
- ALB target group and HTTP listener configuration.
- Security groups restricting inbound web traffic to the load balancer.
- IAM instance profile.
- Systems Manager and CloudWatch permissions.

The intended traffic architecture places the two EC2 web servers in private subnets behind the public Application Load Balancer.

### Centralized Logging and Archival

The simulated environment also demonstrates centralized web-server logging:

```text
EC2 Web Server 1 and 2
          |
    CloudWatch Agent
          |
     CloudWatch Logs
          |
   Amazon Data Firehose
          |
       Amazon S3
```

The pipeline collects web-server logs, forwards records through CloudWatch Logs and Amazon Data Firehose, and archives them in S3.

See [Monitoring Evidence](PROOF_of_WORK/Monitoring%20evidence/).

### Security Monitoring and Notifications

The environment includes additional AWS security-monitoring components:

- Amazon Inspector for EC2 vulnerability visibility.
- Amazon EventBridge for event routing.
- Amazon SNS for security notifications.
- CloudWatch for infrastructure metrics and monitoring.

### Identity and Access Management

AWS IAM Identity Center was configured to demonstrate centralized AWS account access and developer authentication.

The implementation includes:

- Permission set creation.
- User and AWS account assignments.
- AWS CLI authentication through IAM Identity Center.
- SSO-based developer access.

Administrative permissions should be reviewed and restricted according to least-privilege principles.

### Implementation Evidence and Limitations

Screenshots and configuration files document the provisioned infrastructure and captured AWS resource states.

However, resource creation, configuration, deployment, and successful end-to-end operation are separate validation stages.

For example, the captured ALB screenshot showed an active load balancer but zero configured listeners at that moment. Therefore, it should not be presented as proof of successful HTTP traffic routing.

Similarly, the captured Inspector screenshot showed two EC2 instances not yet being scanned, and the SNS evidence included a pending email subscription.

These limitations are documented to distinguish implemented infrastructure from fully validated operational behavior.

## Repository Structure

```text
SkyBook_DevSecOps/
├── .github/
│   └── workflows/                  # CI, deployment, AWS and CodeBuild workflows
│
├── backend/
│   ├── migrations/                 # Additive MySQL migrations
│   ├── src/
│   │   ├── config/
│   │   ├── middleware/
│   │   ├── routes/
│   │   └── services/
│   └── tests/
│
├── frontend/                       # React + Vite application and Nginx config
├── database/                       # Initial MySQL schema and sample data
│
├── terraform/
│   ├── eks/
│   ├── rds/
│   ├── waf/
│   └── notifications/
│
├── helm/
│   └── skybook-backend/
│
├── k8s/
│   ├── ingress/
│   ├── security/
│   ├── external-secrets/
│   └── observability/
│
├── CloudFormation-ALB-Project/     # Supporting ALB/private EC2 implementation
│
├── Documents/
│   ├── architecture.md
│   ├── operations.md
│   ├── security.md
│   └── testing-and-limitations.md
│
├── PROOF_of_WORK/
│   ├── AWS evidence/
│   ├── CICD/
│   ├── k8s evidence/
│   ├── Terraform evidence/
│   ├── Security evidence/
│   ├── Monitoring evidence/
│   ├── project-aws-sc/
│   └── diagram/
│
├── Inphographic/
├── docker-compose.yml
├── .env.example
└── README.md
```

## Run Locally

### Prerequisites

- Git
- Docker Engine
- Docker Compose v2

### 1. Clone the Repository

```bash
git clone https://github.com/AliYasser2003/SkyBook_DevSecOps.git

cd SkyBook_DevSecOps
```

### 2. Configure Environment Variables

```bash
cp .env.example .env
```

Edit `.env` and configure local database credentials and JWT secrets.

The backend requires a JWT secret of at least 32 characters.

Never commit populated environment files or real credentials.

### 3. Start the Local Environment

```bash
docker compose up -d --build

docker compose ps
```

### 4. Local Services

| Service | Address | Purpose |
|---|---|---|
| Frontend | http://localhost:5173 | React application |
| Backend | http://localhost:5000 | Express API |
| Backend health | http://localhost:5000/api/health | API and database health |
| Mailpit UI | http://localhost:8025 | Local email testing |
| MySQL | 127.0.0.1:3306 | Application database |

### 5. Apply Database Migrations

Compose initializes the database using `database/schema.sql`.

Apply additive migrations in order on a fresh local database:

```bash
for migration in backend/migrations/*.sql; do
  echo "Applying $migration"
  docker compose exec -T db sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" flight_booking' < "$migration"
done
```

Run the migration sequence only once for a database. The migrations are not designed to be blindly reapplied to an already migrated database.

### 6. Inspect Services and Logs

```bash
docker compose ps

docker compose logs -f backend

docker compose logs -f db
```

### 7. Stop the Local Environment

```bash
docker compose down
```

To remove the local database volume as well:

```bash
docker compose down -v
```

**Warning:** The `-v` option permanently deletes local database volume data.

## Deployment Overview

The repository contains AWS infrastructure and deployment configuration.

A typical operator workflow is:

1. Verify the target AWS account, region, IAM permissions, and Terraform state.
2. Provision or verify the required infrastructure.
3. Build and publish the application image to Amazon ECR.
4. Configure EKS access and namespace prerequisites.
5. Deploy the backend using the Helm chart.
6. Apply the required Kubernetes manifests and External Secrets configuration.
7. Verify workload rollout, service endpoints, application health, database connectivity, and monitoring.

For detailed procedures and safe teardown instructions, see [Documents/operations.md](Documents/operations.md).

## Evidence and Technical Documentation

### Architecture and Overview

- [AWS architecture diagram](PROOF_of_WORK/diagram/SkyBook%20AWS%20Security%20Diagram%20Architecture.png)
- [SkyBook infographic](Inphographic/SkyBook%20AWS%20Infographic.png)

### Proof of Work

| Evidence Area | Repository Folder |
|---|---|
| AWS infrastructure: VPC, EKS, EC2, ECR, RDS, IAM, WAF, ALB | [AWS evidence](PROOF_of_WORK/AWS%20evidence/) |
| GitHub Actions, AWS identity, ECR and deployment | [CI/CD evidence](PROOF_of_WORK/CICD/) |
| Kubernetes resources and workload configuration | [Kubernetes evidence](PROOF_of_WORK/k8s%20evidence/) |
| Terraform provisioning | [Terraform evidence](PROOF_of_WORK/Terraform%20evidence/) |
| Network policies and security controls | [Security evidence](PROOF_of_WORK/Security%20evidence/) |
| Metrics, dashboards, and alarms | [Monitoring evidence](PROOF_of_WORK/Monitoring%20evidence/) |
| Supporting AWS security and logging implementation | [Supporting AWS evidence](PROOF_of_WORK/project-aws-sc/) |

### Technical Documents

| Document | Description |
|---|---|
| [Architecture](Documents/architecture.md) | Application architecture, AWS infrastructure, supporting components, data flow, and trust boundaries |
| [Security](Documents/security.md) | CI security checks, IAM, network protection, secrets, and security evidence |
| [Operations Runbook](Documents/operations.md) | Local startup, Terraform, Kubernetes, CloudFormation, CI/CD, monitoring, and teardown |
| [Testing and Limitations](Documents/testing-and-limitations.md) | Implementation status, test results, limitations, and future engineering work |

## Implementation Boundaries and Future Architecture

SkyBook was developed as an AWS-based cloud-native DevSecOps platform.

The current application uses a monolithic Express backend deployed on Amazon EKS. The repository also includes a separate CloudFormation implementation demonstrating private EC2 infrastructure, Application Load Balancing, centralized logging, and security monitoring.

### Current Implementation Boundaries

- **Application Architecture:** The primary backend follows a monolithic architecture built with Node.js and Express.
- **High Availability:** The infrastructure demonstrates single-AZ networking, load balancing.
- **Database Availability:** Amazon RDS provides managed MySQL database hosting with automated backups and encryption.
- **Distributed Architecture:** The project establishes a foundation for cloud-native application development using containerized workloads and AWS services.
- **Disaster Recovery:** The project includes RDS backups with a 7-day retention period.
- **Advanced Deployment Strategies:** GitHub Actions automates application image building, security checks, publishing, and Kubernetes deployment.
- **Supporting Infrastructure:** The CloudFormation ALB/private EC2 implementation provides an independent simulation of selected SkyBook infrastructure concepts in a separate AWS account.

### Future Engineering Direction — Azure Cloud-Native Platform

A separate Azure-based project will explore advanced cloud-native and enterprise infrastructure concepts rather than simply migrating the existing SkyBook application.

Planned areas include:

- Independently deployable microservices.
- Enterprise network segmentation and private infrastructure.
- High availability across Azure Availability Zones.
- Multiple Nginx-based web-tier instances.
- Load balancing and health probes.
- Independent service scaling and fault isolation.
- Distributed messaging and event-driven communication.
- API Gateway and centralized traffic management.
- Automated deployment and GitOps.
- Distributed tracing and advanced observability.
- Disaster recovery and resilience testing.

**SkyBook demonstrates the AWS DevSecOps foundation. The next Azure platform will demonstrate advanced microservices architecture, enterprise infrastructure, high availability, and distributed cloud engineering.**

## Acknowledgements

Developed as a hands-on cloud-native and DevSecOps capstone in the **Digital Egypt Pioneers Initiative (DEPI)**, AWS Security & Cloud Computing track.

The project demonstrates practical work across application delivery, AWS infrastructure, Kubernetes, Infrastructure as Code, CI/CD automation, security testing, notification processing, and cloud operations.
