#!/bin/bash

# Inputs:
HOST_NAME=myhost
DOMAIN=example.com
FQDN=$HOST_NAME.$DOMAIN
ppa="ppa:landscape/self-hosted-26.04"


# script:
sudo apt update && sudo apt install -y software-properties-common
sudo hostnamectl set-hostname "$FQDN"
echo "127.0.1.1 $FQDN" | sudo tee -a /etc/hosts
sudo add-apt-repository -y $ppa
sudo apt-get update
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y landscape-server-quickstart

# Access via https://$FQDN
