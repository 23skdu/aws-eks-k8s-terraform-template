# Roadmap

This project is released under the [Unlicense](https://unlicense.org).


## P1 - KMS/SSE/State Encryption Hardening (PQC-Ready Key Management)

This repo is infrastructure (Terraform), not application crypto. The goal is to harden data-at-rest controls for Terraform state and cluster-adjacent storage, and make key management ready for post-quantum (PQC) hybrid envelope-encryption workflows used by applications.

### Current inventory

| Area | Current control | Gap / risk |
|---|---|---|
| Terraform state S3 bucket (`modules/statebucket`) | Versioning enabled; SSE-KMS (`aws:kms`) with CMK; bucket key enabled; public access blocked; lifecycle for noncurrent versions; optional access logs | No explicit bucket policy denying non-TLS or unencrypted `PutObject`; no KMS key policy/rotation-period tuning surface beyond module default; no object-lock/WORM option for compliance |
| State lock DynamoDB (`modules/statebucket`) | SSE enabled with KMS CMK; PITR enabled | CMK details/rotation managed in KMS module; no app-layer field encryption (not needed for lock table) |
| KMS CMK (`modules/kms`) | Customer-managed symmetric key; `enable_key_rotation=true`; alias; policy allows root/EKS/EC2 grants | No configurable rotation period; no explicit key spec/usage validation; no multi-key strategy for state vs workloads; no PQC key material (AWS KMS is symmetric/classical-managed; PQC readiness is via app-layer hybrid envelope + KMS-backed KEK) |
| EKS secrets / EBS (`modules/eks`) | EKS secrets envelope encryption via KMS; node EBS encrypted with KMS key; IMDSv2 required | CloudWatch log group not CMK-encrypted by module option; no configurable key policy separation |
| General | Terratest plan/golden coverage exists | Tests do not assert TLS-only/SSE enforcement policies or KMS rotation settings |

### P1.1 - S3 state bucket hardening
- [ ] Add S3 bucket policy requiring TLS (`aws:SecureTransport=true`) and denying incorrect encryption headers when applicable.
- [ ] Expose state-bucket encryption/KMS settings as variables (KMS key ARN required, bucket key enabled default true, optional expected SSE algorithm header guard).
- [ ] Add optional access logging bucket/target prefix validation and lifecycle tuning variables.
- [ ] Consider optional S3 Object Lock mode/retention for regulated environments (default off).

### P1.2 - KMS CMK hardening / PQC-ready key management
- [ ] Add KMS variables for `rotation_period_in_days` (default 90), key description/tags, and explicit symmetric defaults (`key_spec=SYMMETRIC_DEFAULT`, `key_usage=ENCRYPT_DECRYPT`).
- [ ] Keep automatic rotation enabled; document rotation as KEK rotation and require app-layer DEK rewrap workflow for PQC-hybrid envelope encryption.
- [ ] Add outputs/docs for key ARN/alias/rotation period; document split-key strategy (state, logs, EKS secrets/EBS, app data).
- [ ] Add roadmap note: PQC readiness means application data uses NIST PQC/hybrid ML-KEM-wrapped DEKs; AWS KMS CMK remains a classical KEK/root of trust until AWS provides PQC-native primitives.

### P1.3 - EKS/logging encryption hardening
- [ ] Add optional CMK encryption for EKS CloudWatch log group.
- [ ] Ensure all module docs/README mention KMS/SSE/TLS requirements and rotation runbook.

### P1.4 - Terratest / CI
- [ ] Update Terratest plan/unit/golden tests to assert state-bucket policy statements (deny non-TLS / require SSE-KMS), KMS rotation period, and new variables.
- [ ] Add `make`/CI checks for `terraform fmt/validate/tflint/tfsec/checkov` on changed modules (where available).

### P1.5 - Migration / operations
- [ ] Document state migration: create CMK, enable bucket policy/SSE, re-encrypt existing objects, verify DynamoDB lock table encryption.
- [ ] Document key rotation runbook and emergency disable procedure (break-glass only).
- [ ] Document PQC-ready app integration pattern: client-side envelope encryption with ML-KEM hybrid key wrapping; store wrapped DEK metadata alongside object.
