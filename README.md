# AWS DevOps Automation and Monitoring System

## Project Overview
An AWS-based DevOps project integrating Terraform, Puppet, and Nagios to provision, configure, and monitor web infrastructure.

## Technologies
- AWS EC2
- Terraform
- Ubuntu Linux
- Puppet Server and Agent
- Apache HTTP Server
- Nagios Core
- AWS Systems Manager

## Architecture
1. Terraform provisions the AWS infrastructure.
2. Puppet Server manages the Web EC2 instance through a Puppet Agent.
3. Puppet installs and configures Apache.
4. Nagios monitors the Web EC2 HTTP service.
5. Nagios reports OK when Apache is running and CRITICAL when it is stopped.

## Infrastructure
- AWS Region: eu-north-1
- Manager private IP: 10.0.1.179
- Web server private IP: 10.0.1.105
- Puppet communication: TCP 8140
- Nagios dashboard: HTTP port 80

## Validation
- Puppet agent successfully applied its catalog.
- Apache served the project webpage.
- Nagios HTTP check returned HTTP OK.
- Stopping Apache produced a CRITICAL monitoring state.
- Restarting Apache restored the OK state.

## Repository Structure
- main.tf, variables.tf: Terraform infrastructure
- manifests/: Puppet manifests
- nagios/: Nagios monitoring configuration
- screenshots/: Project evidence
- docs/: Project documentation

## Security
Sensitive credentials, private keys, Terraform state files, and local variable files are excluded through .gitignore.
