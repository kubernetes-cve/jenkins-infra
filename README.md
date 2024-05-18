# IaC repository to bring up Jenkins

This repository contains Terraform configurations to create an AWS EC2 instance along with all the necessary networking resources such as VPC, subnets, security groups, and more.


## Prerequisites

1. [Terraform](https://www.terraform.io/downloads.html) installed on your local machine.
2. AWS credentials configured on your local machine. This can be done using the AWS CLI:

    ```sh
    aws configure
    ```

## Usage

### Step 2: Initialize Terraform

Initialize the Terraform working directory. This step downloads the necessary provider plugins:

```sh
terraform init
```

### Step 3: Validate the configuration

Validate the Terraform configuration files to ensure there are no syntax errors or configuration issues:

```sh
terraform validate
```

### Step 4: Apply the configuration

Apply the Terraform configuration to create the resources. This step will prompt you for confirmation before proceeding. In order to skip that use:

```sh
terraform apply -auto-approve
```

To apply the configuration with a specific tfvars file (e.g., for production):

```sh
terraform apply -var-file="prod.tfvars" -auto-approve
```

### Step 5: Destroy the Resources (Optional)

If you want to remove the resources created by Terraform, you can run the following command. This step will also prompt you for confirmation before proceeding:

```sh
terraform destroy
```
