# terraform-vulnetix-aws-siem-shipping

[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/Vulnesis/terraform-vulnetix-aws-siem-shipping)

Ships an AWS account's logs to Vulnesis Guardian, the Vulnesis SIEM. This is the Terraform form of the CloudFormation stack the Guardian Sources page launches, with the same resource names, so use one or the other in each region.

It creates three Firehose delivery streams that post to `ingest.vulnes.is` over HTTPS with your Guardian ingest token:

- `vulnetix-siem-flow`: VPC flow logs for the VPCs you name, in the format Guardian parses.
- `vulnetix-siem-dns`: Route 53 Resolver query logs for the same VPCs.
- `vulnetix-siem-cloudtrail`: CloudTrail management write events and console sign-ins, through an EventBridge rule.

Batches Guardian refuses after five minutes of retries land in `vulnetix-siem-errors-<account>-<region>`, kept for 14 days by default. Nothing here grants Vulnesis any access to the account.

The error bucket blocks public access, is encrypted (SSE-S3), is versioned with noncurrent versions expired on the same schedule, and denies any request not made over TLS. Set `access_log_bucket` to an existing log bucket to turn on S3 server access logging for it. The module does not replicate the bucket or add CloudTrail S3 data events: the batches are short-lived, and data events belong to the account trail.

## Usage

```hcl
module "vulnetix_siem" {
  source  = "vulnesis/aws-siem-shipping/vulnesis"
  version = "2.0.0-rc.1"

  ingest_token = var.guardian_ingest_token # gdn_..., from the Guardian Sources page
  vpc_ids      = ["vpc-0abc1234def567890"]
}
```

The registry address is the OpenTofu registry's. With Terraform, use the repository as the source and leave `version` out:

```hcl
  source = "git::https://github.com/Vulnesis/terraform-vulnesis-aws-siem-shipping.git?ref=v2.0.0-rc.1"
```

2.0.0-rc.1 is a release candidate: `~> 1.0`, `>= 1.0` and a module call without a version never select it. The [changelog](CHANGELOG.md) has the upgrade steps and what to set if you stay on 1.0.0.

With no `vpc_ids`, only CloudTrail is sent. CloudTrail events reach EventBridge only while a trail logs management events. The trail from [terraform-vulnetix-aws-onboarding](https://github.com/Vulnesis/terraform-vulnetix-aws-onboarding) does, and so does any organisation trail.

- [examples/minimal](examples/minimal): CloudTrail only, the token from a variable.
- [examples/complete](examples/complete): every input, VPCs found by tag and the token read from Secrets Manager.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| `ingest_token` | The Guardian ingest token (`gdn_...`) from the Guardian Sources page. Sensitive. | `string` | n/a | yes |
| `ingest_host` | The Guardian ingest host. A vulnetix.com host is used as its vulnes.is one; any other host is used as given. | `string` | `"ingest.vulnes.is"` | no |
| `brand` | `"vulnesis"` or `"vulnetix"`. No effect; accepted so that a configuration that sets it stays valid. | `string` | `"vulnesis"` | no |
| `vpc_ids` | VPCs to send flow logs and DNS query logs for. Empty sends CloudTrail only. | `list(string)` | `[]` | no |
| `send_flow_logs` | Send VPC flow logs for `vpc_ids`. | `bool` | `true` | no |
| `send_resolver_logs` | Send Route 53 Resolver query logs for `vpc_ids`. | `bool` | `true` | no |
| `send_cloudtrail` | Send CloudTrail management write events and console sign-ins. | `bool` | `true` | no |
| `error_retention_days` | Days to keep refused batches. | `number` | `14` | no |
| `force_destroy_error_bucket` | Let `terraform destroy` delete the error bucket while it holds batches. | `bool` | `false` | no |
| `access_log_bucket` | Existing bucket that receives server access logs for the error bucket. `null` leaves logging off. | `string` | `null` | no |
| `access_log_prefix` | Key prefix for those logs; the bucket name is appended. | `string` | `"s3-access/"` | no |
| `tags` | Tags for every resource that takes them. `ManagedBy = "terraform"` is always added. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| `stream_names` | The delivery stream names, by kind (`flow`, `dns`, `cloudtrail`). |
| `stream_arns` | The delivery stream ARNs, by kind. |
| `error_bucket` | The bucket holding refused batches. |
| `flow_log_ids` | The VPC flow log ids, by VPC id. |
| `resolver_query_log_config_id` | The Resolver query logging config, or null when resolver logs are off. |
| `cloudtrail_rule_arn` | The EventBridge rule, or null when CloudTrail is off. |

## Requirements

| Name | Version |
|------|---------|
| terraform or OpenTofu | >= 1.5.0 |
| hashicorp/aws | >= 6.0 |

## The ingest token

Firehose sends the token as the access key on every delivery, and the AWS provider keeps a Firehose access key in the Terraform state. Pass the token from a secret store, as the complete example does, and keep the state encrypted. To rotate it, issue a new token on the Guardian Sources page and apply with the new value.

## Ingest host

The streams deliver to `ingest.vulnes.is`. An `ingest_host` on vulnetix.com is used as its vulnes.is address: subdomain labels are joined by hyphens (`api.vdb.vulnetix.com` is `api-vdb.vulnes.is`) and a port is kept. Any other host is used as given. Applying this version to streams that deliver to the old host changes their endpoint URL in place.

## Development

CI runs `terraform fmt -check`, `terraform validate` and `tflint` (with the AWS ruleset) on the module and both examples.

## License

[MPL-2.0](LICENSE)
