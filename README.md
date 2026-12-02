# SkyBook — Secure Cloud-Native Flight Booking Platform

**A Flight Booking Application Deployed on AWS EKS with Infrastructure as Code, CI/CD Automation, and DevSecOps Controls**

## Overview

SkyBook is a web-based flight booking platform developed as a cloud engineering and DevSecOps project. It provides flight search, user authentication, seat selection, booking management, payment workflow simulation, ticket generation, and email notifications.

The application uses a React frontend and a Node.js/Express backend connected to a MySQL database. It is containerized with Docker and deployed to Amazon Elastic Kubernetes Service (EKS).

The infrastructure is provisioned and managed through Terraform, while GitHub Actions automates testing, security validation, container scanning, software supply chain verification, and deployment.

The project focuses on integrating application development, cloud infrastructure, security controls, and operational monitoring into a single deployment workflow.

## Architecture

SkyBook follows a containerized application architecture within an AWS VPC.

### Application request flow

1. Users access the application through an internet-facing AWS Application Load Balancer.
2. AWS WAF inspects incoming requests using rate-based protection and managed rule groups.
3. The AWS Load Balancer Controller manages the Kubernetes Ingress and forwards requests to the frontend Service.
4. The frontend Pod runs Nginx and serves the React application.
5. Nginx forwards `/api` requests to the internal backend Kubernetes Service.
6. The Node.js/Express backend processes application requests and communicates with Amazon RDS for MySQL.
7. Booking notification events are published to Amazon SQS and processed asynchronously by AWS Lambda.
8. AWS Lambda uses Amazon SES to send email notifications and DynamoDB to maintain notification idempotency.

### Architecture components

| Layer | AWS / Application Components |
|---|---|
| Edge security | AWS WAF |
| Traffic entry | Application Load Balancer |
| Container orchestration | Amazon EKS |
| Frontend | React, Nginx |
| Backend | Node.js, Express |
| Internal service discovery | Kubernetes ClusterIP Services |
| Database | Amazon RDS for MySQL |
| Container registry | Amazon ECR |
| Secrets management | AWS Secrets Manager, External Secrets Operator |
| Workload identity | IAM Roles for Service Accounts (IRSA) |
| Asynchronous processing | Amazon SQS, AWS Lambda |
| Email delivery | Amazon SES |
| Notification idempotency | Amazon DynamoDB |
| Logging and monitoring | Amazon CloudWatch, Fluent Bit |
| Infrastructure as Code | Terraform |
| CI/CD | GitHub Actions, AWS CodeBuild, Helm |

## Technology Stack

**Application Development**
- React 18
- Node.js 22
- Express.js
- MySQL 8.4
- Nginx

**Containers and Orchestration**
- Docker
- Docker Compose
- Amazon Elastic Kubernetes Service (EKS)
- Kubernetes
- Helm
- Amazon Elastic Container Registry (ECR)

**AWS Infrastructure**
- Amazon VPC
- Amazon EC2
- Amazon EKS
- Application Load Balancer
- AWS WAF
- Amazon RDS
- AWS IAM
- AWS Secrets Manager
- Amazon SQS
- AWS Lambda
- Amazon SES
- Amazon DynamoDB
- Amazon CloudWatch

**DevSecOps and Automation**
- Terraform
- GitHub Actions
- AWS CodeBuild
- Trivy
- Gitleaks
- Semgrep
- OWASP ZAP
- CycloneDX SBOM
- Cosign

## Application Features

### Authentication and User Management
- User registration and login.
- JWT-based authentication using HTTP-only cookies.
- Password hashing.
- Role-based access for customer and administrator functionality.
- Protected application routes.

### Flight Management
- Search flights by origin, destination, and departure date.
- Search airport information using airport names, cities, and IATA codes.
- View flight schedules, prices, and available seats.
- Administrative flight management.

### Booking Management
- Passenger information collection.
- Individual seat selection and reservation.
- Booking confirmation and cancellation.
- Booking expiration handling.
- Payment workflow simulation with success and failure outcomes.
- Payment transaction history.
- PDF ticket generation.

### Email Notifications
- Booking confirmation notifications.
- Booking cancellation notifications.
- Asynchronous notification processing through SQS and Lambda.
- Email delivery through Amazon SES.

**Payment scope:** The payment workflow is simulated within the application. No external payment gateway is configured in the current repository.

## AWS Infrastructure

### Amazon EKS

The application runs on an Amazon EKS cluster named `skybook-eks` in the `us-east-1` region.

The cluster is provisioned with Terraform and uses an EC2 managed node group. The frontend and backend run as separate Kubernetes workloads within the `skybook` namespace.

The backend is deployed using a Helm chart, while the frontend is defined through Kubernetes Deployment and Service manifests.

