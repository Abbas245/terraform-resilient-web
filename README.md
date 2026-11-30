# Resilient web service with Terraform

A hands-on project to build a web service across two AWS Availability Zones.

The goal is to test what happens to requests when one EC2 instance fails
and measure how the Auto Scaling Group replaces it.

## Progress

- Configured the AWS provider for us-east-1.
- Initialized Terraform and committed the provider lock file.
- Ran terraform validate successfully.
- No project infrastructure deployed yet.
