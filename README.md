# SkyBook — Cloud-Native Flight Booking & AWS DevSecOps Platform

<p align="center">
  <img src="Inphographic/SkyBook%20AWS%20Infographic.png" alt="SkyBook AWS DevSecOps infographic" width="900" />
</p>

<p align="center">
  <strong>A full-stack flight-booking application deployed on Amazon EKS, supported by Terraform, automated CI/CD, security controls, notification processing, and cloud monitoring.</strong>
</p>

<p align="center">
  <a href="https://github.com/AliYasser2003/SkyBook_DevSecOps/actions/workflows/ci.yml"><img src="https://github.com/AliYasser2003/SkyBook_DevSecOps/actions/workflows/ci.yml/badge.svg" alt="SkyBook CI" /></a>
  <img src="https://img.shields.io/badge/Cloud-AWS-orange" alt="AWS" />
  <img src="https://img.shields.io/badge/Kubernetes-EKS-326CE5" alt="Amazon EKS" />
  <img src="https://img.shields.io/badge/IaC-Terraform-7B42BC" alt="Terraform" />
  <img src="https://img.shields.io/badge/Focus-DevSecOps-0A7F5A" alt="DevSecOps" />
</p>

> **Project context:** Developed as a practical capstone in the DEPI — Digital Egypt Pioneers Initiative, AWS Security & Cloud Computing track.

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
- [Repository Structure](#repository-structure)
- [Run Locally](#run-locally)
- [Deployment Overview](#deployment-overview)
- [Evidence and Documentation](#evidence-and-documentation)
- [Implementation Boundaries](#implementation-boundaries)
- [Acknowledgements](#acknowledgements)

## Project Overview

SkyBook is a web-based flight-booking platform. Passengers can discover available flights, choose seats, create bookings, complete a simulated payment flow, manage booking status, and download a PDF e-ticket. Administrators can manage flight and booking data.

The project brings together two connected engineering concerns:

1. **Application platform:** React, Node.js/Express, and MySQL, packaged with Docker and deployed to Kubernetes on Amazon EKS.
2. **Cloud and DevSecOps platform:** AWS infrastructure provisioned with Terraform, GitHub Actions automation, security scanning, container supply-chain controls, notification processing, and operational monitoring.

The backend currently uses a **monolithic Express application**. Kubernetes is used to package, deploy, and operate the application; the backend is not represented as a set of independent microservices.

## Application Features

### Passenger experience

- User registration and login using password hashing and JWT-based sessions.
- Flight search with origin, destination, date, and passenger-count filters.
- Flight seat inventory and seat selection.
- Booking creation with database transactions and seat reservation.
- Idempotency key handling for booking creation.
- Simulated payment and payment transaction records.
- Booking cancellation and simulated refund handling.
- Automatic expiration of unpaid bookings and release of reserved seats.
- PDF e-ticket generation for confirmed bookings.
- Booking history and booking details.

### Administration

- Role-protected administrative endpoints.
- Flight creation and management.
- Administrative flight and booking views.

**Payment note:** The payment workflow is simulated. SkyBook does not integrate a real payment processor or move real funds.

## Architecture

The following diagram is the project's architecture reference. Read it together with [Documents/architecture.md](Documents/architecture.md): some AWS services are supporting security, logging, or notification components rather than part of every user request.

<p align="center">
  <a href="PROOF_of_WORK/diagram/SkyBook%20AWS%20Security%20Diagram%20Architecture.png">
    <img src="PROOF_of_WORK/diagram/SkyBook%20AWS%20Security%20Diagram%20Architecture.png" alt="SkyBook AWS security and system architecture diagram" width="1000" />
  </a>
</p>

### Main application request path

1. A passenger or administrator accesses the React web application.
2. Application traffic reaches the AWS load-balancing and web-protection layer configured for the environment.
3. Kubernetes ingress/service routing directs traffic to application workloads on Amazon EKS.
4. The Node.js/Express backend validates and processes requests.
5. The backend reads and writes application records in MySQL hosted on Amazon RDS.
6. The frontend presents the resulting flight, seat, booking, or account information.

### Supporting cloud services

The repository also contains infrastructure and configuration for:

- Amazon ECR for container image storage.
- AWS Secrets Manager and External Secrets Operator for application secrets integration.
- Amazon SQS and a dead-letter queue for booking notification events.
- AWS Lambda for notification processing.
- Amazon DynamoDB for notification idempotency records.
- Amazon SES for booking email delivery.
- Amazon CloudWatch for logs, metrics, and alarms.
- AWS Config and Amazon Inspector for supporting governance and security visibility.
- Amazon S3 / Firehose components for log delivery and archival where configured.

The existence of Terraform or Kubernetes configuration does not by itself prove that a resource is currently deployed. Deployment status should be supported by the linked evidence and current AWS state.

## Technology Stack

| Area | Technologies |
|---|---|
| Frontend | React, Vite, Nginx |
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
| Monitoring and logging | Amazon CloudWatch, CloudWatch Agent, Fluent Bit; Prometheus and Grafana project monitoring |

## AWS Infrastructure

Terraform code is separated by responsibility:

| Terraform directory | Responsibility |
|---|---|
| `terraform/eks/` | EKS control plane, managed worker node group, and cluster add-ons |
| `terraform/rds/` | Private MySQL RDS instance, subnet group, security group, encryption, and backup settings |
| `terraform/waf/` | Regional AWS WAF Web ACL and ALB association |
| `terraform/notifications/` | SQS queues, Lambda worker, DynamoDB idempotency table, IAM permissions, and CloudWatch alarms |

Important configuration details:

- The EKS Terraform configuration references existing IAM roles and accepts subnet IDs and public endpoint CIDRs as variables.
- The RDS configuration sets the database to private access, enables storage encryption, configures seven-day backup retention, and disables Multi-AZ.
- The WAF configuration includes a rate-based blocking rule. The managed rule groups in the current Terraform file use **COUNT override actions**, so they should not be described as actively blocking those managed-rule matches.
- Review Terraform variables, account, region, state, and existing resources before applying or destroying infrastructure.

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

A manifest in Git proves that configuration is version-controlled; it does not by itself prove that the resource is deployed or that a policy has been tested in a live cluster.

## CI/CD and DevSecOps

Automation is defined in `.github/workflows/`.

### Continuous Integration — `ci.yml`

The CI workflow is triggered by pushes and pull requests targeting `main`. It includes:

- Node.js 22 dependency installation and backend tests.
- JavaScript syntax validation.
- npm dependency audit.
- Backend Docker image build.
- Trivy filesystem and image scanning.
- CycloneDX SBOM generation and artifact upload.
- Gitleaks secret scanning.
- Semgrep static analysis.
- OWASP ZAP baseline DAST against a temporary local application environment.
- AWS OIDC identity verification on pushes to `main`.

A configured workflow is not automatically a passing workflow. Check the live [GitHub Actions page](https://github.com/AliYasser2003/SkyBook_DevSecOps/actions) for current run results.

### Continuous Deployment — `deploy.yml`

The deployment workflow listens for completion of the SkyBook CI workflow. Its jobs are designed to:

1. Continue only after a successful CI run on the repository's `main` branch.
2. Authenticate to AWS using GitHub OIDC.
3. Build and scan the backend container image.
4. Generate a CycloneDX SBOM.
5. Push the image to Amazon ECR.
6. Sign the image with keyless Cosign.
7. Use a CodeBuild-hosted GitHub Actions runner to connect to EKS.
8. Validate and deploy the Helm chart.
9. Verify the Kubernetes rollout and backend health endpoint.

Deployment depends on the required GitHub secrets, AWS IAM trust configuration, ECR repository, EKS cluster, and CodeBuild runner being available and correctly configured.

## Notifications and Event Processing

The backend publishes booking confirmation and cancellation events to Amazon SQS. The Terraform notification stack defines:

- A main notification queue.
- An encrypted dead-letter queue with a redrive policy.
- A Python 3.12 Lambda notification worker.
- DynamoDB records for notification idempotency.
- Amazon SES email delivery.
- CloudWatch log group, metric filters, and alarms for Lambda errors, throttles and duration, queue backlog, message age, DLQ messages, and processing failures.

This is an asynchronous supporting workflow; it is not a separate application microservices architecture.

## Monitoring and Logging

The project includes monitoring and logging work across application and AWS infrastructure:

- Prometheus and Grafana are part of the project's monitoring stack and evidence.
- CloudWatch Agent configuration collects EKS node/pod telemetry.
- Fluent Bit configuration supports log forwarding.
- CloudWatch dashboard and notification-worker alarms are defined in the repository.
- S3 / Firehose resources are part of the supporting log-delivery and archival work.

See [Monitoring evidence](PROOF_of_WORK/Monitoring%20evidence/).

## Repository Structure

```text
SkyBook_DevSecOps/
├── .github/workflows/          # CI, deployment, and AWS/CodeBuild tests
├── backend/
│   ├── migrations/             # Additive MySQL migrations
│   ├── src/
│   │   ├── config/             # Database configuration
│   │   ├── middleware/         # Authentication and admin authorization
│   │   ├── routes/              # Auth, flights, bookings, catalog APIs
│   │   └── services/            # Booking expiry, email, notifications, PDF ticket
│   └── tests/                   # Backend tests
├── frontend/                   # React + Vite application and Nginx config
├── database/                   # Initial MySQL schema and sample flights
├── terraform/
│   ├── eks/
│   ├── rds/
│   ├── waf/
│   └── notifications/
├── helm/skybook-backend/        # Backend Helm chart
├── k8s/                         # Ingress, security, secrets, observability
├── CloudFormation-ALB-Project/  # Supporting ALB/private EC2 exercise
├── Documents/                   # Architecture, security, operations, test notes
├── PROOF_of_WORK/               # AWS, CI/CD, Kubernetes, Terraform, security evidence
├── Inphographic/                # Project infographic
├── docker-compose.yml           # Local development environment
├── .env.example                 # Environment variable template
└── README.md
```

> `CloudFormation-ALB-Project/` is a separate supporting infrastructure exercise stored in this repository; it is not the SkyBook application's primary EKS deployment path.

## Run Locally

### Prerequisites

- Git
- Docker Engine
- Docker Compose v2

### 1. Clone the repository

```bash
git clone https://github.com/AliYasser2003/SkyBook_DevSecOps.git
cd SkyBook_DevSecOps
```

### 2. Configure environment variables

```bash
cp .env.example .env
```

Edit `.env` and replace the example database passwords and JWT secret with local values. The backend requires a JWT secret of at least 32 characters. Do not commit the populated `.env` file or real credentials.

### 3. Start the local environment

```bash
docker compose up -d --build
docker compose ps
```

| Service | Local address | Purpose |
|---|---|---|
| Frontend | http://localhost:5173 | React application |
| Backend | http://localhost:5000 | Express API |
| Backend health | http://localhost:5000/api/health | API and database health check |
| Mailpit UI | http://localhost:8025 | Local email testing |
| MySQL | 127.0.0.1:3306 | Local application database |

### 4. Apply database migrations

Compose initializes the database using `database/schema.sql`. Apply the additive migrations in order on a fresh local database:

```bash
for migration in backend/migrations/*.sql; do
  echo "Applying $migration"
  docker compose exec -T db sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" flight_booking' < "$migration"
done
```

Run the migration sequence only once for a database. The migrations are not designed to be blindly re-applied to an already migrated database.

### 5. Inspect services and logs

```bash
docker compose ps
docker compose logs -f backend
docker compose logs -f db
```

Stop the local environment:

```bash
docker compose down
```

To remove the local database volume as well (this permanently deletes local database data):

```bash
docker compose down -v
```

## Deployment Overview

The repository contains infrastructure and deployment configuration for AWS. A typical operator workflow is:

1. Review the target AWS account, region, IAM permissions, Terraform variables, and state.
2. Provision or verify the required infrastructure from the appropriate Terraform directory.
3. Build and publish the application image to Amazon ECR.
4. Configure EKS access and namespace prerequisites.
5. Deploy the backend using the Helm chart and the configured image tag.
6. Apply the required Kubernetes manifests and External Secrets configuration.
7. Verify rollout status, service endpoints, application health, database connectivity, and monitoring.

Example operational commands (replace placeholders with actual environment values):

```bash
aws eks update-kubeconfig --region <AWS_REGION> --name <EKS_CLUSTER>
kubectl get nodes
kubectl get pods -n <NAMESPACE>
helm list -n <NAMESPACE>
helm status <RELEASE> -n <NAMESPACE>
kubectl rollout status deployment/<DEPLOYMENT> -n <NAMESPACE>
```

For detailed operational guidance and safe teardown considerations, see [Documents/operations.md](Documents/operations.md).

## Evidence and Documentation

### Architecture and overview

- [AWS architecture diagram](PROOF_of_WORK/diagram/SkyBook%20AWS%20Security%20Diagram%20Architecture.png)
- [SkyBook infographic](Inphographic/SkyBook%20AWS%20Infographic.png)

### Proof of work

| Evidence area | Repository folder |
|---|---|
| AWS infrastructure: VPC, EKS, EC2, ECR, RDS, IAM, WAF, load balancer | [AWS evidence](PROOF_of_WORK/AWS%20evidence/) |
| GitHub Actions, AWS identity, ECR push, deployment | [CI/CD evidence](PROOF_of_WORK/CICD/) |
| Kubernetes resources and workload configuration | [Kubernetes evidence](PROOF_of_WORK/k8s%20evidence/) |
| Terraform provisioning | [Terraform evidence](PROOF_of_WORK/Terraform%20evidence/) |
| Network policies and security controls | [Security evidence](PROOF_of_WORK/Security%20evidence/) |
| Metrics, monitoring, and alarms | [Monitoring evidence](PROOF_of_WORK/Monitoring%20evidence/) |
| Supporting AWS security/logging project | [AWS security project evidence](PROOF_of_WORK/project-aws-sc/) |

### Technical documents

| Document | Contents |
|---|---|
| [Architecture](Documents/architecture.md) | Application architecture, AWS components, data flow, and trust boundaries |
| [Security](Documents/security.md) | CI security checks, IAM, network controls, secrets, and evidence requirements |
| [Operations runbook](Documents/operations.md) | Local startup, Terraform, Kubernetes, CI/CD, troubleshooting, backup, and teardown |
| [Testing and limitations](Documents/testing-and-limitations.md) | Captured test status, implementation register, limitations, and future work |

## Implementation Boundaries

SkyBook documentation distinguishes between **configured**, **deployed**, and **tested** capabilities.

- The application backend is a monolithic Express service deployed to Kubernetes; microservices extraction is future work.
- Payment and refund behavior is simulated; there is no real payment gateway.
- The code reviewed confirms PDF e-ticket generation. QR-code ticket verification and booking rescheduling are not demonstrated by the routes and services reviewed in this repository, so they are not advertised here as completed features.
- The RDS Terraform configuration sets `multi_az = false`; do not describe the current database configuration as Multi-AZ high availability.
- Managed WAF rule groups currently use COUNT override actions in the Terraform configuration; the rate-based rule uses a BLOCK action.
- CI/CD workflows define security and deployment stages, but the latest workflow results must be checked before claiming every stage is passing.
- Terraform definitions and Kubernetes manifests are evidence of configuration, not proof that every resource is currently active in AWS.
- The supporting CloudFormation ALB project and AWS security/logging evidence are distinguished from the live SkyBook application request path.

For the detailed status register and test evidence requirements, see [Documents/testing-and-limitations.md](Documents/testing-and-limitations.md).

## Acknowledgements

Developed as a hands-on cloud-native and DevSecOps capstone in the **Digital Egypt Pioneers Initiative (DEPI)**, AWS Security & Cloud Computing track.

The project demonstrates practical work across application delivery, AWS infrastructure, Kubernetes, Infrastructure as Code, CI/CD automation, security testing, notification processing, and cloud operations.
