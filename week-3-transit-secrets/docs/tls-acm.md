# TLS and AWS Certificate Manager

## 1. Objective

This document records the local TLS certificate demonstration and explains the prerequisites for using AWS Certificate Manager (ACM) with a public domain.

## 2. Refreshed Local OpenSSL Demonstration

A short-lived, self-signed certificate was generated locally with `scripts/02-local-tls.sh` on 4 December 2026.

| Property | Result |
|---|---|
| Common Name | `api.week3.test` |
| Issuer | `api.week3.test` (self-signed) |
| Key type and size | RSA 2048 bits |
| Validity | 4 December 2026 21:34:55 UTC to 6 December 2026 21:34:55 UTC |
| Subject Alternative Names | `DNS:api.week3.test`, `DNS:localhost`, `IP:127.0.0.1` |
| Certificate SHA-256 fingerprint | `CC:68:28:56:77:54:8E:41:3A:5B:FD:2F:0C:E0:42:C0:99:23:D7:2C:EC:54:06:F8:46:23:4F:29:A2:39:70:4A` |

The generated certificate and private key are stored locally in `/tmp/week3-tls-lab`. The script sets the directory permissions to `700` and the private key permissions to `600`. The private key is not included in GitHub. The public certificate PEM and verification report are recorded in `evidence/tls/`.

This refreshed certificate is for a local demonstration only and expires on 6 December 2026. Generate another short-lived certificate with the script before a later demonstration.

## 3. Public-Key Matching Test

The script extracts the public key from the certificate and derives a public key from the private key, then compares their SHA-256 hashes. For the refreshed certificate, both hashes were:

    158ac83ae56cfb2f5c10209469bebbb0b97d442f61a56da3b922ca3bc9063800

A matching hash confirms that the certificate and private key are a pair. It does not establish that browsers trust the certificate or prove that a live TLS connection works.

## 4. Self-Signed Certificate Limitations

The certificate is self-signed. It is useful for a controlled local demonstration but is not automatically trusted by browsers or external clients. The reserved `.test` hostname is not a public domain, and the certificate is not issued by ACM.

## 5. AWS Certificate Manager Concepts

ACM manages supported certificates for integration with eligible AWS services. A public certificate requires a registered domain under the user's control and successful domain validation, commonly by adding a DNS CNAME record. A certificate also needs to be attached to an eligible service before it protects a public endpoint.

A production workflow should select the required names, complete domain validation, attach the certificate to a supported service, monitor status and renewal, and protect any separately managed private keys.

No ACM certificate was requested or issued for this lab: no public domain is owned for validation. The ACM script is prepared for later use but does not buy a domain, edit DNS, or attach a certificate to a service.

## 6. Evidence

- `evidence/tls/06-local-certificate.png` — prior certificate inspection screenshot.
- `evidence/tls/07-certificate-key-match.png` — prior public-key matching screenshot.
- `evidence/tls/08-refreshed-local-certificate.pem` — refreshed public certificate only; no private key.
- `evidence/tls/08-refreshed-local-certificate.txt` — generation details, fingerprint, and key-match result.

## 7. Scope Limitations

This project generated and inspected a local self-signed certificate and verified its public-key match. It does not claim that a public ACM certificate was issued, that a public domain was configured, or that a production TLS endpoint was deployed.
