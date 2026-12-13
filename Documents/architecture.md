# SkyBook Architecture

## 1. Purpose

This document describes SkyBook and its supporting AWS cloud infrastructure as one engineering capstone.

It distinguishes between:

- The primary flight-booking application and its live request path.
- Supporting AWS infrastructure and security implementations.
- Logging, monitoring, notification, and operational components.

The architecture documentation should reflect actual source code, infrastructure definitions, deployed resources, and available evidence.

## 2. Primary Application Architecture

The current SkyBook application uses a monolithic Node.js/Express backend, a React frontend, and a MySQL database.

The backend is not decomposed into independently deployable microservices.

### Application Request Path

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
       on Amazon EKS
          |
      MySQL / RDS
```

The exact frontend hosting path, load-balancer association, and ingress/controller must be confirmed against the active environment before documenting every connection as deployed.

### Application Data Flow

1. A passenger or administrator accesses the React application.
2. The frontend sends API requests to the backend.
3. Express processes authentication, authorization, flight, and booking operations.
4. The backend validates incoming requests and applies business logic.
5. MySQL stores application records.
6. The frontend displays the resulting information.

Payment processing is simulated. PDF e-ticket generation is implemented in the reviewed application documentation.

QR-code verification and booking rescheduling should remain future capabilities unless the corresponding application implementation and tests are verified.

## 3. Primary Application Components

| Layer | Component | Responsibility |
|---|---|---|
| Presentation | React / Vite | Passenger and administrator interface |
| Application | Node.js / Express | API endpoints and booking logic |
| Data | MySQL / Amazon RDS | Persistent application data |
| Packaging | Docker | Container image creation |
| Registry | Amazon ECR | Container image storage |
| Orchestration | Amazon EKS | Kubernetes workload management |
| Deployment | Helm / Kubernetes | Application deployment configuration |
| Infrastructure | Terraform | AWS resource provisioning |
| Traffic | ALB / Ingress | Application traffic routing |
| Protection | AWS WAF | Web application protection where associated |
| Secrets | Secrets Manager / External Secrets Operator | Application secrets integration |

## 4. Primary AWS Infrastructure

The primary application infrastructure includes AWS networking, EKS, ECR, load balancing, IAM, database connectivity, and WAF.

### Terraform Responsibilities

| Directory | Resources and responsibility |
|---|---|
| `terraform/eks/` | EKS cluster, managed worker node group, and add-ons |
| `terraform/rds/` | Private MySQL RDS, subnet group, security group, encryption, and backup settings |
| `terraform/waf/` | Regional WAF Web ACL and ALB association |
| `terraform/notifications/` | SQS queues, Lambda, DynamoDB, IAM, and CloudWatch alarms |

### Important Configuration Boundaries

- The EKS configuration references existing IAM roles and receives subnet IDs through variables.
- The RDS configuration enables encryption and seven-day backup retention.
- The reviewed RDS configuration disables Multi-AZ deployment.
- The WAF rate-based rule uses a blocking action.
- Managed WAF rule groups use COUNT override actions in the reviewed configuration.

Resource definitions should not be confused with verified active resources.

## 5. Kubernetes Architecture

The application uses Kubernetes on Amazon EKS.

The repository contains:

- Backend Helm chart under `helm/skybook-backend/`.
- Frontend deployment configuration.
- Kubernetes ingress resources.
- External Secrets integration.
- NetworkPolicies.
- Namespace security labels.
- ResourceQuota and LimitRange.
- CloudWatch Agent and Fluent Bit configurations.
- Database initialization and migration jobs.

The backend remains one monolithic application workload from an application architecture perspective, even though Kubernetes can run multiple replicas of that workload.

## 6. Notification Architecture

SkyBook includes an asynchronous notification design for booking confirmation and cancellation events.

```text
SkyBook Backend
       |
       | Booking Events
       v
   Amazon SQS
       |
       v
 AWS Lambda Worker
       |
       +----------> DynamoDB
       |             Idempotency
       |
       +----------> Amazon SES
                     Email Delivery
       |
       v
   CloudWatch
   Logs / Alarms
```

### Components

| Component | Responsibility |
|---|---|
| Backend | Produces booking events |
| SQS | Buffers notification messages |
| DLQ | Stores messages that exceed retry handling |
| Lambda | Processes notification messages |
| DynamoDB | Maintains idempotency records |
| SES | Delivers email notifications |
| CloudWatch | Monitoring and operational visibility |

This architecture separates booking event production from asynchronous notification processing.

## 7. Supporting Infrastructure Architecture

The repository contains an independent CloudFormation implementation:

`CloudFormation-ALB-Project/`

This implementation demonstrates private EC2 web infrastructure behind an internet-facing Application Load Balancer.

It is not the primary SkyBook EKS application request path.

### Supporting Infrastructure Diagram

```text
                 Internet
                    |
                    v
            Internet Gateway
                    |
                    v
          Application Load Balancer
             Public Subnets
              AZ-A     AZ-B
                |       |
                v       v
             Private EC2 Instances
             Web Server 1 / 2
              Apache HTTP
                |
                v
             CloudWatch
                |
                v
             Log Delivery
                |
                v
           Amazon S3 Archive
