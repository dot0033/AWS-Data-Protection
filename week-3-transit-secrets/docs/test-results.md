## TLS Certificate Tests

| Test ID | Test | Expected Result | Actual Result | Status |
|---|---|---|---|---|
| TLS-01 | Inspect refreshed local TLS certificate | Certificate details are displayed | Self-signed `api.week3.test`; RSA 2048; SAN includes `api.week3.test`, `localhost`, and `127.0.0.1` | PASS |
| TLS-02 | Compare public-key hashes | Hashes match | Certificate and private-key-derived public-key SHA-256 hashes matched | PASS |

### Notes

- Refreshed with OpenSSL on 4 December 2026 for a local demonstration.
- Validity: 4 December 2026 21:34:55 UTC through 6 December 2026 21:34:55 UTC.
- The certificate is self-signed, not publicly trusted, and not issued by ACM.
- This matching test does not prove that a live TLS connection was tested.
- The public certificate and verification details are in `evidence/tls/08-refreshed-local-certificate.pem` and `.txt`.
- The private key stays outside the repository at `/tmp/week3-tls-lab/server.key` with file mode `600`.

## API Security Tests

| Test ID | Test | Expected Result | Actual Result | Status |
|---|---|---|---|---|
| API-01 | Health endpoint | Returns HTTP 200 and healthy status | Passed in pytest | PASS |
| API-02 | Protected endpoint without token | Request is rejected with HTTP 401 | Passed in pytest | PASS |
| API-03 | Protected endpoint with valid token | Request is authorized | Passed in pytest | PASS |
| API-04 | Protected endpoint with invalid token | Request is rejected with HTTP 401 | Passed in pytest | PASS |
| API-05 | Protected endpoint when token is not configured | Returns HTTP 503 | Passed in pytest | PASS |

### API Test Notes

- Test framework: pytest 9.1.1.
- Application framework: FastAPI.
- Latest recorded run: 5 passed, 0 failed.
- A Starlette deprecation warning related to `httpx` appeared; it did not cause test failures.
- Automated tests were run locally. This does not mean the API was deployed to AWS.

## AWS Parameter Store Tests

| Test ID | Test | Expected Result | Actual Result | Status |
|---|---|---|---|---|
| AWS-01 | Read `/week3/dev/app-name` | Parameter value is returned | Returned `week3-demo-api`, type `String`, version 1 | PASS |
| AWS-02 | Verify encrypted `SecureString` parameter | Encrypted value is stored and can be decrypted with permission | Retrieved encrypted ciphertext without `--with-decryption`; recovered the expected test value with `--with-decryption`; type `SecureString`, version 1 | PASS |

### AWS Test Notes

- Region: `eu-central-1`.
- `/week3/dev/app-name` remains a standard `String`; it was not modified.
- `/week3/dev/demo-secret` is a standard-tier `SecureString` encrypted using AWS KMS.
- Reading the `SecureString` without `--with-decryption` returned ciphertext; reading it with `--with-decryption` returned the expected test value.
- The test value is a harmless demo value, not a real credential.

## Current Review Run — 22 October 2026

- Environment: Python 3.14.4 in the local `.venv-review` virtual environment.
- Frameworks: pytest 9.1.1 and FastAPI.
- Result: 5 passed, 0 failed, 1 deprecation warning.
- Evidence: `evidence/api/06-pytest-results-review.txt`.
- Warning: `StarletteDeprecationWarning` reports that using `httpx` with `starlette.testclient` is deprecated. The warning did not cause test failures.
- Scope: These tests ran locally. They do not demonstrate deployment of the API to AWS.
- Previous test evidence has been retained unchanged.
