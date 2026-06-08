#!/usr/bin/env python3
"""
SEPA Payment Transaction Signing Microservice
Runs inside Azure Confidential VM (AMD SEV-SNP enclave)
Authenticates to Key Vault via Managed Identity — no credentials embedded
"""

import logging
import os
from datetime import datetime, timezone

from azure.identity import ManagedIdentityCredential
from azure.keyvault.keys.crypto import CryptographyClient, SignatureAlgorithm
from flask import Flask, jsonify, request

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = Flask(__name__)

KEY_VAULT_URL = os.environ.get("KEY_VAULT_URL")
KEY_NAME = os.environ.get("KEY_NAME", "sepa-signing-key")

credential = ManagedIdentityCredential()


def get_crypto_client():
    """Return a Key Vault CryptographyClient using Managed Identity."""
    from azure.keyvault.keys import KeyClient
    key_client = KeyClient(vault_url=KEY_VAULT_URL, credential=credential)
    key = key_client.get_key(KEY_NAME)
    return CryptographyClient(key, credential=credential)


@app.route("/health", methods=["GET"])
def health():
    """Health check endpoint."""
    return jsonify({"status": "healthy", "timestamp": datetime.now(timezone.utc).isoformat()})


@app.route("/sign-transaction", methods=["POST"])
def sign_transaction():
    """
    Sign a SEPA payment transaction payload using Key Vault RSA key.
    The private key never leaves Key Vault — signing is performed within KV boundaries.
    """
    try:
        payload = request.get_json()
        if not payload:
            return jsonify({"error": "Request body required"}), 400

        required_fields = ["transaction_id", "amount", "creditor_iban", "debtor_iban"]
        missing = [f for f in required_fields if f not in payload]
        if missing:
            return jsonify({"error": f"Missing fields: {missing}"}), 400

        import hashlib, json
        transaction_str = json.dumps(payload, sort_keys=True)
        digest = hashlib.sha256(transaction_str.encode()).digest()

        crypto_client = get_crypto_client()
        sign_result = crypto_client.sign(SignatureAlgorithm.rs256, digest)

        logger.info(
            "Transaction signed | id=%s | amount=%s | timestamp=%s",
            payload["transaction_id"],
            payload["amount"],
            datetime.now(timezone.utc).isoformat()
        )

        return jsonify({
            "transaction_id": payload["transaction_id"],
            "signed": True,
            "signature": sign_result.signature.hex(),
            "key_id": sign_result.key_id,
            "timestamp": datetime.now(timezone.utc).isoformat()
        })

    except Exception as e:
        logger.error("Signing failed: %s", str(e))
        return jsonify({"error": "Signing operation failed"}), 500


if __name__ == "__main__":
    if not KEY_VAULT_URL:
        raise ValueError("KEY_VAULT_URL environment variable required")
    app.run(host="0.0.0.0", port=443, ssl_context="adhoc")
