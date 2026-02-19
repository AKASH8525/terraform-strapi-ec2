# Terraform EC2 Provisioning and Strapi Deployment

## Overview

This project demonstrates provisioning an AWS EC2 instance using **Terraform with a module-based structure**, generating and managing an SSH key pair using Terraform, and deploying a **Strapi application** on the EC2 instance.
The process includes infrastructure automation, secure access, manual application setup, and troubleshooting real-world issues encountered during deployment.

---

## Architecture

* **Terraform**

  * Provider: AWS
  * Modules:

    * `keypair` – Generates SSH key pair (`.pem`) using Terraform
    * `ec2` – Provisions EC2 instance and security group
* **Compute**

  * EC2 instance (Ubuntu AMI)
  * Default VPC
* **Application**

  * Strapi (latest version)
  * SQLite database (quickstart mode)
* **Access**

  * SSH using Terraform-generated PEM file
  * HTTP access on port `1337`

---

## Folder Structure

```
TERRAFORM-STRAPI-EC2/
├── .terraform/
├── modules/
│   ├── ec2/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── user_data.sh
│   └── keypair/
│       ├── main.tf
│       ├── outputs.tf
│       └── strapi-key.pem
├── main.tf
├── provider.tf
├── variables.tf
├── outputs.tf
├── terraform.tfstate
├── terraform.tfstate.backup
└── README.md
```

---

## Prerequisites

* AWS account
* IAM user with sufficient EC2 permissions
* AWS CLI configured
* Terraform installed
* SSH client
* Internet access from EC2

---

## Step-by-Step Process

### 1. Terraform Initialization

```bash
terraform init
```

Initializes Terraform, downloads providers, and prepares modules.

---

### 2. Infrastructure Provisioning

```bash
terraform apply
```

Terraform performs the following:

* Creates an SSH key pair using Terraform
* Saves the private key locally as `strapi-key.pem`
* Creates a security group allowing:

  * SSH (22)
  * HTTP access for Strapi (1337)
* Launches an EC2 instance in the default VPC

After completion, Terraform outputs the **EC2 public IP**.

---

### 3. SSH into the EC2 Instance

From the Terraform project root:

```bash
chmod 400 modules/keypair/strapi-key.pem
ssh -i modules/keypair/strapi-key.pem ubuntu@<EC2_PUBLIC_IP>
```

---

### 4. Manual Strapi Installation (Final Stable Approach)

Due to automation limitations and interactive prompts, Strapi was installed **manually** to ensure reliability.

#### Clean Installation Command

```bash
cd ~
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs build-essential python3 make gcc g++ git
npx create-strapi-app@latest strapi-app --quickstart
```

During setup:

* Select **Skip** when prompted for Strapi Cloud login
* Accept default options

---

### 5. Running Strapi

After installation completes, Strapi starts automatically.

Manual start (if required):

```bash
cd ~/strapi-app
npm run develop -- --host=0.0.0.0
```

---

### 6. Accessing the Application

* Admin panel:

  ```
  http://<EC2_PUBLIC_IP>:1337/admin
  ```
* Create admin user and verify application access.

<img width="770" height="442" alt="Screenshot 2026-02-02 120319" src="https://github.com/user-attachments/assets/d201dc82-f2bd-4a04-ad22-58ff84f650e7" />


---

## Errors Encountered and Resolutions

### 1. Node.js Version Incompatibility

* Strapi v5 requires Node.js >= 20
* Earlier attempts using Node 18 caused failures

**Resolution:** Standardized on Node.js 20.

---

### 2. Interactive Cloud Prompt in Automation

* `create-strapi-app` prompts for Strapi Cloud login
* Cloud-init and Terraform user data cannot handle interactive input

**Resolution:** Switched to manual installation.

---

### 3. Dependency Build Failures (sqlite3, sharp)

* Native modules required compilation
* Missing system dependencies caused build errors

**Resolution:** Installed `build-essential`, `python3`, `make`, `gcc`, and `g++`.

---

### 4. Yarn Compatibility Issues

* Older Strapi projects incompatible with modern Yarn versions

**Resolution:** Used npm instead of Yarn.

---

### 5. Permission Errors (EACCES)

* Project directory created with `sudo`
* npm could not create `node_modules`

**Resolution:**

```bash
sudo chown -R ubuntu:ubuntu ~/strapi-app
```

---

### 6. `strapi: not found` Error

* Dependencies were not installed or permission issues prevented binary creation

**Resolution:** Fixed ownership and reinstalled dependencies correctly.

---

## Key Learnings

* Terraform is well-suited for infrastructure provisioning but not for interactive application installers.
* Strapi installation is straightforward when:

  * Node version is correct
  * Permissions are handled properly
  * Interactive steps are performed manually
* Real-world DevOps workflows often combine automation with controlled manual steps.

---

## Conclusion

This project successfully demonstrates:

* Terraform-based EC2 provisioning with modular design
* Secure SSH key management using Terraform
* Practical deployment of a Strapi application
* Troubleshooting and resolving real-world deployment issues

---

branch:akash-k
