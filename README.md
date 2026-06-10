# Minecraft Server Automation on AWS EC2

This project automates a Minecraft Java server deployment on AWS without using the AWS Management Console. Terraform provisions the infrastructure, Ansible configures the server over SSH in a fully scripted run, and the Minecraft client connects to the public IP after the server is online.

## Background

1. Terraform creates the AWS networking, SSH key pair, EC2 instance, security group, and Elastic IP.
2. The EC2 instance uses Amazon Linux 2023 and is configured by Ansible over SSH from a script, not by hand in an interactive session.
3. An Ansible playbook installs Java 25, downloads the Minecraft server JAR, creates the `minecraft` service, and enables autostart on reboot.
4. The public IP is verified with `nmap -sV -Pn -p T:25565 <instance_public_ip>`.
5. The Minecraft client connects to the server using `<instance_public_ip>:25565`.

## Requirements

### What the user needs to configure

- An AWS account with permission to create EC2, VPC, key pairs, and EIP resources.
- AWS CLI credentials configured locally, or exported through environment variables.
- A Terraform workspace.
- An SSH key pair for the automated Ansible deployment path.
- Python 3 and Ansible installed locally for the configuration stage.
- A Minecraft Java Edition client.

### Tools to install

- [Terraform](https://developer.hashicorp.com/terraform/downloads)
- [AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [nmap](https://nmap.org/download)
- [Python 3](https://www.python.org/downloads/) (used by the local launcher and the Ansible playbook)
- [Ansible](https://docs.ansible.com/ansible/latest/installation_guide/intro_installation.html)

### Credentials and CLI requirements

- Configure AWS credentials using one of these methods:
  - `aws configure`
  - `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, and `AWS_SESSION_TOKEN`
  - AWS named profiles with `AWS_PROFILE`
- Set the region with `AWS_REGION` or in `terraform.tfvars`.
- The IAM identity used by Terraform needs permission to create VPC, EC2, key pairs, security groups, and EIP resources.
- The EC2 security group allows SSH from your deployment machine and TCP 25565 from the source CIDR you choose.

### Environment variables and local settings

Recommended variables:

```bash
export AWS_PROFILE=your-profile
export AWS_REGION=us-east-1
```

Optional variables for the configuration script:

```bash
export MINECRAFT_VERSION=26.1.2
```

## Major pipeline diagram

```mermaid
flowchart TD
  A[Local machine] --> B[Terraform init/plan/apply]
  B --> C[AWS VPC + subnet + security group + key pair + EC2]
  C --> D[Elastic IP attached to instance]
  A --> E[SSH key bootstrap + Ansible inventory]
  E --> F[ansible-playbook run]
  F --> G[SSH into ec2-user on EC2]
  G --> H[Install Java 25]
  G --> I[Download server.jar]
  G --> J[Write systemd service]
  J --> K[systemctl enable and start minecraft]
  K --> L[Port 25565 open to the public]
  L --> M[nmap -sV -Pn -p T:25565 <instance_public_ip>]
  L --> N[Minecraft client connects to <instance_public_ip>:25565]
```

## Commands to run

### 1. Bootstrap the SSH key pair

```powershell
.\scripts\bootstrap-ssh-key.ps1
```

This creates the local SSH key pair under `.ssh/` so Terraform can register the public key.

### 2. Copy and edit the Terraform variables

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars
```

Edit `terraform/terraform.tfvars` and adjust the region, instance type, or source CIDR if needed.

### 3. Initialize Terraform

```bash
terraform -chdir=terraform init
```

This downloads the AWS provider and prepares the working directory.

### 4. Review the plan

```bash
terraform -chdir=terraform plan
```

This shows the VPC, subnet, internet gateway, security group, SSH key pair, EC2 instance, and Elastic IP that Terraform will create.

### 5. Provision the infrastructure

```bash
terraform -chdir=terraform apply
```

Terraform creates the AWS resources and outputs the instance ID and public IP.

### 6. Run the Ansible configuration

```powershell
.\scripts\bootstrap-ssh-key.ps1
```

This creates a local SSH key pair under `.ssh/` for the automated Ansible run.

Use one of the helper scripts:

```bash
./scripts/run-ansible.sh <instance_public_ip>
```

or on PowerShell:

```powershell
.\scripts\run-ansible.ps1 -PublicIp <instance_public_ip>
```

This generates a temporary Ansible inventory and applies the playbook over SSH from a script.

### 7. Check the server status

```bash
terraform -chdir=terraform output -raw instance_public_ip
```

Then verify the open Minecraft port from your local machine:

```bash
nmap -sV -Pn -p T:25565 <instance_public_ip>
```

The scan should report that TCP 25565 is open and identify the service version.

### 8. Connect from the Minecraft client

Open Minecraft Java Edition and connect to:

```text
<instance_public_ip>:25565
```

If the server is running correctly, the client should join the world.

### 9. Clean up when finished

```bash
terraform -chdir=terraform destroy
```

This removes the AWS resources and stops charges from continuing.

## How the automation works

- Terraform provisions a dedicated VPC and a public subnet.
- - The EC2 instance receives an SSH key pair so Ansible can connect non-interactively.
- The Minecraft configuration is delivered by Ansible over SSH from a script, not by hand.
- The playbook installs Java 25, downloads the correct Minecraft server JAR, accepts the EULA, writes a `systemd` service, and enables the service so it restarts after reboots.
- The public IP is exposed through an Elastic IP so the client address is stable.

## Notes on service shutdown

The systemd unit uses `ExecStop=/bin/kill -SIGINT $MAINPID` so the server shuts down cleanly and saves the world instead of being killed abruptly. This matters when you stop the service or reboot the instance.

## SSH and Ansible notes

The project does use SSH as an automation transport for Ansible, but only through scripted runs. You do not need to open an interactive SSH shell or configure the instance by hand.

## Connecting to the Minecraft server

After provisioning and configuration are complete:

1. Run the `nmap` check to confirm port 25565 is reachable.
2. Open Minecraft Java Edition.
3. Enter the public IP from Terraform output.
4. Use port `25565` if the client does not append it automatically.

## References

- [Minecraft Java server download](https://www.minecraft.net/en-us/download/server)
- [AWS EC2 documentation](https://docs.aws.amazon.com/ec2/)
- [Ansible playbook guide](https://docs.ansible.com/ansible/latest/playbook_guide/index.html)
- [Terraform AWS provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [nmap reference guide](https://nmap.org/book/man.html)
