# Changelog

## 2.0.0-rc.1

A release candidate for 2.0.0. It has been planned against a 1.0.0 set-up, not yet applied.

**Changed (breaking)**

- The streams deliver to `ingest.vulnes.is` by default. An `ingest_host` on vulnetix.com is used as its vulnes.is address. One on vulnetix.app is refused.
- The error bucket is versioned, expires noncurrent versions on the same schedule, and refuses requests that do not use TLS.

**Added**

- `access_log_bucket` and `access_log_prefix`: S3 server access logs for the error bucket.
- `brand`: accepted, without effect.

**Upgrade**

1. Set `version = "2.0.0-rc.1"` and run `terraform init -upgrade`.
2. Read the plan: the delivery streams change in place to the new endpoint. The error bucket gets a policy and versioning, its lifecycle rule changes, and the events role policy is read again. Nothing is replaced or destroyed.
3. Apply, then check the Guardian Sources page for new events.

To stay on 1.0.0, set `ingest_host = "ingest.vulnes.is"`: its default host stopped working on 24 December 2026. Batches that could not be delivered are in the bucket named by the `error_bucket` output, for 14 days by default.

## 1.0.0

First release.
