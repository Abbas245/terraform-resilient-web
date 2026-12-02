#!/bin/bash
set -e
dnf install -y httpd
echo "<h1>Welcome from $(hostname)</h1>" > /var/www/html/index.html
systemctl enable --now httpd