### Amazon RDS

The application uses Amazon RDS for MySQL as its persistent database.

The Terraform configuration includes:
- MySQL 8.4.
- Encrypted database storage.
- Non-public database accessibility.
- Managed master-user password through AWS Secrets Manager.
- Automated backups with a seven-day retention period.
- Storage autoscaling configuration.

The current RDS configuration uses a single Availability Zone (`multi_az = false`).

### Networking and Traffic Management

The AWS environment uses an existing VPC and subnet configuration.

The internet-facing ALB provides the application's entry point, while the NAT EC2 instance provides outbound internet connectivity for resources that require it.

The EKS and RDS Terraform modules reference the existing VPC and subnet resources rather than provisioning the complete network from scratch.

### Secrets and IAM

AWS Secrets Manager stores sensitive application configuration, including database credentials and the JWT secret.

External Secrets Operator retrieves the required values and makes them available to the backend through a Kubernetes Secret.

IRSA provides workload-specific AWS permissions. The backend ServiceAccount uses an IAM role with permission to publish messages to the SkyBook notification queue.

## Security Controls

Security is implemented across the application, containers, Kubernetes environment, AWS infrastructure, and CI/CD workflow.

### Application Security
- Helmet security middleware.
- Input validation.
- Authentication and authorization middleware.
- Password hashing.
- Login rate limiting.
- HTTP-only authentication cookies.
- Restricted JSON request body size.
- Configurable CORS origin.

### Container Security
- Non-root container execution.
- Read-only container filesystems.
- Dropped Linux capabilities.
- Disabled privilege escalation.
- Restricted temporary filesystem usage.
- Container image vulnerability scanning.

### Kubernetes Security
- Restricted Pod Security Standards for the application namespace.
- Kubernetes NetworkPolicies for backend ingress and egress.
- Non-root workloads.
- RuntimeDefault seccomp profile.
- Resource requests and limits.
- ResourceQuota and LimitRange.
- Readiness and liveness probes.
- Disabled automatic ServiceAccount token mounting where configured.

### AWS Security
- AWS WAF rate-based blocking.
- AWS managed WAF rule groups for common threats, known bad inputs, SQL injection, and IP reputation.
- Private RDS accessibility.
- Encrypted RDS storage.
- AWS Secrets Manager integration.
- IAM least-privilege policies.
- EKS workload identity through IRSA.

**WAF configuration note:** The rate-based rule blocks IP addresses exceeding 1,000 requests in a five-minute window. The managed rule groups are currently configured in COUNT mode for observation and evaluation.

## DevSecOps CI/CD Pipeline

GitHub Actions provides automated validation whenever code is pushed to `main` or a pull request targets `main`.

### Continuous Integration

The CI workflow includes:

1. Backend dependency installation and automated tests.
2. JavaScript syntax validation.
3. npm dependency vulnerability auditing.
4. Docker image build.
5. Trivy filesystem scanning for vulnerabilities, secrets, and misconfigurations.
6. Trivy container image scanning.
7. CycloneDX Software Bill of Materials generation.
8. Gitleaks secret scanning.
9. Semgrep static application security testing.
10. OWASP ZAP baseline dynamic security testing against the application.
11. AWS authentication through GitHub OIDC on pushes to `main`.

### Continuous Deployment

After a successful CI run on `main`, the deployment workflow:

1. Checks out the tested commit.
2. Authenticates to AWS using GitHub OIDC.
3. Builds the backend Docker image.
4. Scans the image with Trivy for HIGH and CRITICAL vulnerabilities.
5. Generates a CycloneDX SBOM.
6. Pushes the backend image to Amazon ECR.
7. Signs the image using keyless Cosign.
8. Uses an AWS CodeBuild-hosted GitHub runner to access the EKS cluster.
9. Validates and deploys the backend Helm chart.
10. Checks the Kubernetes rollout and backend health endpoint.

The automated deployment workflow currently handles the backend image build and deployment. The frontend has its own Dockerfile and Kubernetes deployment configuration.

## Monitoring and Logging

The repository includes monitoring and logging configurations for the SkyBook environment.

- CloudWatch Agent DaemonSet manifest for worker-node metrics.
- Fluent Bit configuration for collecting application logs from the `skybook` namespace.
- CloudWatch Logs integration using the log group `/aws/eks/skybook-eks/application`.
- CloudWatch dashboard definition for worker metrics and backend application logs.
- CloudWatch log group and metric filter for notification processing failures.
- CloudWatch alarms for Lambda errors, throttling, execution duration, SQS backlog, message age, DLQ messages, and notification processing failures.

The CloudWatch Agent manifest is included in the repository; its deployment status should be verified against the live EKS cluster before treating its metrics as active.

