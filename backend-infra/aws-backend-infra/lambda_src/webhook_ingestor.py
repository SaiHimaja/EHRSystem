import base64
import json
import os

import boto3

sqs = boto3.client("sqs")
QUEUE_URL = os.environ["QUEUE_URL"]


def lambda_handler(event, context):
    body = event.get("body") or ""
    if event.get("isBase64Encoded"):
        body = base64.b64decode(body).decode("utf-8")

    message = {
        "path": event.get("rawPath"),
        "method": event.get("requestContext", {}).get("http", {}).get("method"),
        "headers": event.get("headers", {}),
        "body": body,
    }

    sqs.send_message(QueueUrl=QUEUE_URL, MessageBody=json.dumps(message))

    return {
        "statusCode": 202,
        "headers": {"content-type": "application/json"},
        "body": json.dumps({"status": "queued"}),
    }
