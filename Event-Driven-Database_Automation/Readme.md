## EVENT DRIVEN DATABASE AUTOMATION

This Project is to implement Eventdriven Database Automation in AWS cloud. Through bastion host the user uploads their requirement/specification to configure database/Take backups/perform migration/switchover/patching etc. 
The Event bridge detects the object and AWS lambda recieves and extracts the requirement which will be sent to Automation runner host which will invoke the ansible playbooks and process the request. 

The second part of the project is to configure a CICD pipeline to update the automation scripts suppose modifiction is required to them. 

Event-driven Oracle Database Automation architecture:

![Archive Backup in S3](Screenshot/Architecture.png)

1. Request submission

User uploads from Bastion host a JSON request to the S3 Request Bucket.

2. Event detection

Amazon EventBridge detects the S3 Object Created event.

3. Event processing

AWS Lambda receives the event and extracts the S3 bucket and object key.

4. Remote execution

AWS Systems Manager (SSM) sends a command to the Automation EC2 instance.

5. Python controller

Retrieves the JSON request from S3, validates it and selects the appropriate Ansible playbook.

6. Ansible automation

Executes the required database operation on the private Oracle DB EC2 instance.

7. Oracle RMAN

Performs the requested backup operation and creates backup files.

8. Backup storage

Backup files are transferred to the Automation EC2 instance and uploaded to the S3 Backup Bucket.


## CI/CD workflow

1. GitHub repository
   
   Oracle-Database-Automation source code, Python controller and Ansible playbooks.
2. Jenkins – Automation EC2
   
   Checkout → Gitleaks → Ansible Syntax Check → Ansible Lint → Deployment.
3. Deployment – Automation EC2
   
   Ansible deployment playbook backs up previous versions and deploys approved controller and RMAN playbook changes.

   ## Jenkins CI/CD Pipeline

![Jenkins Pipeline](Screenshot/Build_Jenkins.png)

## Full Rman Backup in S3

![Full Backup in S3](Screenshot/Full_Rman_backup.png)

## SSM Success for Archive backup

![SSM Success Status](Screenshot/SSM_Success_Arch.png)

## Archive Backup Status in rman

![Rman Archive Backup](Screenshot/Archive_backup.png)

## Archive backup in S3

![Archive Backup in S3](Screenshot/S3_archive_bkp.png)


## Technology stack:

AWS Event bdridge

AWS Lambda

AWS Systems Manager

AWS infrastructure - Vpc, subnets, nat gateway, igw

Ansible

Jenkins

Git leaks

Ansible lint

Docker

Rman

Oracle Database Free 26Ai 

## Instructions

Rman backup:
Uplpoad this json file to db-automation-requests-random_id/requests bucket location.

{
  "operation": "rman_backup",
  "database": "oracle_free",
  "backup_type": "archive_only",
  "destination": "s3"
}

Check if status is success in SSM. 

Check the backup in  db-automation-backup-random_id/backups.

## Limitations and future enhancements:

This is not a production grade project scaled and optimized to process thousands of requests per day. Nor it has the code in the repository to perform all Database automation features like migration , High availability failovers, Replications.

## Future Enhancements.
- Implement automated RMAN restore and point-in-time recovery.
- Integrate AWS CloudWatch dashboards and SNS notifications.
- Implement S3 lifecycle policies for backup retention and archival.
- Integrate AWS Secrets Manager for credential management.
- Implement SAST, DAST and software composition analysis (SCA) in Jenkins.
- Introduce multi-database orchestration.
- Implement automated backup validation and recovery testing.
- Explore Terraform-based blue-green infrastructure deployment.