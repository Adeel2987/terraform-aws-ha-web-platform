# terraform-aws-ha-web-platform

A **highly available web tier on AWS**, written in Terraform: multi-AZ VPC, Application Load Balancer, an Auto Scaling group of hardened EC2 instances, and CloudWatch monitoring with alarms, a dashboard and SNS alerts.

> This is a **reference / demo project** for my portfolio. It shows how I build and operate AWS infrastructure with Terraform; it is not a copy of any client environment.

![terraform-ci](https://github.com/Adeel2987/terraform-aws-ha-web-platform/actions/workflows/terraform-ci.yml/badge.svg)

## Architecture

![Architecture diagram](docs/architecture.png)

<details>
<summary>Same diagram as Mermaid (renders on GitHub)</summary>

```mermaid
flowchart LR
  U[Users] --> ALB
  subgraph VPC[VPC 10.20.0.0/16]
    subgraph PUB[Public subnets - 2-3 AZs]
      ALB[Application Load Balancer]
      NAT[NAT gateway]
    end
    subgraph PRIV[Private subnets - 2-3 AZs]
      subgraph ASG[Auto Scaling group]
        EC2A[EC2 AL2023<br/>nginx + CloudWatch agent]
        EC2B[EC2 AL2023<br/>nginx + CloudWatch agent]
      end
    end
  end
  ALB --> EC2A & EC2B
  EC2A & EC2B -. 443 out .-> NAT
  SSM[SSM Session Manager] -. admin, no SSH .-> EC2A
  EC2A & EC2B -. logs + metrics .-> CW[CloudWatch<br/>logs, metrics, dashboard]
  CW --> AL[5 alarms] --> SNS[SNS topic<br/>KMS encrypted] --> MAIL[Email / on-call]
```

</details>

## What it builds

| Area | Resources | Decisions |
|---|---|---|
| Network | VPC, public + private subnets in 2–3 AZs, internet gateway, NAT gateway(s), route tables, VPC flow logs | App instances have no public IPs. Default security group has no rules (denies all). One shared NAT in dev to save cost, one NAT per AZ in prod so an AZ failure does not cut outbound traffic. |
| Load balancer | ALB, target group, HTTP listener, optional HTTPS listener | `/health` checks every 15 s. With an ACM certificate, HTTP redirects to HTTPS using a TLS 1.3 policy. Invalid headers are dropped. Deletion protection on in prod. |
| Compute | Launch template, Auto Scaling group, target-tracking policy | Latest Amazon Linux 2023 AMI looked up from SSM (no hard-coded AMI IDs). IMDSv2 required. Encrypted gp3 root volume. ELB health checks, CPU target tracking, rolling instance refresh on every template change. |
| Access | IAM role + instance profile | No SSH keys and no port 22. Admin access is through **SSM Session Manager**, which is logged and needs IAM permissions. |
| Security groups | ALB SG, app SG | Internet → ALB on 80/443 only. App accepts port 80 **only from the ALB security group**. App egress is 443 only (packages, SSM, CloudWatch). |
| Monitoring | CloudWatch agent, log groups, 5 alarms, dashboard, SNS topic + KMS key | See below. |

## Monitoring and alerting

The CloudWatch agent is installed by user data. It ships nginx access/error logs and memory/disk metrics, aggregated per Auto Scaling group so alarms survive instance replacement.

| Alarm | Metric | Default threshold | Why |
|---|---|---|---|
| `target-5xx` | `HTTPCode_Target_5XX_Count` (sum, 5 min) | > 10 | Users are seeing errors from the app |
| `latency-p95` | `TargetResponseTime` p95 | > 1 s in 2 of 3 periods | Slow for the slowest 5% of users |
| `unhealthy-hosts` | `UnHealthyHostCount` (max, 1 min) | > 0 for 3 min | An instance failed health checks |
| `cpu-high` | `CPUUtilization` (ASG average) | > 80% for 15 min | Scaling is not keeping up |
| `memory-high` | `mem_used_percent` (CWAgent, ASG) | > 85% for 15 min | Memory pressure that CPU scaling will not catch |

Alarms send both ALARM and OK notifications to an SNS topic. The topic uses its **own KMS key**, because CloudWatch alarms cannot publish to a topic encrypted with the AWS-managed `aws/sns` key. Set `alarm_email` to subscribe an address (confirm the email AWS sends after apply).

The `<name>-overview` dashboard shows requests and 5xx, p50/p95 latency, healthy vs unhealthy targets, and CPU/memory.

## Layout

```
.
├── main.tf / variables.tf / outputs.tf / providers.tf / versions.tf
├── backend.tf.example            # S3 + DynamoDB remote state (copy to backend.tf)
├── environments/
│   ├── dev.tfvars                # 2 AZs, single NAT, t3.micro
│   ├── prod.tfvars               # 3 AZs, NAT per AZ, deletion protection
│   └── dev.backend.hcl.example
├── modules/
│   ├── network/                  # VPC, subnets, NAT, routes, flow logs
│   ├── compute/                  # security groups, ALB, IAM, launch template, ASG
│   └── monitoring/               # SNS + KMS, alarms, dashboard
├── docs/architecture.svg / .png
└── .github/workflows/terraform-ci.yml
```

## How to use

Requirements: Terraform ≥ 1.6, AWS credentials with rights to create the resources above, and (optional) `tflint`.

```bash
# 1. Optional: remote state
cp backend.tf.example backend.tf
cp environments/dev.backend.hcl.example environments/dev.backend.hcl   # edit bucket / table
make init ENV=dev            # or: terraform init

# 2. Plan and apply
make plan ENV=dev
make apply ENV=dev

# 3. Check it works
curl "$(terraform output -raw app_url)"          # page shows the instance ID and AZ
aws ssm start-session --target <instance-id>     # shell access without SSH

# 4. Clean up (NAT gateways and the ALB cost money while running)
make destroy ENV=dev
```

To enable HTTPS, set `certificate_arn` to an ACM certificate in the same region and point a DNS record at the ALB.

## CI

Every push and pull request runs `terraform fmt -check`, `terraform init -backend=false`, `terraform validate`, `tflint` (with the AWS ruleset) and a Checkov security scan. Apply stays a manual, reviewed step.

## What I would add next

- AWS WAF on the ALB, and ALB access logs to an S3 bucket
- Route 53 record + ACM certificate managed in the same stack
- GitHub Actions OIDC role so CI can run `terraform plan` against a real account without stored keys
- Terratest or `terraform test` checks for the modules

## Author

**Muhammad Adeel Anwar Shaikh** — Cloud & DevOps Engineer (AWS, Azure, Terraform, Linux)
[LinkedIn](https://www.linkedin.com/in/adeel2987) · [Portfolio](https://adeel2987.github.io)
