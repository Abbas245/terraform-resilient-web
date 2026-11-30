# Resilient web service with Terraform

A hands-on project to build a web service across two AWS Availability Zones.

The goal is to test what happens to requests when one EC2 instance fails
and measure how the Auto Scaling Group replaces it.

## Progress

- Configured the AWS provider for us-east-1.
- Initialized Terraform and committed the provider lock file.
- Ran terraform validate successfully.
- Created a VPC with the private address range 10.0.0.0/16.
- Corrected a Name tag typo in AWS and in the code.
- Ran terraform apply afterward: 0 added, 0 changed, 0 destroyed.
- Created two subnets in separate Availability Zones: us-east-1a and us-east-1b.
- Attached an internet gateway and associated both subnets with a public route table.
