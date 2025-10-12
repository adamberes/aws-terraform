#!/bin/bash

# set debuh mode
set -x
adduser  beres
echo "beres:beres" | chpasswd
mkdir /home/beres/.ssh
echo "-----BEGIN OPENSSH PRIVATE KEY-----
b3BlbnNzaC1rZXktdjEAAAAABG5vbmUAAAAEbm9uZQAAAAAAAAABAAAAMwAAAAtzc2gtZW
QyNTUxOQAAACBRhXkkuuPyHme2ncd3wBEb8zJXc8mmHJloq6k9f4uOWgAAAJj1H+529R/u
dgAAAAtzc2gtZWQyNTUxOQAAACBRhXkkuuPyHme2ncd3wBEb8zJXc8mmHJloq6k9f4uOWg
AAAEAoWkBvGvuAiAu3YT5I/Tx8JWcMRhC55isjEptpQ0KQplGFeSS64/IeZ7adx3fAERvz
MldzyaYcmWirqT1/i45aAAAAEWluZm9AYWRhbWJlcmVzLmRlAQIDBA==
-----END OPENSSH PRIVATE KEY-----
" >  /home/beres/.ssh/id_ed25519
chmod 700 /home/beres/.ssh
chmod 600 /home/beres/.ssh/id_ed25519
chown beres:beres /home/beres/.ssh
chown beres:beres /home/beres/.ssh/id_ed25519

echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFGFeSS64/IeZ7adx3fAERvzMldzyaYcmWirqT1/i45a info@adamberes.de" >  /home/beres/.ssh/authorized_keys
chmod 700 /home/beres/.ssh
chmod 600 /home/beres/.ssh/authorized_keys
chown beres:beres /home/beres/.ssh
chown beres:beres /home/beres/.ssh/authorized_keys

# Configure passwordless sudo
echo "beres ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/beres

# Set proper permissions for sudoers file
chmod 0440 /etc/sudoers.d/beres

# Configure passwordless sudo
echo "beres ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers.d/beres

# Set proper permissions for sudoers file
chmod 0440 /etc/sudoers.d/beres