import os
import urllib.request

OUTBOUND_WEBHOOK_URL = os.environ["OUTBOUND_WEBHOOK_URL"]


def lambda_handler(event, context):
    processed = 0

    for record in event.get("Records", []):
        payload = record["body"].encode("utf-8")
        req = urllib.request.Request(
            OUTBOUND_WEBHOOK_URL,
            data=payload,
            headers={"content-type": "application/json"},
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=15) as resp:
            resp.read()
        processed += 1

    return {"processed": processed}
