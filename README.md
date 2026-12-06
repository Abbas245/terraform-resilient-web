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

## Instance failure test

I terminated one EC2 instance while sending requests to the load balancer. The remaining instance continued to serve requests, and Auto Scaling launched a replacement that also passed its health checks and served the page.

During the test, 398 of 405 requests returned HTTP 200. Three returned HTTP 502, and four received no HTTP response. The seven failures occurred between 16:04:31 and 16:04:53 CST.

The replacement first answered successfully at 16:06:02 CST, 70 seconds after Auto Scaling recorded the original instance being taken out of service. That measures how long it took to see the replacement answer. The remaining instance was already serving requests during that time.

- [Baseline responses from both instances](Docs/Evidence/baseline-http-responses.png)
- [HTTP response counts](Docs/Evidence/failure-test-http-counts.png) and [timestamps of failed requests](Docs/Evidence/failure-test-http-timeline.png)
- [Auto Scaling replacement activity](Docs/Evidence/instance-replacement-activity.png) and [first successful reply from the replacement](Docs/Evidence/first-replacement-response.png)
- [Responses from both instances after recovery](Docs/Evidence/replacement-server-response.png)

## Rolling update

I changed the page greeting from “Hello from” to “Welcome from.” Auto Scaling used the updated launch template to replace the two instances one at a time. The load balancer checked that each new instance could serve the page.

I sent requests to the same address throughout the rollout. Both new instances returned “Welcome from,” AWS reported the refresh as successful, and all 1,071 recorded requests returned HTTP 200.

[First handoff](Docs/Evidence/rolling-update-first-new-response.png) · [Second handoff](Docs/Evidence/rolling-update-second-handoff.png) · [AWS refresh result](Docs/Evidence/rolling-update-complete.png) · [HTTP response counts](Docs/Evidence/rolling-update-http-counts.png)

## Remote state and locking

I moved Terraform’s state from my local machine to a private S3 bucket with versioning enabled. Terraform still recognized the existing AWS resources after the move. [State file in S3](Docs/Evidence/s3-state-object.png)

To test locking, I left `terraform apply` at its approval prompt and ran `terraform plan` in a second terminal. Terraform blocked the second run because the first held the lock. I canceled the apply and confirmed that the lock file disappeared. [Lock test result](Docs/Evidence/s3-state-lock-test.png)

## Cleanup

I ran `terraform destroy` to remove all 18 Terraform-managed resources. I then checked AWS and confirmed that the EC2 instances were terminated and the load balancer was gone. Once Terraform finished using the S3 state bucket, I emptied and deleted it.

[Terraform destroy result](Docs/Evidence/terraform-destroy-complete.png)
