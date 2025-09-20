# Terraform AWS Bastion Host VPC

This repository contains Terraform code to provision a secure, scalable, and highly available web application infrastructure on AWS. The architecture is based on common best practices, featuring a public/private subnet design within a VPC, a bastion host for secure access, an Application Load Balancer for traffic distribution, and an Auto Scaling group for web servers.

## Architecture Overview
![snapshot](images/arch.png)


The Terraform code will create the following resources:

* **VPC:** A logically isolated virtual network (10.16.0.0/16) to host all resources.

* **Subnets:**

  * Two public subnets for internet-facing resources like the NAT Gateway, Application Load Balancer, and the Bastion Host.
  * Two private subnets to securely host the EC2 web server instances, preventing direct access from the internet.

* **Internet Gateway (IGW):** Allows resources in the public subnets to communicate with the internet.

* **NAT Gateway:** Enables instances in the private subnets to initiate outbound traffic to the internet (e.g., for software updates) while remaining inaccessible from the outside.

* **Routing Tables:**

  * A public route table that directs internet-bound traffic to the IGW.
  * A private route table that directs internet-bound traffic to the NAT Gateway.

* **Application Load Balancer (ALB):** Distributes incoming HTTP traffic across the web servers in the Auto Scaling group.

* **EC2 Instances:**

  * A **Bastion Host** in a public subnet to provide a secure, controlled entry point for SSH access to the web servers.
  * An Auto Scaling Group of web servers (running Apache) in private subnets to ensure high availability and scalability.

* **Security Groups:** Firewall rules that control traffic to and from the ALB, Bastion Host, and Web Servers.

* **IAM Role & Policy:** An IAM role for the EC2 instances that grants them permissions to access a specific S3 bucket.

* **S3 Bucket:** A private S3 bucket for application data, accessible only by the web server instances.

## Prerequisites

Ensure you have the following installed:

* Terraform (version 1.0.0 or later)
* AWS CLI configured with your credentials
* An SSH key pair generated (you will need the public key `.pub` file)

## How to Deploy

1. **Clone the Repository**

```bash
git clone https://github.com/abdullah-hamada7/Terraform-AWS-Bastion-Host-VPC.git
cd terraform-aws-bastion-host-vpc
```

2. **Create Your SSH Key Pair**

```bash
ssh-keygen -t rsa -b 2048 -f ~/.ssh/dev-key
```

This will create `dev-key` (private key) and `dev-key.pub` (public key) in your `~/.ssh/` directory.

3. **Prepare the Terraform Configuration**

* **Update Variables:** Open `variables.tf` and update the `my_ip` default value to your current public IP address to restrict SSH access. Alternatively, create a `terraform.tfvars` file.
* **Update Key Path:** In `compute.tf`, ensure the `aws_key_pair` resource points to the correct path of your public key file (`~/.ssh/dev-key.pub`).

4. **Initialize Terraform**

```bash
terraform init
```

5. **Plan the Deployment**

```bash
terraform plan
```

6. **Apply the Configuration**

```bash
terraform apply
```

Type `yes` when prompted. Terraform will output the DNS name of the load balancer and the public IP of the Bastion Host.

## Accessing the Application and Servers

* **Web Application:**
  Copy the `alb_dns_name` from the Terraform output and paste it into your browser. You should see the "Hello World" page served by a web server.

* **SSH to Web Servers (via Bastion Host):**

  1. SSH into the Bastion Host using its public IP:

  ```bash
  ssh -i ~/.ssh/dev-key ec2-user@<bastion_host_public_ip>
  ```

  2. From the Bastion Host, SSH into the private web servers using their private IP addresses.

![snapshot](images/snapshot.png)
## Project Structure

```
.
├── alb.tf         # Application Load Balancer, Target Group, Listener
├── compute.tf     # EC2 Instances, Auto Scaling Group, Launch Template
├── iam.tf         # IAM Role and Policy for S3 access
├── main.tf        # Terraform provider configuration
├── outputs.tf     # Output values (ALB DNS, IPs)
├── README.md      # This file
├── s3.tf          # S3 bucket configuration
├── security.tf    # Security Group definitions
├── variables.tf   # Input variables for customization
└── vpc.tf         # VPC, Subnets, Gateways, Route Tables
```

## Inputs and Outputs

### Inputs (`variables.tf`)

| Name                     | Description                                               | Type   | Default            |
| ------------------------ | --------------------------------------------------------- | ------ | ------------------ |
| aws\_region              | The AWS region to deploy resources in.                    | string | "us-east-1"     |
| vpc\_cidr                | The CIDR block for the VPC.                               | string | "10.16.0.0/16"     |
| public\_subnet\_1\_cidr  | CIDR for the first public subnet.                         | string | "10.16.1.0/24"     |
| public\_subnet\_2\_cidr  | CIDR for the second public subnet.                        | string | "10.16.2.0/24"     |
| private\_subnet\_1\_cidr | CIDR for the first private subnet.                        | string | "10.16.11.0/24"    |
| private\_subnet\_2\_cidr | CIDR for the second private subnet.                       | string | "10.16.12.0/24"    |
| instance\_type           | The EC2 instance type.                                    | string | "t2.micro"         |
| s3\_bucket\_name         | The globally unique name for the S3 bucket.               | string | "my-unique-app..." |
| my\_ip                   | Your local IP address for SSH access to the Bastion Host. | string | "0.0.0.0/0"        |

### Outputs (`outputs.tf`)

| Name                      | Description                                    |
| ------------------------- | ---------------------------------------------- |
| alb\_dns\_name            | The DNS name of the Application Load Balancer. |
| bastion\_host\_public\_ip | The public IP address of the Bastion Host.     |

## Cleaning Up

To destroy all resources created by this project:

```bash
terraform destroy
```

Type `yes` to confirm.