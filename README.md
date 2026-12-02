# docker-edb-db-server

## Setup

# Backups

Perform a backup using the following:

- `docker exec pg-db pg_dump -U edb --inserts edb > backup.sql`

# EC2 endpoint

Need to create EC2 Instance endpoint to get access to machines in private subnet

https://us-east-1.console.aws.amazon.com/vpcconsole/home?region=us-east-1#Endpoints:

## Mounting volume optionall add filesystem if it does not exist

1. lsblk
2. sudo mkfs.xfs /dev/nvme1n1
3. sudo mkdir -p /data
4. sudo mount -t xfs /dev/nvme1n1 /data

### Load in fstab

UUID=$(sudo blkid -s UUID -o value /dev/nvme1n1)
echo "UUID=$UUID /data xfs defaults,nofail 0 2" | sudo tee -a /etc/fstab

# Run to ensure image can write to external store:

sudo chown -R ec2-user:ec2-user /data
sudo chmod 755 /data

Symlink local folder to real data folder
ln -s /data ./data

mkdir -p ./data/postgres
mkdir -p ./data/pgadmin

# for docker

sudo chown 999:999 ./data/postgres
sudo chown -R 5050:5050 ./data/pgadmin

## Docker

### Ubuntu

# Install prerequisites and add Docker's official GPG key

sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:

sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# Install Docker Engine, CLI, Containerd, and Docker Compose

sudo apt-get update
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

sudo systemctl status docker
sudo systemctl start docker

sudo groupadd docker
sudo usermod -aG docker $USER
docker run hello-world

### Make key for github

ssh-keygen -t ed25519 -C "antony@antonyholmes.dev"
cat ~/.ssh/id_ed25519.pub

# fix ssh socket

eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519
ssh-add -l

## swap file for small machine

sudo fallocate -l 2G /swapfile
sudo chmod 600 /swapfile
sudo mkswap /swapfile
sudo swapon /swapfile

# Make it permanent across reboots

echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

## install repo

git clone git@github.com:antonybholmes/docker-edb-db-server.git

## guff for amazon linux which is unreliable

### Install

sudo dnf update -y

sudo dnf install docker -y

sudo systemctl enable docker
sudo systemctl start docker

### Run without sudo

sudo usermod -aG docker ec2-user

newgrp docker

docker ps

# Create Docker CLI plugins directory

sudo mkdir -p /usr/local/lib/docker/cli-plugins

# Download Docker Compose (automatically detects CPU architecture)

sudo curl -SL \
 "https://github.com/docker/compose/releases/latest/download/docker-compose-linux-$(uname -m)" \
 -o /usr/local/lib/docker/cli-plugins/docker-compose

# Make executable

sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Install postgres stuff

sudo dnf update -y && sudo dnf install git -y

ssh-keygen -t ed25519 -C "antony@antonyholmes.dev"
cat ~/.ssh/id_ed25519.pub
git clone git@github.com:antonybholmes/docker-edb-db-server.git

# connecting pgadmin

Look for docker ip address:
ip route | grep docker0 -> 172.17.0.1

### pgadmin connection to remote instance on dev system

If using Docker need to bind remote db host to the local
docker host which is 172.17.0.1 by default as Docker localhost
is not aware of the host system
Host 172.17.0.1
Port 5433
Maintenance database postgres
Username postgres
Password Your PostgreSQL password
