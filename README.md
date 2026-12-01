# Resilient web service with Terraform

AWS web infrastructure built with Terraform across two Availability Zones.

The goal is to measure what happens to website requests when one EC2 instance
fails and how long the Auto Scaling Group takes to replace it.

## Progress

- Configured the AWS provider for us-east-1.
- Initialized Terraform and committed the provider lock file.
- Ran terraform validate successfully.
- Created a VPC with the private address range 10.0.0.0/16.
- Corrected a Name tag typo in AWS and in the code.
- Ran terraform apply afterward: 0 added, 0 changed, 0 destroyed.
- Created two subnets in separate Availability Zones: us-east-1a and us-east-1b.
- Attached an internet gateway and associated both subnets with a public route table.
- Created two security groups and four rules to control traffic for the future load balancer and web servers.
- Looked up the Amazon Linux 2023 image ID using an AWS public SSM parameter and exposed it as a Terraform output.
- Created an EC2 launch template with Amazon Linux, t3.micro, a public IP, and the web security group.
- Added a startup script to install Apache and serve a page showing the instance hostname.
- Corrected an instance-type typo and updated the template. No EC2 instances launched yet.
- Created an Auto Scaling Group with two instances in separate Availability Zones.
- Initial launches reported Authentication Failure; subsequent retries succeeded. Cleared Terraform's tainted marker after confirming both instances were healthy, then verified a no-change plan.
