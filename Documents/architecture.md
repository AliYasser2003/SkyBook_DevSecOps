# SkyBook Architecture

## 1. Purpose
This document describes SkyBook and its supporting cloud platform as one capstone project. It distinguishes the live application request path from supporting security, logging, and operations components.

## 2. Application Architecture
The current application uses a monolithic Node.js/Express backend, a React frontend, and a MySQL database. It is not documented as microservices.

```text
Passenger / Administrator
          |
      Web Browser
          |
    React Frontend
          |
 Application Load Balancer
          |
 Kubernetes Service / Ingress
          |
 Express Backend on EKS
          |
      MySQL / RDS
```
Confirm the exact ingress/controller and frontend hosting path against the live environment before treating every connection as deployed.

## 3. Main Components
| Layer | Component | Responsibility |
|---|---|---|
| Presentation | React | Passenger/admin interface |
| Application | Node.js / Express | APIs and booking logic |
| Data | MySQL / Amazon RDS | Persistent application data |
| Packaging | Docker | Container images |
| Registry | Amazon ECR | Stores images |
| Orchestration | Amazon EKS | Runs Kubernetes workloads |
| Deployment | Helm / Kubernetes | Deployment configuration |
| Infrastructure | Terraform | Provisions supported AWS resources |
| Traffic | Load balancer / WAF | Traffic entry and web protection, where attached |

## 4. AWS Infrastructure
The environment includes AWS networking, EKS, ECR, load balancing, IAM, database connectivity, and WAF. Confirm subnet layout, security-group relationships, endpoint exposure, and WAF association from final Terraform and AWS evidence.

Supporting logging/security resources may include EC2-based web/logging infrastructure, CloudWatch, Firehose, S3, AWS Config, Inspector, EventBridge, and SNS. Document them as supporting capstone components; do not depict them as part of the SkyBook application request path unless integration is verified.

## 5. Data Flow
1. A passenger or administrator accesses the web application.
2. React sends requests to the backend API.
3. Express validates and processes requests.
4. The backend reads or writes application data in MySQL/RDS.
5. The frontend displays the result.

Add payment, notification, QR verification, and other detailed flows only where the current code and deployment demonstrate them.

## 6. Trust Boundaries
Relevant boundaries include public client traffic, load-balancer-to-workload traffic, application-to-database traffic, CI/CD identity and AWS permissions, Kubernetes workload permissions, and administrative application access.

## 7. Architecture Evidence
Attach the final architecture diagram, VPC/subnet evidence, EKS and compute screenshots, load-balancer health, RDS connectivity, and WAF association/rule evidence.

## 8. Architecture Boundary
The current backend is monolithic Express on EKS. Microservices decomposition is future work unless it has subsequently been built and verified.
