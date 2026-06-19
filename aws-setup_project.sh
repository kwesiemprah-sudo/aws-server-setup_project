cat > aws-setup.sh << 'EOF'
#!/usr/bin/env bash

# Project: Provision and Harden a Linux Server on AWS EC2
# Author:  Kwesi Emprah
# Date:    June 2026
# Purpose: This script documents the full process of provisioning,
#          securing, and accessing a Linux server using SSH best practices.

echo "AWS EC2 Linux Server Setup Documentation"
echo "Run time: $(date)"
echo ""

# ---------------------------------------------------------------
# STEP 1 - PROVISION THE SERVER
# A t3.micro EC2 instance was created on AWS running Amazon Linux 2023
# Instance ID: i-01f7f84e7e2bd5dfc
# Region: us-east-1 (N. Virginia)
# ---------------------------------------------------------------
echo "STEP 1 - SERVER DETAILS"
echo "-----------------------"
echo "Provider:      AWS EC2"
echo "Instance type: t3.micro"
echo "OS:            Amazon Linux 2023"
echo "Public IP:     54.172.32.188"
echo ""

# ---------------------------------------------------------------
# STEP 2 - FIREWALL CONFIGURATION
# A Security Group was configured to allow only SSH traffic on port 22
# All other inbound traffic is denied by default
# Source was restricted to my IP address only
# ---------------------------------------------------------------
echo "STEP 2 - FIREWALL RULES"
echo "-----------------------"
echo "Allowed inbound ports:"
echo "Port 22 (SSH) - My IP only"
echo "All other ports - DENIED"
echo ""

# ---------------------------------------------------------------
# STEP 3 - SSH INTO THE SERVER
# Connected using the PEM key downloaded during instance creation
# The -i flag specifies the private key to use for authentication
# ---------------------------------------------------------------
echo "STEP 3 - SSH CONNECTION"
echo "-----------------------"
echo "Command used to connect:"
echo "ssh -i ~/.ssh/linux-server-key.pem ec2-user@54.172.32.188"
echo ""

# ---------------------------------------------------------------
# STEP 4 - SECURE AUTHENTICATION
# A new user called kwesi was created and added to the wheel group
# The wheel group grants sudo privileges on Amazon Linux
# SSH key authentication was configured for kwesi
# The public key was added to /home/kwesi/.ssh/authorized_keys
# ---------------------------------------------------------------
echo "STEP 4 - SECURE AUTHENTICATION"
echo "-------------------------------"
echo "New user created:        kwesi"
echo "Sudo group:              wheel"
echo "Auth method:             SSH key only"
echo "Authorized keys file:    /home/kwesi/.ssh/authorized_keys"
echo "Key permissions:         600"
echo "SSH folder permissions:  700"
echo ""

# ---------------------------------------------------------------
# STEP 5 - SSH HARDENING
# The SSH configuration file was edited at /etc/ssh/sshd_config
# These changes lock down who can connect and how
# ---------------------------------------------------------------
echo "STEP 5 - SSH HARDENING"
echo "----------------------"
echo "PermitRootLogin no       - Root cannot log in via SSH"
echo "PasswordAuthentication no - Password login disabled, keys only"
echo "AllowUsers kwesi         - Only kwesi can SSH in"
echo "MaxAuthTries 3           - Lock out after 3 failed attempts"
echo "ClientAliveInterval 300  - Disconnect idle sessions after 5 minutes"
echo "PermitEmptyPasswords no  - Empty passwords are rejected"
echo "X11Forwarding no         - Graphical forwarding disabled"
echo ""

# ---------------------------------------------------------------
# STEP 6 - VERIFICATION TESTS
# Three tests were run to confirm the hardening worked correctly
# ---------------------------------------------------------------
echo "STEP 6 - VERIFICATION RESULTS"
echo "------------------------------"
echo "Test 1 - kwesi login:    PASSED - Successfully logged in with SSH key"
echo "Test 2 - root login:     PASSED - Permission denied as expected"
echo "Test 3 - ec2-user login: PASSED - Permission denied as expected"
echo ""

echo "Server setup and hardening complete."
echo "All SSH best practices have been applied and verified."
EOF