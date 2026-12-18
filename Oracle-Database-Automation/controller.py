import argparse
import json
import boto3
import sys
import subprocess
import shutil
from pathlib import Path
from datetime import datetime, timezone

parser = argparse.ArgumentParser()
parser.add_argument("--bucket", required=True)
parser.add_argument("--key", required=True)
args = parser.parse_args()

ANSIBLE_DIR = Path("/opt/database-automation/ansible")
PLAYBOOK = "rman_backup.yml"
INVENTORY = "inventory.ini"

print("===================================")
print("Database Automation Controller")
print("===================================")

print(f"Execution time: {datetime.now(timezone.utc).isoformat()}")
print(f"S3 bucket: {args.bucket}")
print(f"S3 object key: {args.key}")

try:
    s3 = boto3.client("s3")

    response = s3.get_object(
        Bucket=args.bucket,
        Key=args.key
    )

    request_data = json.loads(
        response["Body"].read().decode("utf-8")
    )

    print("\nReceived automation request:")
    print(json.dumps(request_data, indent=4))

    if not isinstance(request_data, dict):
        raise ValueError("Request must be a JSON object")

    operation = request_data.get("operation")
    database = request_data.get("database")

    if database != "oracle_free":
        raise ValueError("Unsupported database")

    # Test-only operation: no Ansible or database execution
    if operation == "validate_only":

        print("\nRequest validation: SUCCESS")
        print("Operation: validate_only")
        print("Database: oracle_free")
        print("Controller test completed.")
        print("No Ansible or RMAN execution performed.")

    elif operation == "configure_database":

        backup = request_data.get("backup")

        if not isinstance(backup, bool):
            raise ValueError("backup must be true or false")

        print("\nRequest validation: SUCCESS")
        print("Operation: configure_database")
        print("Database: oracle_free")
        print(f"Backup enabled: {backup}")
        print("Configuration operation is validated.")

    elif operation == "rman_backup":

        backup_type = request_data.get("backup_type")
        destination = request_data.get("destination")

        if backup_type not in ("full", "archive_only"):
            raise ValueError(
                "Unsupported backup type. Use full or archive_only."
            )

        if destination != "s3":
            raise ValueError("Only S3 destination is supported")

        if not ANSIBLE_DIR.is_dir():
            raise FileNotFoundError(
                f"Ansible directory not found: {ANSIBLE_DIR}"
            )

        if not (ANSIBLE_DIR / PLAYBOOK).is_file():
            raise FileNotFoundError(
                f"Playbook not found: {ANSIBLE_DIR / PLAYBOOK}"
            )

        if not (ANSIBLE_DIR / INVENTORY).is_file():
            raise FileNotFoundError(
                f"Inventory not found: {ANSIBLE_DIR / INVENTORY}"
            )

        ansible = shutil.which("ansible-playbook")

        if not ansible:
            raise FileNotFoundError(
                "ansible-playbook command not found in PATH"
            )

        print("\nRequest validation: SUCCESS")
        print("Operation: rman_backup")
        print("Database: oracle_free")
        print(f"Backup type: {backup_type}")
        print(f"Destination: {destination}")

        print("\nStarting Ansible RMAN backup playbook...")

        result = subprocess.run(
            [
                ansible,
                "-i", INVENTORY,
                PLAYBOOK,
                "--extra-vars",
                f"requested_backup_type={backup_type}"
            ],
            cwd=str(ANSIBLE_DIR),
            check=False
        )

        if result.returncode != 0:
            raise RuntimeError(
                f"Ansible playbook failed with exit code "
                f"{result.returncode}"
            )

        print("\nRMAN backup automation: SUCCESS")
        print(f"Backup type: {backup_type}")
        print("Backup playbook completed successfully.")

    else:
        raise ValueError(f"Unsupported operation: {operation}")

except Exception as error:
    print("\nAutomation execution: FAILED")
    print(f"Error: {error}")
    sys.exit(1)
