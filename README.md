# HashiCorp Implementation

A comprehensive, production-simulated lab environment for deploying, managing, and operating a full HashiCorp stack (Consul, Nomad, and Vault).

## 📖 Overview

This repository contains configurations, automation scripts, infrastructure-as-code (IaC), and detailed operational runbooks to run a robust HashiCorp ecosystem. It is designed to act as both a sandbox for testing configurations (like mTLS, namespaces, and security policies) and as a blueprint for production deployments.

The environment provisions an 11-node cluster:
- **3x Consul Servers**: For service mesh, DNS forwarding, and configuration.
- **3x Nomad Servers**: For workload orchestration and scheduling.
- **3x Vault Servers**: For centralized cluster secrets management.
- **2x Worker Nodes**: Nomad clients to execute workloads (e.g., `payment-api`).

## 📁 Repository Structure

*   **`consul/`**: Consul configurations (`server.json`, `client.json`, `payment.json`) and service mesh policies.
*   **`nomad/`**: Nomad job files (e.g., `payment-api.nomad`), client/server HCL configs, and API/compute policies.
*   **`vault/`**: Vault configurations, access policies, and authentication methods.
*   **`terraform/`**: Infrastructure as Code (AWS provider) to provision the 11 EC2 instances within a custom VPC.
*   **`scripts/`**: Automation and validation scripts (PowerShell, bash). Features `validate_all.ps1` to lint and validate configs across all components.
*   **`runbooks/`**: Operational procedures, architectural research, and troubleshooting guides (see *Active Initiatives* below).
*   **`diagrams/`**: Architecture, topology, and network state diagrams.
*   **`Vagrantfile`**: Local virtualization configuration for the entire cluster.

## 🚀 Active Initiatives & Runbooks

The `runbooks/` directory tracks our ongoing technical investigations and operational documentation (tracked via DEV tickets):

- **DEV-538**: Consul service discovery implementation.
- **DEV-539**: Consul DNS Forwarding setup.
- **DEV-540**: Consul mTLS best practices and secure communication.
- **DEV-541**: Nomad node pool architecture.
- **DEV-542**: Nomad security documentation and hardening.
- **DEV-543**: Research and document Nomad namespace usage.
- **DEV-544**: Comprehensive troubleshooting guide for common HashiCorp stack issues.

## 🛠️ Getting Started

### Prerequisites

Depending on your target environment, you will need:
- **Local:** Vagrant, VirtualBox
- **Cloud:** Terraform CLI, AWS CLI (configured with credentials)
- **Validation:** PowerShell (for Windows/Core), Winget (optional, for auto-installing dependencies using our scripts).

### 1. Local Simulation (Vagrant)

A `Vagrantfile` is provided to spin up the entire 11-node cluster locally using VirtualBox.

```bash
vagrant up
```
*Note: Ensure you have sufficient local resources (RAM and CPU) to run 11 virtual machines concurrently.*

### 2. Cloud Environment (Terraform on AWS)

The `terraform/` directory contains standard configuration to deploy instances (Ubuntu 22.04 LTS) within a dedicated AWS VPC, complete with proper security groups and subnets.

```bash
cd terraform
terraform init
terraform plan
terraform apply
```

### 3. Validating Configurations

Before applying configurations to a live cluster, use our validation scripts located in `scripts/`. 

To validate Terraform, Consul, and Nomad configurations all at once:
```powershell
cd scripts
.\validate_all.ps1
```
This script ensures you have the required CLIs installed (via Winget) and runs syntactical checks against `.json`, `.hcl`, `.nomad`, and `.tf` files.

## 🔒 Components Deep-Dive

- **Consul**: Configured for Service Discovery and dynamic DNS forwarding. Future enhancements track the full implementation of Connect (mTLS) for a zero-trust network.
- **Nomad**: Orchestrator executing jobs such as the `payment-api`. Security policies and namespace segmentations are continuously updated.
- **Vault**: Integrated to broker dynamic secrets to Nomad jobs and secure Consul traffic over TLS.
