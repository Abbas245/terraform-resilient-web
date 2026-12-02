# Resilient Web Service on AWS

I deployed an Apache website on AWS with Terraform. An Application Load Balancer provides one public address for two EC2 instances in separate Availability Zones. I verified that both instances served the page through that address.

## Architecture

```text
Browser
   │ HTTP :80
   ▼
Application Load Balancer
   │ Listener forwards to the target group
   ├── EC2 instance A · us-east-1a
   └── EC2 instance B · us-east-1b
```

The instances run in two public subnets in a dedicated VPC. The load balancer accepts public HTTP traffic, and the servers accept HTTP only from the load balancer’s security group.

An Auto Scaling Group maintains two `t3.micro` instances and registers them with the target group. Both instances use the same launch template, which looks up the Amazon Linux 2023 image through AWS Systems Manager Parameter Store. At startup, a script installs Apache and writes a page displaying the instance hostname.

## Verification

- **Network:** [Subnet A](Docs/Evidence/session-1-subnet-a.png) and [subnet B](Docs/Evidence/session-1-subnet-b.png) are in different Availability Zones. Both use a [route table with an internet gateway route](Docs/Evidence/session-1-public-route.png).
- **Health checks:** Both instances passed the [load balancer’s HTTP health checks](Docs/Evidence/session-2-healthy-targets.png).
- **Public endpoint:** Requests to the same load balancer address returned different hostnames from [instance A](Docs/Evidence/session-2-response-a.png) and [instance B](Docs/Evidence/session-2-response-b.png).

## Deployment recovery

The first two instance launches returned `Authentication Failure`. The [Auto Scaling activity history](Docs/Evidence/session-2-launch-retry.png) showed that AWS retried successfully. Terraform still proposed replacing the group after the failed apply. After confirming that both instances were healthy in Auto Scaling, I cleared the replacement marker with `terraform untaint` and verified that the next plan showed no changes.

## Next test

The public endpoint has been verified during normal operation. The next test will take one instance out of service while requests are running, count any failed requests, and measure how long it takes for the replacement to start serving traffic.
