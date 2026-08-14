# DevSecOps Pipeline Hardening Kit

## What this project is

A reusable "golden pipeline" template that adds real security gates to Concourse
CI: SAST, dependency scanning, container image scanning, IaC scanning, and
HashiCorp Vault for secrets instead of `.env` files. It's not an app — it's a
set of Concourse task fragments any homelab project can plug into.

This closes the secrets-management decision deferred in the original Concourse
ADR, and generalizes the pipeline work already scoped for SmokingDay. SmokingDay
is the intended first real-world application of this template.

Full background: `Reference/Projects/Homelab/Career-Skill-Projects/lab-devsecops-pipeline-hardening.md`
in the second-brain vault.

## Architecture

- **CI**: existing homelab Concourse deploy — no new compute needed for the
  pipeline logic itself.
- **Secrets**: HashiCorp Vault OSS, its own LXC, dev mode first then a real
  backend (file or Consul storage).
- **Scanners** (all open-source, all free/local):
  - Secret scanning — gitleaks, full git history, gates anything pushed to a remote
  - SAST — Semgrep
  - Dependency scanning — grype / npm audit / pip-audit (stack-dependent)
  - Container image scanning — Trivy, gates any image push
  - IaC scanning — tfsec or Checkov, for Terraform-based projects

## Conventions

- Every scan step is a standalone Concourse task fragment in
  `pipeline-templates/`, meant to be `include`d or copy-pasted into a
  project's own `pipeline.yml` — not a monolithic shared pipeline.
- Scan steps fail the build by default (non-zero exit blocks the gate).
  Any exceptions/allowlists live in the *consuming* project's repo, never
  here — this repo stays generic.
- No real secrets, tokens, or Vault addresses committed here — placeholders
  only (`<VAULT_ADDR>`, `<ROLE_ID>`).
- Task fragments target Concourse's `task` step format (not full pipelines)
  so they compose into any existing pipeline shape.

## Standing decisions

- Vault runs in its own LXC, separate from the Concourse workers — keeps
  secrets infra independent of CI compute lifecycle.
- Concourse's **native Vault credential manager** is the default way pipelines
  get secrets; `vault-secrets-task.yml` is the fallback for tools that need a
  secrets file on disk. Native keeps secrets off the worker filesystem and
  inside Concourse's log redaction.
- Secret scanning runs before any build step and again before any push to a
  git remote — a "gates run, then we commit" pipeline that only scans up front
  can still leak whatever the pipeline itself generates.
- SmokingDay is the first project this gets applied to, since its AWS ADR
  already assumed a hardened pipeline would exist.
- tfsec is the default IaC scanner (Checkov is the fallback if a ruleset gap
  shows up later).

## Status

Scaffolded 2026-08-11, not yet applied to a real pipeline. See the starter
checklist in the vault note for build order.
