#!/usr/bin/env bash
# Generate and verify an ephemeral local certificate outside tracked source.
set -euo pipefail
command -v openssl >/dev/null 2>&1 || { echo "OpenSSL is required." >&2; exit 1; }
OUT_DIR="${TLS_OUTPUT_DIR:-${TMPDIR:-/tmp}/week3-tls-lab}"
TLS_HOSTNAME="${TLS_HOSTNAME:-api.week3.test}"
[[ "$TLS_HOSTNAME" =~ ^[A-Za-z0-9.-]+$ ]] || { echo "TLS_HOSTNAME must be a DNS hostname." >&2; exit 1; }
mkdir -p "$OUT_DIR"
chmod 700 "$OUT_DIR"
KEY="$OUT_DIR/server.key"
CERT="$OUT_DIR/server.crt"

openssl req -x509 -newkey rsa:2048 -sha256 -nodes -days 2 \
  -keyout "$KEY" -out "$CERT" -subj "/CN=$TLS_HOSTNAME" \
  -addext "subjectAltName=DNS:$TLS_HOSTNAME,DNS:localhost,IP:127.0.0.1" >/dev/null 2>&1
chmod 600 "$KEY"

cert_hash="$(openssl x509 -in "$CERT" -pubkey -noout | openssl pkey -pubin -outform DER | openssl dgst -sha256 | awk '{print $NF}')"
key_hash="$(openssl pkey -in "$KEY" -pubout -outform DER | openssl dgst -sha256 | awk '{print $NF}')"
[[ "$cert_hash" == "$key_hash" ]] || { echo "Certificate/key mismatch." >&2; exit 1; }
openssl x509 -in "$CERT" -noout -subject -issuer -dates -ext subjectAltName
printf 'Certificate and private key public-key hashes match.\nOutput: %s\n' "$OUT_DIR"
