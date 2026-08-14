---
name: add-security-gate
description: Use when adding a new security scan step (SAST, dependency, container image, or IaC scanning) to a Concourse pipeline in this project or a consuming project. Auto-invoke on requests like "add a Trivy scan" or "wire up tfsec for this pipeline".
---

# Add Security Gate

Adds one security gate to a Concourse pipeline using this kit's task
fragments as the source of truth.

## Steps

1. Identify which gate is being added: SAST (Semgrep), dependency scanning
   (grype/npm audit/pip-audit — pick based on the consuming project's
   language), container image scanning (Trivy), or IaC scanning
   (tfsec/Checkov).
2. Copy the matching fragment from `pipeline-templates/` into the target
   pipeline's task list. Do not modify the fragment in place if this *is*
   the kit repo — modify a copy.
3. Confirm the step is wired to **fail the build** on findings (non-zero
   exit blocks downstream steps) — see CLAUDE.md conventions.
4. If the step needs secrets (registry creds, Vault role), reference Vault
   via `<VAULT_ADDR>` / `<ROLE_ID>` placeholders — never inline credentials.
5. If this is being applied to a real project (e.g. SmokingDay), note the
   application in that project's own vault writeup, not here — this repo
   stays generic.

## Reference

Full checklist and rationale: `CLAUDE.md` in this repo, and the vault note
`lab-devsecops-pipeline-hardening.md`.
