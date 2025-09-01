#!/bin/bash

# Exit on error
set -e

echo "👉 Updating and upgrading system packages..."
sudo apt update && sudo apt upgrade -y
echo "✅ System updated."

# Install Apache2
echo "👉 Installing Apache2..."
sudo apt install apache2 -y
echo "👉 Starting and enabling Apache2 service..."
sudo systemctl start apache2
sudo systemctl enable apache2
echo "✅ Apache2 installed and running."

# Install AWS CLI v2
echo "👉 Installing AWS CLI v2..."
sudo apt install unzip curl -y
cd /tmp
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip"
unzip -o awscliv2.zip
sudo ./aws/install

# Verify AWS CLI
if command -v aws >/dev/null 2>&1; then
    echo "✅ AWS CLI installed. Version: $(aws --version)"
else
    echo "❌ AWS CLI installation failed."
    exit 1
fi

# Set variables
DEST_DIR="/var/www/html"
S3_BUCKET="lab03-tejas"

echo "👉 Preparing $DEST_DIR directory..."
sudo rm -rf ${DEST_DIR:?}/*  # Delete all files (safely)
sudo mkdir -p "$DEST_DIR"
sudo chown -R $USER:$USER "$DEST_DIR"

echo "👉 Copying files from S3 bucket: s3://$S3_BUCKET"
aws s3 cp s3://$S3_BUCKET/index.html "$DEST_DIR/"
aws s3 cp s3://$S3_BUCKET/logo.png "$DEST_DIR/"
aws s3 cp s3://$S3_BUCKET/style.css "$DEST_DIR/"

echo "✅ Files copied to $DEST_DIR"
