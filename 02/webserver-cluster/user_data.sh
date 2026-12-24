#!/bin/bash
dnf install -y httpd
ehco "My ASG + LB" > /var/www/html/index.html
systemctl start httpd