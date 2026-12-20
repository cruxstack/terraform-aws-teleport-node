# terraform-aws-teleport-node

Terraform module to run a self-healing group of EC2 instances that join an
existing Teleport Cloud cluster as SSH, app or database service nodes.

## Features

- Nodes install Teleport and join the cluster on boot, with no manual steps
- Each node installs the cluster's current stable Teleport release on the
  latest Amazon Linux 2023
- Instances are replaced weekly, so nodes stay up to date
- Database service nodes get the IAM permissions for RDS and Redshift
  discovery and IAM authentication
- Spot instances across several instance types by default
- System, cloud-init and Teleport logs shipped to CloudWatch Logs
- No public IPs, IMDSv2 required, and SSM Session Manager access

## Usage

```hcl
module "teleport_node" {
  source = "github.com/cruxstack/terraform-aws-teleport-node?ref=v0.x.x"

  tp_domain = "example.teleport.sh"
  tp_join_config = {
    token_name = "aws-nodes"
  }
  tp_config = {
    ssh_service = { enabled = true }
  }

  vpc_id         = "vpc-0123456789abcdef0"
  vpc_subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]

  experimental_mode = false
  aws_account_id    = "123456789012"
  aws_region_name   = "us-east-1"
  aws_kv_namespace  = "teleport-node"
}
```

The cluster needs a join token named in `tp_join_config` that admits this AWS
account, such as an `iam` token from
[terraform-teleport-configuration](https://github.com/cruxstack/terraform-teleport-configuration).
Instances get no public IP, so the subnets need outbound internet access.

`aws_account_id`, `aws_region_name` and `aws_kv_namespace` are required but
not used yet.

## Inputs

This module also accepts the [`cloudposse/label/null`](https://registry.terraform.io/modules/cloudposse/label/null/latest) context inputs, such as `name`, `tags` and `context`.

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `tp_domain` | Domain of the Teleport cluster, such as `example.teleport.sh`. Nodes join through its proxy on port 443. | `string` | n/a | yes |
| `tp_join_config` | Join token name and join method (`iam` by default). | `object` | n/a | yes |
| `vpc_id` | ID of the VPC | `string` | n/a | yes |
| `experimental_mode` | Toggle for experimental mode. | `bool` | n/a | yes |
| `aws_account_id` | AWS account ID. | `string` | n/a | yes |
| `aws_region_name` | AWS region name. | `string` | n/a | yes |
| `aws_kv_namespace` | AWS key-value namespace. | `string` | n/a | yes |
| `tp_config` | Teleport services to run, such as `ssh_service`, `app_service` and `db_service`, merged into the node config. | `object` | `{}` | no |
| `tp_edition` | Teleport edition passed to the install script, such as `cloud`. | `string` | `"cloud"` | no |
| `vpc_subnet_ids` | IDs of subnets. | `list(string)` | `[]` | no |
| `vpc_security_group_ids` | IDs of security groups to attach to the EC2 instances. | `list(string)` | `[]` | no |
| `instance_capacity` | Autoscaling group capacity configuration. | `object` | `{}` | no |
| `instance_types` | List of instance types and their weighted capacity to be used. | `list(object)` | `[...]` | no |
| `instance_spot` | Configuration of spot instances | `object` | `{}` | no |
| `instance_key_name` | Name of existing SSH key to be assigned to instances. | `string` | `""` | no |
| `ssm_sessions` | SSM Session Manager configuration with optional bucket for session logs. | `object` | `{}` | no |

See the [registry](https://registry.terraform.io/modules/cruxstack/teleport-node/aws/latest?tab=inputs)
for every input.

## Outputs

| Name | Description |
| --- | --- |
| `security_group_id` | ID of the nodes' security group. |
| `security_group_name` | Name of the nodes' security group. |
| `teleport_config` | Teleport config written to the nodes. |
| `teleport_version` | Teleport version on the cluster's stable upgrade channel. |

## Database access

To run the database service with AWS discovery, list what to discover in
`tp_config.db_service.aws`:

```hcl
tp_config = {
  db_service = {
    enabled = true
    aws = [{
      types   = ["rds"]
      regions = ["us-east-1"]
      tags    = { teleport = "enabled" }
    }]
  }
}
```

When `db_service.aws` has an entry, the instance role gets the RDS, Redshift
and IAM permissions Teleport needs to discover databases and set up IAM
authentication.

## License

Apache-2.0. See [LICENSE](LICENSE).
