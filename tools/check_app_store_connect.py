"""Checks that the Apple key works and that the staging app exists.

Usage: check_app_store_connect.py KEY_FILE BUNDLE_ID

Reads ASC_KEY_ID and ASC_ISSUER_ID from the environment. It only asks App Store
Connect questions and changes nothing. The logs of this public repository can be
read by anyone, so it prints no account details.
"""

import base64
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = os.environ.get("ASC_API", "https://api.appstoreconnect.apple.com")


def b64(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=")


def raw_signature(der):
    """Turns OpenSSL's DER signature into the 64 bytes that a token needs."""
    numbers = []
    position = 2
    for _ in range(2):
        length = der[position + 1]
        value = der[position + 2 : position + 2 + length]
        numbers.append(value.lstrip(b"\0").rjust(32, b"\0"))
        position += 2 + length
    return b"".join(numbers)


def make_token(key_file):
    now = int(time.time())
    header = {"alg": "ES256", "kid": os.environ["ASC_KEY_ID"].strip(), "typ": "JWT"}
    claims = {
        "iss": os.environ["ASC_ISSUER_ID"].strip(),
        "iat": now,
        "exp": now + 300,
        "aud": "appstoreconnect-v1",
    }
    message = b64(json.dumps(header).encode()) + b"." + b64(json.dumps(claims).encode())
    der = subprocess.run(
        ["openssl", "dgst", "-sha256", "-sign", key_file],
        input=message,
        capture_output=True,
        check=True,
    ).stdout
    return (message + b"." + b64(raw_signature(der))).decode()


def find(token, kind, field, bundle_id):
    query = urllib.parse.urlencode({f"filter[{field}]": bundle_id, "limit": 200})
    request = urllib.request.Request(
        f"{API}/v1/{kind}?{query}", headers={"Authorization": f"Bearer {token}"}
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        found = json.load(response)["data"]
    # Apple also returns IDs that only start with the one asked for.
    return any(item["attributes"].get(field) == bundle_id for item in found)


def main(key_file, bundle_id):
    token = make_token(key_file)
    try:
        if find(token, "apps", "bundleId", bundle_id):
            print("The key works and the app exists in App Store Connect.")
            return
        registered = find(token, "bundleIds", "identifier", bundle_id)
    except urllib.error.HTTPError as error:
        if error.code == 401:
            sys.exit(
                "::error::Apple rejected the key. ASC_KEY_ID and ASC_ISSUER_ID must "
                "belong to the same key as ASC_KEY_P8, and it must not be revoked."
            )
        if error.code == 403:
            sys.exit(
                "::error::Apple refused access. The key needs Admin access, and the "
                "Account Holder may have to accept a new agreement."
            )
        sys.exit(f"::error::App Store Connect answered with error {error.code}.")
    if registered:
        sys.exit(
            f"::error::The ID {bundle_id} is registered, but no app in App Store "
            "Connect uses it yet. Add the app there under Apps."
        )
    sys.exit(
        f"::error::The ID {bundle_id} is not registered with this Apple team. Add it "
        "under Identifiers, then add the app in App Store Connect."
    )


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
