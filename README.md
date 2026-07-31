# WordPress Setup

This project shows step-by-step how I built a secure and highly available WordPress site on AWS.

The folders are numbered in the exact order the project was built. Open the folders in order to see the screenshots for each step.

## Folder Guide

* **`01-architecture-design/`**: The diagram of the project setup.
* **`02-vpc/`**: The network setup (VPC, subnets, route tables, and NAT gateway).
* **`03-security/`**: Security groups and IAM roles to control access.
* **`04-data/`**: The shared storage and database (EFS and RDS).
* **`05-secret-manager/`**: Where the database password is securely stored.
* **`06-s3/`**: The bucket holding the server setup script (`bootstrap.sh`).
* **`07-alb/`**: The load balancer and target group setup.
* **`08-asg/`**: The launch template and auto scaling group.
* **`09-route53/`**: Custom domain name setup.
* **`10-ec2/`**: The running EC2 instances and their health status.
* **`11-app-demo/`**: Screenshots of the final working WordPress website.