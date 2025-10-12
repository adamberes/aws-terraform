#!/bin/bash

# Set logging
set -x
output log of userdata to /var/log/user-data.log
exec > >(tee /var/log/user-data.log|logger -t user-data -s 2>/dev/console) 2>&1
# Update 
dnf update -y

# Setup Time syncronisation
dnf install chrony
echo "server 169.254.169.123 iburst" >> /etc/chrony.conf
systemctl restart chronyd
systemctl enable chronyd  # Enable on boot
chronyc sources -v  # List sources and status
chronyc tracking    # Show time offset and stratum

# Install Nginx
dnf install -y nginx

# Start Nginx first to generate default files
systemctl start nginx
systemctl enable nginx

rm -f /usr/share/nginx/html/index.html

# Create new index.html with proper permissions
echo "<h1>Hello World from $(hostname -f)</h1>" > /usr/share/nginx/html/index.html

# Set correct ownership (nginx user on Amazon Linux)
chown -R nginx:nginx /usr/share/nginx/html
chmod -R 755 /usr/share/nginx/html

# Restart Nginx to apply changes
systemctl restart nginx