## Repository Structure

```text
SkyBook/
├── .github/
│   └── workflows/
│       ├── ci.yml
│       └── deploy.yml
│
├── backend/
│   ├── migrations/
│   ├── src/
│   │   ├── config/
│   │   ├── middleware/
│   │   ├── routes/
│   │   └── services/
│   ├── tests/
│   ├── Dockerfile
│   └── package.json
│
├── frontend/
│   ├── src/
│   ├── Dockerfile
│   ├── Dockerfile.prod
│   ├── nginx.conf
│   └── package.json
│
├── database/
│   └── schema.sql
│
├── helm/
│   └── skybook-backend/
│
├── k8s/
│   ├── external-secrets/
│   ├── ingress/
│   ├── observability/
│   ├── security/
│   └── skybook-frontend.yaml
│
├── terraform/
│   ├── eks/
│   ├── rds/
│   ├── waf/
│   └── notifications/
│
├── docker-compose.yml
├── .env.example
└── README.md
```

## Running Locally

### Prerequisites

- Docker Engine
- Docker Compose
- Git

### 1. Clone the repository

```bash
git clone https://github.com/AliYasser2003/SkyBook_DevSecOps.git

cd SkyBook_DevSecOps
```

### 2. Configure environment variables

```bash
cp .env.example .env
```

Update the `.env` file with secure local values:

```env
EMAIL_PROVIDER=mailpit
MYSQL_ROOT_PASSWORD=your_local_root_password
DB_PASSWORD=your_local_database_password
JWT_SECRET=your_long_random_secret_at_least_32_characters
```

Do not commit `.env` or real credentials to the repository.

### 3. Build and start the application

```bash
docker compose up --build -d
```

### 4. Access the application

| Component | Local URL |
|---|---|
| SkyBook Frontend | http://localhost:5173 |
| Backend API Health | http://localhost:5000/api/health |
| Mailpit Email Interface | http://localhost:8025 |

### 5. Check running containers

```bash
docker compose ps
```

View application logs:

```bash
docker compose logs -f backend
```

### 6. Stop local services

```bash
docker compose down
```

The named MySQL volume is preserved by this command. To remove local database data as well, use `docker compose down -v`.

## Useful API Endpoints

The backend exposes the following primary API routes:

| Method | Endpoint | Purpose |
|---|---|---|
| GET | `/api/health` | Backend and database health check |
| POST | `/api/auth/register` | Register a user |
| POST | `/api/auth/login` | Authenticate a user |
| GET | `/api/auth/me` | Retrieve current user |
| POST | `/api/auth/logout` | End the current session |
| GET | `/api/flights` | Search flights |
| GET | `/api/flights/:id/seats` | Retrieve flight seats |
| GET | `/api/airports` | Search airports |
| GET | `/api/cities` | Retrieve city information |
| GET | `/api/countries` | Retrieve country information |
| POST | `/api/bookings` | Create a booking |
| POST | `/api/bookings/:id/pay` | Process simulated payment outcome |
| POST | `/api/bookings/:id/cancel` | Cancel a booking |
| GET | `/api/bookings/:id/ticket` | Retrieve a PDF ticket |

Administrative routes are also available for flight and booking management and require the appropriate authorization.

## Infrastructure and Deployment Configuration

The repository contains separate Terraform configurations for:

- Amazon EKS cluster and managed node group.
- Amazon RDS for MySQL.
- AWS WAF and ALB association.
- Notification infrastructure using SQS, Lambda, DynamoDB, SES, IAM, and CloudWatch.

The EKS and RDS modules reference existing VPC, subnet, and IAM resources. The NAT EC2 instance is part of the deployed environment but is not provisioned by these Terraform modules.

Before applying Terraform changes, review the current state and execution plan. Avoid applying configurations that could unintentionally change existing resources or overwrite manual scaling adjustments.

## Scope and Implementation Notes

SkyBook currently uses a **monolithic backend application**. The frontend and backend are separate containerized workloads, but the business logic is not split into independent microservices.

The current repository does not include deployed implementations of Amazon Inspector, AWS Config, EventBridge-based security finding notifications, SNS security alerts, or Kinesis Data Firehose log archival. These services should not be considered part of the implemented architecture unless separately configured and verified.

The current ALB Ingress manifest specifies an HTTP listener on port 80. HTTPS termination should be configured and verified separately before presenting the deployment as an HTTPS-enabled production environment.

The project is intended for cloud engineering, DevOps, and DevSecOps demonstration and learning. Production use would require further validation of availability, disaster recovery, TLS configuration, payment integration, operational monitoring, and security controls.

## Project Repository

**GitHub:** https://github.com/AliYasser2003/SkyBook_DevSecOps