```

The template also includes NAT Gateway connectivity for private-instance outbound access.

### CloudFormation Components

| Component | Responsibility |
|---|---|
| VPC | Dedicated network environment |
| Public subnets | ALB placement across two AZs |
| Private subnets | EC2 web-server placement across two AZs |
| Internet Gateway | Public network connectivity |
| NAT Gateway | Outbound connectivity for private instances |
| Elastic IP | Public address for NAT Gateway |
| Application Load Balancer | Internet-facing HTTP traffic entry |
| Target Group | EC2 target registration and health checks |
| EC2 instances | Private Apache web servers |
| Security Groups | Traffic restrictions between ALB and EC2 |
| IAM Instance Profile | Instance-level AWS permissions |
| Systems Manager | Managed instance access |
| CloudWatch Agent | Log collection and monitoring |

The template uses Apache HTTP Server, not Nginx.

### Network Boundaries

The intended network separation is:

1. Public traffic reaches the internet-facing ALB.
2. The ALB forwards requests to registered private EC2 instances.
3. EC2 security-group ingress is restricted to the ALB security group.
4. Private EC2 instances use NAT Gateway for outbound internet access.
5. Administrative access is designed around Systems Manager permissions rather than requiring direct public EC2 access.

The captured ALB screenshot shows an active load balancer but zero listeners at that captured moment. The screenshot alone does not establish a functioning traffic path.

## 8. Centralized Logging Architecture

The supporting EC2 infrastructure includes a logging pipeline.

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

### Logging Responsibilities

| Component | Responsibility |
|---|---|
| CloudWatch Agent | Collects configured web-server logs |
| CloudWatch Logs | Centralized log ingestion |
| Amazon Data Firehose | Buffers and delivers log records |
| Amazon S3 | Long-term log archival |

The captured S3 evidence demonstrates an archive bucket, date-based log prefixes, and an archived compressed log object.

This is supporting infrastructure logging, not automatically the same as the primary EKS application logging pipeline.

## 9. Supporting Security Monitoring Architecture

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
 Email Notification
```

### Components

| Component | Responsibility |
|---|---|
| Amazon Inspector | EC2 vulnerability visibility |
| EventBridge | Event routing |
| SNS | Notification distribution |
| Email subscription | Security notification destination |

The captured evidence shows Inspector resource coverage, EventBridge rules, and SNS subscription states.

The screenshots do not establish that every Inspector finding successfully reached the final email destination.

## 10. Identity and Access Management Architecture

AWS IAM Identity Center was configured to demonstrate centralized AWS account access.

The captured evidence includes:

- Permission set creation.
- AdministratorAccess permission set.
- User assignment to an AWS account.
- AWS CLI SSO configuration.
- Successful account and role selection during SSO setup.

The screenshots demonstrate configuration and access selection. They do not establish that the permission model follows least privilege.

Administrative permission sets should be restricted to appropriate administrative responsibilities.

## 11. Trust Boundaries

Relevant trust boundaries include:

| Boundary | Security responsibility |
|---|---|
| Public client traffic | Application entry and web protection |
| ALB to application | Restricted traffic routing |
| Application to database | Private database connectivity |
| CI/CD to AWS | GitHub OIDC and IAM permissions |
| Kubernetes workload identity | Service-account permissions |
| Application administration | Authentication and role authorization |
| Public subnet to private subnet | Network security-group boundaries |
| Private EC2 outbound traffic | NAT Gateway |
| AWS administration | IAM Identity Center access |
| Security notifications | EventBridge and SNS routing |

## 12. Architecture Evidence

Architecture evidence should include:

- Final SkyBook architecture diagram.
- VPC and subnet evidence.
- EKS cluster and workload screenshots.
- Load-balancer configuration and target health.
- RDS configuration.
- WAF association and rules.
- CloudFormation template and change-set evidence.
- EC2 instance placement.
- CloudWatch logging evidence.
- Firehose and S3 archival evidence.
- Inspector, EventBridge, and SNS evidence.
- IAM Identity Center configuration.

## 13. Architecture Boundaries and Future Evolution

The current application backend is monolithic Express on EKS.

The separate CloudFormation implementation demonstrates a private EC2 web tier behind an ALB.

Neither implementation should be described as an independently deployable microservices platform.

Future architectural work will be explored in a separate Azure project, focusing on:

- Independently deployable microservices.
- High availability across Azure Availability Zones.
- Nginx-based web infrastructure.
- Enterprise network segmentation.
- Distributed messaging and service communication.
- Independent scaling and fault isolation.
- Advanced observability.
- Disaster recovery and resilience testing.

The Azure project represents a separate architectural evolution, not an existing SkyBook deployment capability.
