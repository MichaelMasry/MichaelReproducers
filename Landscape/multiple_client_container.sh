#!/bin/bash


# Create a tempelate
lxc launch ubuntu:24.04 v-template --vm
sleep 8
lxc file push /etc/ssl/certs/landscape_server_ca.crt v-template/etc/ssl/certs/landscape_server_ca.crt
lxc exec v-template -- bash -c 'echo "10.249.128.1 myhost.example.com" >> /etc/hosts'
lxc exec v-template -- bash -c 'DEBIAN_FRONTEND=noninteractive apt-get update && apt-get install -y landscape-client'
lxc stop v-template
sleep 15


# Loop clients

for i in $(seq -w 1 23); do
  NAME="client-$i"
  echo "=== Creating and registering $NAME ==="
  lxc copy v-template "$NAME"
  lxc start "$NAME"
  sleep 5
  lxc exec "$NAME" -- landscape-config \
    --computer-title "$NAME" \
    --account-name standalone \
    --url "https://myhost.example.com/message-system" \
    --ping-url "http://myhost.example.com/ping" \
    --ssl-public-key /etc/ssl/certs/landscape_server_ca.crt \
    --silent
done


# Cleanup:
lxc delete -f c-template
lxc delete -f $(for i in $(seq -w 1 23); do echo "client-$i"; done)
