
import os
import json
import shlex
import logging
import boto3
from urllib.parse import unquote_plus

logger = logging.getLogger()
logger.setLevel(logging.INFO)

# AWS clients
ssm = boto3.client("ssm")

# Environment variables configured by Terraform
AUTOMATION_INSTANCE_ID = os.environ["AUTOMATION_INSTANCE_ID"]
REQUEST_BUCKET = os.environ["REQUEST_BUCKET"]

CONTROLLER_PATH = "/opt/database-automation/controller.py"


def lambda_handler(event, context):

    logger.info("Received S3 event: %s", json.dumps(event))

    try:
        # Extract S3 event details
        detail = event["detail"]

        bucket = detail["bucket"]["name"]
        key = unquote_plus(detail["object"]["key"])

        logger.info("Bucket: %s", bucket)
        logger.info("Object key: %s", key)

        # Validate incoming request
        if bucket != REQUEST_BUCKET:
            raise ValueError("Unexpected S3 bucket")

        if not key.startswith("requests/"):
            raise ValueError("Invalid request prefix")

        if not key.lower().endswith(".json"):
            raise ValueError("Only JSON requests are accepted")

        # Construct safe shell command
        command = (
            "sudo -u ubuntu /usr/bin/python3 "
            + shlex.quote(CONTROLLER_PATH)
            + " --bucket "
            + shlex.quote(bucket)
            + " --key "
            + shlex.quote(key)
        )

        # Invoke Automation EC2 using SSM
        response = ssm.send_command(
            InstanceIds=[AUTOMATION_INSTANCE_ID],
            DocumentName="AWS-RunShellScript",
            Parameters={
                "commands": [
                    command
                ]
            },
            Comment="Process database automation request"
        )

        command_id = response["Command"]["CommandId"]

        logger.info("SSM command submitted: %s", command_id)

        return {
            "statusCode": 200,
            "body": json.dumps({
                "message": "Automation command submitted",
                "command_id": command_id,
                "bucket": bucket,
                "key": key
            })
        }

    except Exception:
        logger.exception("Failed to trigger database automation")
        raise