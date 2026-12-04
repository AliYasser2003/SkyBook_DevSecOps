# SkyBook – Cloud-Native Flight Booking & Secure AWS Platform

## 1. Project Overview

**SkyBook** is a cloud-native flight booking platform developed as a DevOps and DevSecOps capstone project. It provides passengers with a web application to search for flights, manage bookings, and access their travel information, while administrators can manage flights and bookings.

The project combines application development, AWS cloud infrastructure, containerization, Infrastructure as Code, CI/CD automation, security testing, and monitoring into one integrated platform.

The goal is to demonstrate how a real-world application can be built, deployed, secured, monitored, and operated using modern cloud-native and DevSecOps practices.

## 2. Main Features

### Passenger Features
- User registration and authentication.
- Flight search and availability.
- Passenger and seat selection.
- Flight booking and booking management.
- Payment transaction and refund tracking.
- Booking cancellation and rescheduling.
- E-ticket generation and QR-code verification.

### Administration Features
- Flight management.
- Booking management.
- Administrative access control.

*Only demonstrate features that are working in the current application version.*

## 3. System Architecture

The project consists of an application platform and its supporting AWS infrastructure and security capabilities.

### Application Layer
- **Frontend:** React.
- **Backend:** Node.js and Express (monolithic architecture).
- **Database:** MySQL / Amazon RDS.
- **Containerization:** Docker.
- **Orchestration:** Kubernetes on Amazon EKS.

### AWS Infrastructure
- Amazon VPC and networking.
- Amazon EKS for application workloads.
- Amazon ECR for container images.
- Application Load Balancer for application traffic.
- Amazon RDS for database hosting.
- AWS IAM for access management.
- AWS WAF for web application protection.
- Terraform for infrastructure provisioning.

### Supporting AWS Security and Logging
- AWS CloudFormation for infrastructure deployment.
- Amazon EC2 and Application Load Balancer.
- Amazon CloudWatch for logs and monitoring.
- Amazon Data Firehose for log delivery.
- Amazon S3 for log archival.
- AWS Config for configuration history.
- Amazon Inspector for vulnerability findings.
- Amazon EventBridge and SNS for security notifications.

*The supporting logging/security infrastructure is documented as part of the capstone. Its components should not be described as part of the live SkyBook request path unless integration has been verified.*

## 4. Technology Stack

| Category | Technologies |
|---|---|
| Frontend | React |
| Backend | Node.js, Express |
| Database | MySQL, Amazon RDS |
| Containers | Docker, Amazon ECR |
| Orchestration | Kubernetes, Amazon EKS, Helm |
| Cloud | AWS |
| Infrastructure as Code | Terraform, CloudFormation |
| CI/CD | GitHub Actions, AWS CodeBuild |
| Security | Trivy, Gitleaks, Semgrep, OWASP ZAP, Cosign |
| Monitoring and Logging | Prometheus, Grafana, CloudWatch |
| Version Control | Git, GitHub |

## 5. DevSecOps Implementation

Security is considered throughout the development and deployment lifecycle.

The project includes security practices and tools such as:

- **SAST:** Static source-code analysis using Semgrep.
- **DAST:** Dynamic application testing using OWASP ZAP.
- **Container and filesystem scanning:** Trivy.
- **Secret detection:** Gitleaks.
- **Software supply-chain security:** CycloneDX SBOM generation and Cosign image signing.
- **Access control:** AWS IAM and Kubernetes RBAC.
- **Application protection:** AWS WAF and application-level security controls.
- **Infrastructure security:** Private networking, security groups, and AWS security services.

The exact status and results of each security control are recorded in the project evidence and security documentation.

## 6. CI/CD Pipeline

The project uses automated CI/CD workflows to support application validation, security checks, container image creation, and deployment.

The intended workflow includes:

1. Developer pushes code to GitHub.
2. Automated application checks and tests run.
3. Security scanning is performed.
4. Docker images are built.
5. Container images are published to Amazon ECR.
6. Deployment workflows update the Kubernetes application on Amazon EKS.

**Note:** Document deployment stages as completed only when their successful execution has been verified. A passing CI run does not automatically mean the complete CD workflow is finished.

## 7. Monitoring and Logging

The project uses monitoring and logging tools to improve operational visibility.

- Prometheus collects metrics.
- Grafana provides monitoring dashboards.
- CloudWatch collects AWS logs and monitoring information.
- CloudWatch alarms support operational and security visibility.
- AWS logging components support log delivery and archival.

## 8. Repository Structure

```text
SkyBook/
│
├── backend/                  # Express backend application
├── frontend/                 # React frontend application
├── database/                 # Database resources
├── terraform/                # AWS infrastructure as code
├── kubernetes/               # Kubernetes manifests
├── helm/                     # Helm deployment charts
├── .github/
│   └── workflows/            # CI/CD workflows
│
├── docs/                     # Project documentation
├── evidence/                 # Screenshots and test results
│
├── docker-compose.yml
└── README.md
```

*Adjust this tree to match the actual repository folders before publishing.*

## 9. Running the Application Locally

### Prerequisites

- Git
- Docker
- Docker Compose

### Clone the Repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd SkyBook
```

### Configure Environment Variables

Create the required environment configuration using the provided example file, if available.

Do not commit real passwords, database credentials, JWT secrets, or AWS access keys.

### Start the Application

```bash
docker compose up -d --build
```

### Check Running Containers

```bash
docker compose ps
```

Follow the repository's environment configuration and application instructions for the actual frontend and backend URLs.

## 10. Project Evidence

The `evidence/` directory contains screenshots, command outputs, and reports demonstrating the project implementation.

Evidence is organized around:

- AWS infrastructure.
- EKS and Kubernetes.
- Terraform provisioning.
- CI/CD workflows.
- Container registry.
- Security testing and policies.
- Monitoring and alarms.
- Application accessibility and health.
- Backup and logging components.

## 11. Documentation

Additional technical documentation is available in the `docs/` directory:

| Document | Description |
|---|---|
| `architecture.md` | System architecture, AWS components, and data flow |
| `security.md` | Security implementation, access control, and testing |
| `operations.md` | CI/CD, deployment, backup, recovery, and teardown |
| `testing-and-limitations.md` | Test results, implementation status, limitations, and future improvements |

## 12. Implementation Status and Limitations

The documentation distinguishes between implemented, configured, tested, and planned capabilities.

The current application uses a **monolithic Express backend deployed on Kubernetes**. A microservices migration is not included in the implemented architecture.

Features such as API Gateway, Amazon Cognito, and other proposed services must not be presented as implemented unless they have actually been configured and tested.

Any incomplete requirements, outstanding deployment steps, or future enhancements are documented transparently.

## 13. Future Improvements

Potential future improvements include:

- Extracting selected application functionality into microservices.
- Further automating deployment and rollback.
- Expanding automated security and resilience testing.
- Improving disaster recovery procedures.
- Strengthening observability and incident response.
- Expanding compliance documentation and control coverage.

## 14. Acknowledgment

This project was developed as a practical cloud-native and DevSecOps capstone, demonstrating the integration of application development, AWS infrastructure, automation, security, and operational practices.
