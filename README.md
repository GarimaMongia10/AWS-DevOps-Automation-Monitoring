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
## Nagios Monitoring and Alert Configuration

### 1. Overview

Nagios Core is used to monitor the health and performance of the Web EC2 instance. It runs on the Manager EC2 instance and monitors the Web EC2 instance through HTTP checks and NRPE (Nagios Remote Plugin Executor).

The monitoring system checks four important parameters:

- HTTP availability
- CPU load
- Disk usage
- Memory usage

### 2. Monitoring Architecture

**Manager EC2**
- Nagios Core
- Puppet Server
- Nagios monitoring plugins
- Centralized monitoring dashboard

**Web EC2**
- Apache Web Server
- Puppet Agent
- NRPE service
- CPU, disk and memory monitoring scripts

Nagios communicates with NRPE on the Web EC2 instance through TCP port 5666 to execute remote monitoring commands.

### 3. Monitoring Configuration and Thresholds

| Monitoring Service | Warning Threshold | Critical Threshold |
|---|---|---|
| HTTP | No custom warning threshold | HTTP check failure |
| CPU Load | 5, 4, 3 | 10, 8, 6 |
| Disk Usage | Less than 20% free space | Less than 10% free space |
| Memory Usage | 80% usage | 90% usage |

### 4. CPU Load Monitoring

CPU load is monitored using the Nagios `check_load` plugin.

Configuration:

```bash
check_load -w 5,4,3 -c 10,8,6
```

The three values represent the 1-minute, 5-minute and 15-minute load averages.

- **OK:** Load remains below warning thresholds.
- **WARNING:** Load reaches a warning threshold.
- **CRITICAL:** Load reaches a critical threshold.

### 5. Disk Usage Monitoring

Disk usage is monitored using the Nagios `check_disk` plugin.

Configuration:

```bash
check_disk -w 20% -c 10% -p /
```

The plugin monitors available storage on the root partition.

- **OK:** More than 20% disk space is available.
- **WARNING:** Available disk space falls below 20%.
- **CRITICAL:** Available disk space falls below 10%.

### 6. Memory Usage Monitoring

Memory usage is monitored using a custom Bash script named `check_mem.sh`.

The script calculates memory consumption using the `free -m` command.

Formula:

Memory Usage (%) = (Used Memory / Total Memory) × 100

Configured thresholds:

- **OK:** Memory usage below 80%.
- **WARNING:** Memory usage between 80% and below 90%.
- **CRITICAL:** Memory usage of 90% or above.

The script returns Nagios-compatible exit codes:

| Exit Code | Status |
|---|---|
| 0 | OK |
| 1 | WARNING |
| 2 | CRITICAL |
| 3 | UNKNOWN |

### 7. HTTP Availability Monitoring

HTTP monitoring checks whether the Apache web server on the Web EC2 instance is responding to HTTP requests.

The Nagios `check_http` plugin is used for this purpose.

- **OK:** Apache responds successfully.
- **CRITICAL:** HTTP check fails, such as when Apache is stopped or the server becomes unreachable.

### 8. NRPE Configuration

NRPE enables Nagios to execute monitoring plugins remotely on the Web EC2 instance.

The monitoring commands are configured in:

`/etc/nagios/nrpe.d/devops.cfg`

The configuration defines three commands:

- `check_cpu_load`
- `check_disk`
- `check_memory`

The Manager EC2 instance invokes these commands through the `check_nrpe` plugin.

### 9. Monitoring Status and Alerting

Nagios displays the monitoring results through its web dashboard.

The service statuses are:

- **OK:** The monitored service is functioning within its configured limits.
- **WARNING:** A configured warning threshold has been reached.
- **CRITICAL:** A configured critical threshold has been reached or the monitored service has failed.
- **UNKNOWN:** Nagios cannot determine the service status.

When Apache is stopped on the Web EC2 instance, the HTTP service changes to CRITICAL. Once Apache is started again and the HTTP check succeeds, its status returns to OK.

### 10. Testing and Verification

The monitoring system can be verified through the following tests:

| Test | Expected Result |
|---|---|
| Apache running | HTTP OK |
| Apache stopped on Web EC2 | HTTP CRITICAL |
| Apache restarted | HTTP returns to OK |
| CPU load below warning limits | CPU Load OK |
| CPU load reaches warning limits | CPU Load WARNING |
| Disk space falls below 20% | Disk Usage WARNING |
| Disk space falls below 10% | Disk Usage CRITICAL |
| Memory usage reaches 80% | Memory Usage WARNING |
| Memory usage reaches 90% | Memory Usage CRITICAL |

### 11. Role of Nagios in the Project

Nagios provides centralized monitoring and service-status reporting. It helps identify application availability problems and resource utilization issues on the Web EC2 instance.

The system provides monitoring and alerting; automatic recovery actions are not implemented in the current version of the project.