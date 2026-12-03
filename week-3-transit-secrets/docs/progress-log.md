# Week 3 Progress Log

## Session 1 — Project Setup

- Status: Project files and documentation are present locally.
- Project directory: `~/AWS-Data-Protection-upload-review/week-3-transit-secrets`
- Python environment: `.venv` was recorded during initial setup; the current verified test environment is `.venv-review`.
- Exact setup date: Not recorded.
- Evidence: Project documentation and source files.

## Session 2 — AWS Parameter Store

- Recorded date: 20 October 2026.
- Parameter name: `/week3/dev/app-name`
- Region: `eu-central-1` (Frankfurt).
- Tier: Standard.
- Parameter type: String.
- Recorded value: `week3-demo-api`.
- Result: Parameter existence and metadata were verified using AWS CLI.
- Additional test: `/week3/dev/demo-secret` was configured as a SecureString for demonstration.
- Evidence: `evidence/aws/01-parameter-created.png` and the parameter-read evidence file.
- Cost note: No new AWS resources should be created without checking potential costs first.

## Session 3 — API Security

- Application: FastAPI local demonstration in `src/api.py`.
- Health endpoint: `GET /health`.
- Protected endpoint: `GET /protected`.
- Authentication configuration: `DEMO_API_TOKEN` environment variable.
- Automated test result: 5 passed in the latest recorded run.
- Coverage: Health endpoint, missing token, unconfigured server token, valid token, invalid token.
- Evidence: `evidence/api/05-pytest-results.txt`.
- Deployment status: A deployment to AWS has not been confirmed.

## Session 4 — TLS, VPN, and Architecture

- Local TLS certificate and private-key match were checked.
- Certificate type: Local self-signed certificate.
- Certificate validity: Short-lived; verify its current validity before demonstrating it.
- Evidence: `evidence/tls/06-local-certificate.png` and `evidence/tls/07-certificate-key-match.png`.
- ACM: Public certificate deployment has not been confirmed.
- VPN/IPsec: Design documentation only; a live VPN connection has not been confirmed.
- Service-to-service communication: Architecture and security concepts documented.

## Session 5 — Final Review

- Latest recorded API test result: 5 passed.
- Documentation consistency review: README and core status wording reviewed.
- Initial secret scan: Selected sensitive filenames and common text patterns were checked; no matches were found in the inspected scope. This is not a guarantee that all files and images are free of secrets.
- Remaining review: Inspect evidence images and compare the final deliverables against the assignment requirements before sharing or publishing.
- Git branch, commit, and push: Not recorded; GitHub work is currently paused.
- Remaining work: Inspect evidence image contents, review files for accidental secrets before sharing, and confirm the final deliverables against the assignment requirements.

## Session 6 — Current Review Run

- Recorded date: 22 October 2026.
- Project directory: `~/AWS-Data-Protection-upload-review/week-3-transit-secrets`.
- Python environment: `.venv-review` using Python 3.14.4.
- Test framework: pytest 9.1.1.
- API test result: 5 passed, 0 failed, 1 deprecation warning.
- Evidence: `evidence/api/06-pytest-results-review.txt`.
- Warning: `StarletteDeprecationWarning` related to `httpx` and `starlette.testclient`; tests passed despite the warning.
- Scope: Local API tests only; AWS deployment remains unconfirmed.
- Git status: `.gitignore`, current test evidence, and documentation updates were prepared for staging and review; no commit or push performed.

## Session 7 — Repository Review and Reproducibility

- Review date: 4 December 2026.
- Reproduced the API tests from the Week 3 directory: 5 passed, 0 failed, 1 Starlette/httpx deprecation warning.
- Added repeatable scripts for the harmless Parameter Store demonstration, local TLS certificate generation and verification, and confirmed cleanup of only the two named demo parameters.
- Verified all shell scripts parse and the generated TLS certificate has the expected localhost SAN and matching private key.
- AWS lab was not run: AWS CLI credentials are not configured in this environment. ACM issuance and VPN deployment remain documented designs because they need a controlled domain and network endpoints, respectively.
- No AWS resources were created. No commit or push performed.

## Session 8 — ACM and VPN Deployment Preparation

- Review date: 4 December 2026.
- Added an ACM public-certificate request script with DNS-validation record output and a confirmation-protected cleanup script.
- Added a static-routing Site-to-Site VPN CloudFormation template, preflight checks for an existing VGW, VPC CIDR overlap and route table ownership, and a confirmation-protected deploy/delete workflow.
- Tunnel configuration is stored outside Git with restrictive permissions; it contains authentication material and must be protected.
- AWS CLI authentication was attempted with `aws login --remote`. The authorization code did not reach the CLI process, so credentials remain unavailable and no AWS resource was deployed.
- User reports they have no domain and no remote VPN device/network. ACM issuance and an operational Site-to-Site tunnel therefore remain pending those prerequisites. A simulated customer gateway would need separate cost approval because the VPN and compute resources are billed.

## Session 9 — Local TLS and VPN/IPsec Simulation

- Review date: 4 December 2026.
- Selected reserved hostname `api.week3.test` for local TLS demonstration; no public domain was purchased. ACM public issuance remains pending a domain under user control and DNS validation.
- Updated the local certificate script to generate a short-lived cert with SANs for `api.week3.test`, `localhost`, and `127.0.0.1`; verified the SANs and matching public/private key pair.
- Added a no-cost, deterministic VPN/IPsec routing and negotiation tabletop simulation covering 8 expected success/failure outcomes. It explicitly does not implement IKE/IPsec cryptography, exchange packets, or create a live tunnel.
- Simulation result: 8/8 scenarios matched expected behavior. Shell syntax and `git diff --check` passed.
- Python API tests could not be rerun in this workspace because `pytest` is not installed; the previously recorded result remains 5 passed. No AWS resources were created.
