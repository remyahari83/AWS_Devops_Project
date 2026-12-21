copy to /userdata/ as automation.sh
#!/bin/bash
set -euxo pipefail

# Log all installation output
exec > >(tee /var/log/automation-setup.log) 2>&1

export DEBIAN_FRONTEND=noninteractive

echo "Starting Automation EC2 setup"

# ------------------------------------------------
# 1. Update Ubuntu
# ------------------------------------------------

apt-get update -y
apt-get upgrade -y

apt-get install -y \
    ca-certificates \
    curl \
    wget \
    gnupg \
    unzip \
    git \
    jq \
    software-properties-common \
    python3 \
    python3-pip \
    python3-venv \
    openssh-client \
    fontconfig \
    openjdk-21-jre

# ------------------------------------------------
# 2. Install AWS CLI v2
# ------------------------------------------------

cd /tmp

curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
    -o "awscliv2.zip"

unzip -o awscliv2.zip
./aws/install

aws --version

# ------------------------------------------------
# 3. Install Docker
# ------------------------------------------------

install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
    -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

echo \
"deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
$(. /etc/os-release && echo "$${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" \
    > /etc/apt/sources.list.d/docker.list

apt-get update -y

apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

systemctl enable docker
systemctl start docker

# ------------------------------------------------
# 4. Install Ansible
# ------------------------------------------------

python3 -m venv /opt/ansible-venv

/opt/ansible-venv/bin/pip install --upgrade pip

/opt/ansible-venv/bin/pip install \
    ansible \
    boto3 \
    botocore

ln -sf /opt/ansible-venv/bin/ansible /usr/local/bin/ansible
ln -sf /opt/ansible-venv/bin/ansible-playbook /usr/local/bin/ansible-playbook

ansible --version

# ------------------------------------------------
# 5. Install Jenkins
# ------------------------------------------------

install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
    -o /etc/apt/keyrings/jenkins-keyring.asc

echo "deb [signed-by=/etc/apt/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" \
    > /etc/apt/sources.list.d/jenkins.list

apt-get update -y

apt-get install -y jenkins

systemctl enable jenkins
systemctl start jenkins

# ------------------------------------------------
# 6. Create automation workspace
# ------------------------------------------------

mkdir -p /opt/database-automation
mkdir -p /opt/database-automation/logs
mkdir -p /opt/database-automation/requests
mkdir -p /opt/database-automation/playbooks

# ------------------------------------------------
# 7. Jenkins Docker permissions
# ------------------------------------------------

usermod -aG docker jenkins

# ------------------------------------------------
# 8. Set directory ownership
# ------------------------------------------------

chown -R ubuntu:ubuntu /opt/database-automation

# ------------------------------------------------
# 9. Enable SSM Agent
# ------------------------------------------------

if systemctl list-unit-files | grep -q amazon-ssm-agent; then
    systemctl enable amazon-ssm-agent
    systemctl start amazon-ssm-agent
fi

echo "Automation EC2 setup completed"
