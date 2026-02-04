#!/bin/bash
set -e

# Log everything
exec > >(tee /var/log/user-data.log | logger -t user-data) 2>&1

export DEBIAN_FRONTEND=noninteractive

# Update system
apt-get update -y
apt-get upgrade -y

# Install core dependencies
apt-get install -y \
  curl \
  git \
  build-essential \
  python3 \
  python-is-python3 \
  make \
  gcc \
  g++ \
  libvips-dev

# Install Node.js 18 (stable + Strapi compatible)
curl -fsSL https://deb.nodesource.com/setup_18.x | bash -
apt-get install -y nodejs


# Create working directory
mkdir -p /home/ubuntu/workspace
chown -R ubuntu:ubuntu /home/ubuntu/workspace

echo "Base EC2 setup complete. Ready for manual Strapi installation."
