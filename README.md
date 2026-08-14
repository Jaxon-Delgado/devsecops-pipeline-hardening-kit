# DevSecOps Pipeline Hardening Kit

Reusable security gates for Concourse CI: secret scanning, SAST, dependency
scanning, container image scanning, IaC scanning, and Vault-based secrets.

Full context, decisions, and the build checklist live in the second-brain
vault: `Reference/Projects/Homelab/Career-Skill-Projects/lab-devsecops-pipeline-hardening.md`.
Claude Code project memory lives in `CLAUDE.md` at this repo's root.

## Layout

- `CLAUDE.md` — project memory Claude Code reads every session
- `.claude/` — settings, hooks, one subagent (`security-auditor`), one skill
  (`add-security-gate`) — scaffolded from the vault's
  `claude-code-project-structure-template.md`
- `pipeline-templates/` — the actual Concourse task fragments: gitleaks,
  Semgrep, Trivy, tfsec, and a Vault secrets-fetch task

## Trying it out

`pipelines/test-pipeline.yml` wires all five fragments together into one
runnable pipeline that scans this repo itself — useful for confirming the
gates actually work on your Concourse instance before wiring them into a
real project.

1. Push this repo somewhere your Concourse worker can reach (a homelab git
   server, GitHub, etc.) — it isn't a git repo yet locally.
2. `cp pipelines/params.example.yml pipelines/params.local.yml` and fill in
   the real git URL and Vault AppRole values (this file is gitignored).
3. `fly -t <TARGET> set-pipeline -p devsecops-kit-test -c pipelines/test-pipeline.yml -l pipelines/params.local.yml`
4. `fly -t <TARGET> unpause-pipeline -p devsecops-kit-test` then
   `fly -t <TARGET> trigger-job -j devsecops-kit-test/security-gates -w`

The image-scan leg builds a throwaway Alpine image just to give Trivy
something to scan (this repo has no app image of its own) — swap that leg
for a project's real Dockerfile build when reusing the pipeline elsewhere.
tfsec will report no findings until there's actual Terraform in the repo —
that's expected for this smoke test, it's just confirming the wiring.

## First steps (from the vault checklist)

1. Stand up Vault (dev mode first) as its own LXC
2. Wire the Semgrep task into one real pipeline
3. Add dependency + image + IaC scanning
4. Swap Vault in as the secrets source
5. Apply the whole template to SmokingDay
