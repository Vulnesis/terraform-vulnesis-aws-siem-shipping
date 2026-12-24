variable "ingest_token" {
  description = "The Guardian ingest token (gdn_...) from the Guardian Sources page, shown once there. Firehose sends it as the access key on every delivery. Pass it from a secret store; it is kept in the Terraform state like any Firehose access key, so keep the state encrypted."
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^gdn_[A-Za-z0-9_-]{20,64}$", var.ingest_token))
    error_message = "The ingest_token must be a Guardian ingest token: gdn_ followed by 20 to 64 letters, digits, underscores or hyphens."
  }
}

variable "ingest_host" {
  description = "The Guardian ingest host. Change it only when Vulnesis support asks you to. A vulnetix.com host is used as its vulnes.is one (ingest.vulnetix.com is ingest.vulnes.is); any other host is used as given."
  type        = string
  default     = "ingest.vulnes.is"

  validation {
    condition     = !can(regex("(?i)(^|\\.)vulnetix\\.app(:[0-9]+)?$", var.ingest_host))
    error_message = "The ingest_host must not be on vulnetix.app, which is not in use. Leave it out to use ingest.vulnes.is."
  }
}

# tflint-ignore: terraform_unused_declarations
variable "brand" {
  description = "Either \"vulnesis\" or \"vulnetix\". It has no effect: the streams deliver to vulnes.is for both. Accepted so that a configuration that sets it stays valid."
  type        = string
  default     = "vulnesis"

  validation {
    condition     = contains(["vulnetix", "vulnesis"], var.brand)
    error_message = "The brand must be \"vulnetix\" or \"vulnesis\"."
  }
}

variable "vpc_ids" {
  description = "The VPCs to send flow logs and DNS query logs for (vpc-...). Leave empty to send CloudTrail only."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for v in var.vpc_ids : can(regex("^vpc-[0-9a-f]+$", v))])
    error_message = "Each vpc_ids entry must be a VPC id, such as vpc-0abc123."
  }
}

variable "send_flow_logs" {
  description = "Whether to send VPC flow logs for vpc_ids."
  type        = bool
  default     = true
}

variable "send_resolver_logs" {
  description = "Whether to send Route 53 Resolver query logs for vpc_ids."
  type        = bool
  default     = true
}

variable "send_cloudtrail" {
  description = "Whether to send CloudTrail management write events and console sign-ins. They reach EventBridge only while a trail logs management events, such as the Vulnetix onboarding pipeline's."
  type        = bool
  default     = true
}

variable "error_retention_days" {
  description = "How many days to keep batches Guardian refused after five minutes of retries."
  type        = number
  default     = 14

  validation {
    condition     = var.error_retention_days >= 1
    error_message = "The error_retention_days must be at least 1."
  }
}

variable "force_destroy_error_bucket" {
  description = "Whether terraform destroy may delete the error bucket while it still holds failed batches."
  type        = bool
  default     = false
}

variable "access_log_bucket" {
  description = "Name of an existing bucket that receives S3 server access logs for the error bucket. Null leaves access logging off, since it needs a separate bucket the module does not create."
  type        = string
  default     = null
}

variable "access_log_prefix" {
  description = "Key prefix for the error bucket's access logs in access_log_bucket. The bucket name is appended."
  type        = string
  default     = "s3-access/"
}

variable "tags" {
  description = "Tags for every resource that takes them. ManagedBy = terraform is always added."
  type        = map(string)
  default     = {}
}
