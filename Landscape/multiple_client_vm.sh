#!/bin/bash


for i in $(seq -w 1 23); 
do NAME="c-$i" ; lxc launch ubuntu:24.04 $NAME --vm; sleep 30;  
lxc file push /etc/ssl/certs/landscape_server_ca.crt $NAME/etc/ssl/certs/landscape_server_ca.crt; 
lxc exec $NAME -- bash -c 'echo "10.249.128.1 myhost.example.com" >> /etc/hosts'; 
lxc exec $NAME -- bash -c 'DEBIAN_FRONTEND=noninteractive apt-get update && apt-get install -y landscape-client'; 
echo "=== Creating and registering $NAME ===" sleep 10;
lxc exec "$NAME" -- landscape-config --computer-title "$NAME" --account-name standalone --url "https://myhost.example.com/message-system" \
--ping-url "http://myhost.example.com/ping" --ssl-public-key /etc/ssl/certs/landscape_server_ca.crt --silent; done
