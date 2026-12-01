# vuln-api

A deliberately vulnerable FastAPI service and Terraform configuration used to demonstrate a security-gated CI/CD pipeline. Every flaw is planted so a pipeline gate has something to block, then fixed in its own pull request to leave a reviewable before-and-after trail. **Do not deploy this anywhere real.** The Terraform is scanned but never applied.

The pipeline is assembled from reusable stages in [ci-templates](https://github.com/ljanderson/ci-templates).

## Pipeline

```
                    ┌─> sast       (Semgrep)
                    ├─> container  (build + Trivy)
secrets (gitleaks) ─┼─> iac        (terraform validate + Checkov)
                    └─> test       (pytest inside the app image)

workflow-lint (actionlint + zizmor) runs in parallel
```

Secrets scanning runs first; a leaked credential stops every other stage. Findings from each scanner are published to **Security → Code scanning**. Branch protection on `main` requires every stage to pass.

## Planted findings

| Gate | Planted finding | Location | Fix PR |
| --- | --- | --- | --- |
| Secrets | Hardcoded AWS-style key pair (randomly generated, not real) | `config/settings.py` | _pending_ |
| Code | SQL injection via f-string query | `app/main.py` | _pending_ |
| Container | End-of-life base image (Debian buster), runs as root | `Dockerfile` | _pending_ |
| Dependencies | `requests` 2.19.1, `urllib3` 1.23 with known CVEs | `requirements.txt` | _pending_ |
| IaC | S3 bucket public-read, public access block disabled | `terraform/main.tf` | _pending_ |
| IaC | SSH and Postgres open to 0.0.0.0/0 | `terraform/main.tf` | _pending_ |

The test suite includes a strict `xfail` regression test for the SQL injection. It must fail while the bug exists; once the fix lands the test passes, the strict marker turns that into a failure, and the fix PR removes the marker so the test permanently guards against regression.

## Design decisions

- **Templates over copy-paste.** Security stages live in `ci-templates` so every project gets the same gates and fixes land in one place. Project-specific stages (here, `test`) stay local.
- **First-party templates pinned to `@v1`, third-party actions pinned to SHAs.** Enforced by zizmor policy in `.github/zizmor.yml`.
- **Dependabot updates Actions only**, with a 7-day cooldown. Python and base-image updates are left to the fix PRs on purpose.
- **Tests run inside the shipped image**, so they exercise the same Python version and dependencies as production would.
- **Risk acceptance is explicit.** Checkov findings that are not worth fixing for this project are skipped through the template's `skip-checks` input with a written reason, never silently.

## Running

Everything runs in GitHub Actions; nothing needs to be installed locally. To run the app with Docker:

```bash
docker build -t vuln-api .
docker run -p 8000:8000 vuln-api
curl "localhost:8000/users?name=alice"
curl "localhost:8000/users?name=' OR '1'='1"   # returns every user
```
