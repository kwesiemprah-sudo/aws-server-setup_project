# SSH Practical Assignment
**Author:** Kwesi Emprah  
**Date:** July 2026  
**Server:** AWS EC2 — Amazon Linux 2023  
**Public IP:** 54.172.32.188  
**GitHub:** github.com/kwesiemprah-sudo/aws-server-setup_project  

---

## Part 1 — SSH Fundamentals

### Task 1 — Connect to EC2 Instance
Connected to the EC2 instance using the following command:

```bash
ssh -i ~/.ssh/id_ed25519 kwesi@54.172.32.188
```

The -i flag specifies the private key file to use for authentication.
The connection was successful and the Amazon Linux 2023 banner appeared.

### Task 2 — Verify the Host Fingerprint
Verified the server fingerprint using:

```bash
ssh-keygen -l -f ~/.ssh/known_hosts
```

The fingerprint for 54.172.32.188 is:
SHA256:hfKzvcLJXLLfRNOFAZOXTKp7LF6CzhFoPMaz+jBrTX0 (ED25519)

This matched the fingerprint shown on first connection confirming
the server is legitimate and has not been tampered with.

### Task 3 — SSH Authentication Process
SSH authentication happens in two stages:

Stage 1 — Server verification:
When connecting, the server sends its public key fingerprint.
The local machine checks this against the known_hosts file.
If it matches, the server is trusted. If not, SSH warns of a
potential security threat.

Stage 2 — Client authentication:
The server challenges the client to prove its identity. The client
uses its private key to sign a mathematical response. The server
verifies that signature using the public key stored in
authorized_keys. If it matches, access is granted. The private
key never leaves the local machine — only the signed proof
travels over the network.

This is why SSH key authentication is far stronger than passwords.
An attacker would need the actual private key file — stealing a
password alone does nothing.

### Task 4 — Generate a New Ed25519 Key Pair with a Passphrase
Generated a new key pair using:

```bash
ssh-keygen -t ed25519 -C "kwesi-assignment-key" -f ~/.ssh/id_ed25519_assignment
```

A passphrase was set to protect the private key. This adds a
second layer of security — even if someone steals the key file
they cannot use it without the passphrase.

Key fingerprint:
SHA256:QlLZ3YWNGOYaAcdCIi42hJjdE0C8UxStZBVnvW2qdHA (ED25519)

---

## Part 2 — Key Management

### Task 1 — Configure Key-Based Authentication
Added the new public key to the server:

```bash
echo "ssh-ed25519 AAAAC3...kwesi-assignment-key" >> ~/.ssh/authorized_keys
```

The >> operator appends the key without overwriting the existing
one. Using > would delete all existing keys and lock out access.

### Task 2 — Configure ~/.ssh/config with a Host Alias
Added the following block to ~/.ssh/config:
Host aws-server
HostName 54.172.32.188
User kwesi
IdentityFile ~/.ssh/id_ed25519_assignment
Port 22

This stores the connection details under the alias aws-server
so the full connection details do not need to be typed every time.

### Task 3 — Connect Using the Alias
Connected using just the alias:

```bash
ssh aws-server
```

This is equivalent to typing the full ssh -i command but much
faster and less error prone.

### Task 4 — Configure and Use ssh-agent
Started the agent and added the key:

```bash
eval "$(ssh-agent -s)"
ssh-add ~/.ssh/id_ed25519_assignment
```

After adding the key to the agent, subsequent connections using
ssh aws-server required no passphrase prompt. The agent held
the decrypted key in memory for the duration of the session.

This is useful in production where you may connect to a server
many times in one session without wanting to type the passphrase
every time.

---

## Part 3 — Server Hardening

### Task 1 — Create a Non-Root Sudo User
Created the user kwesi during the original server setup:

```bash
sudo adduser kwesi
sudo usermod -aG wheel kwesi
```

Verified with:
```bash
id kwesi
# uid=1001(kwesi) gid=1001(kwesi) groups=1001(kwesi),10(wheel)
```

### Task 2 — Configure SSH Access for the New User
Added the public key to /home/kwesi/.ssh/authorized_keys and
set correct permissions:

```bash
sudo mkdir -p /home/kwesi/.ssh
sudo chmod 700 /home/kwesi/.ssh
sudo chmod 600 /home/kwesi/.ssh/authorized_keys
sudo chown -R kwesi:kwesi /home/kwesi/.ssh
```

### Task 3 — Disable Root Login
Set in /etc/ssh/sshd_config:
PermitRootLogin no

Verified by attempting root login — Permission denied as expected.

### Task 4 — Disable Password Authentication
Set in /etc/ssh/sshd_config:
PasswordAuthentication no

Verified by attempting password login — Permission denied as expected.

### Why These Changes Improve Security
PermitRootLogin no — Root has unlimited power on a Linux system.
Blocking root SSH access means an attacker cannot directly target
the most powerful account. All admin work must go through named
accounts using sudo creating an audit trail.

PasswordAuthentication no — Passwords can be guessed through
brute force, stolen through phishing, or leaked in data breaches.
SSH keys are mathematically complex. A 256-bit ED25519 key would
take longer than the age of the universe to brute force.

AllowUsers kwesi — Whitelisting specific users means even if
another account exists on the server it cannot be used to SSH in.

MaxAuthTries 3 — Automated brute force tools try thousands of
passwords per second. Limiting attempts to 3 per connection makes
this attack practically useless.

---

## Part 4 — Working with SSH

### Task 1 — Transfer Files Using scp
Created a test file on the server then downloaded it:

```bash
# Download from server to local
scp -i ~/.ssh/id_ed25519 kwesi@54.172.32.188:~/testfile.txt ~/testfile.txt

# Upload from local to server
echo "This file was uploaded from my local Kali machine" > ~/uploadtest.txt
scp -i ~/.ssh/id_ed25519 ~/uploadtest.txt kwesi@54.172.32.188:~/uploadtest.txt
```

Verified the upload arrived:
```bash
ssh aws-server "cat ~/uploadtest.txt"
# This file was uploaded from my local Kali machine
```

### Task 2 — Use sftp to Upload and Download Files
Connected to sftp and performed transfers:

```bash
sftp -i ~/.ssh/id_ed25519_assignment kwesi@54.172.32.188
sftp> get testfile.txt sftp_download.txt
sftp> put uploadtest.txt sftp_upload.txt
sftp> exit
```

### Task 3 — Compare scp, sftp, and rsync

scp — Best for quick one-off file transfers. Single command,
copies and exits. Like cp but over SSH. Use when you know the
exact file you want and just need to move it fast.

sftp — Best for interactive file browsing and transfer. Opens
a session where you can ls, cd, get, and put files. Use when
you want to explore the server before transferring or need to
move multiple files interactively.

rsync — Best for large transfers, backups, and syncing folders.
Only transfers what changed — skips files that are already the
same. Much faster for repeated transfers. Use for backups or
keeping two directories in sync.

---

## Part 5 — SSH Tunneling

### Task 1 — Run a Web Server on EC2
Created a webpage and started a Python web server on port 8080:

```bash
echo "<h1>Hello from AWS EC2 via SSH Tunnel</h1>" > ~/index.html
python3 -m http.server 8080 --directory ~
```

### Task 2 — Create a Local Port Forward
In a second terminal on the local machine:

```bash
ssh -L 8080:localhost:8080 -i ~/.ssh/id_ed25519 kwesi@54.172.32.188 -N
```

Then opened http://localhost:8080 in the browser and saw the
webpage served from the EC2 instance.

### Task 3 — How SSH Tunneling Works
SSH tunneling creates an encrypted passage between two machines.
Traffic that enters one end of the tunnel comes out the other
end securely.

The command ssh -L 8080:localhost:8080 means:
- -L = create a local port forward
- First 8080 = listen on port 8080 on the local machine
- localhost:8080 = forward that traffic to port 8080 on the server
- -N = do not open a shell, just keep the tunnel open

Common business use cases:
- Accessing internal databases without opening extra firewall ports
- Browsing internal web applications remotely
- Encrypting traffic on insecure public networks
- Accessing services on servers with no direct internet exposure

---

## Part 6 — Troubleshooting

### Task 1 — Use ssh -v to Diagnose a Connection
Ran:

```bash
ssh -v -i ~/.ssh/id_ed25519 kwesi@54.172.32.188
```

Connection stages observed:

1. Config reading — SSH loaded settings from ~/.ssh/config
2. TCP connection — Connected to 54.172.32.188 on port 22
3. Version exchange — Both agreed on SSH protocol version 2
4. Key exchange — Negotiated curve25519-sha256 encryption
5. Host verification — Fingerprint matched known_hosts line 6
6. GSSAPI attempt — Tried Kerberos — no credentials, skipped
7. Public key auth — Offered id_ed25519 — server accepted
8. Session opened — Interactive shell started

### Task 2 — Break and Fix SSH Permissions

The break — set incorrect permissions on authorized_keys:

```bash
chmod 777 ~/.ssh/authorized_keys
```

What happened — SSH refused the connection:
Permission denied (publickey,gssapi-keyex,gssapi-with-mic)

The verbose output showed both keys being offered and rejected
because SSH detected the authorized_keys file was world-readable
and refused to trust it as a security measure.

The fix — restored correct permissions via AWS Session Manager:

```bash
chmod 600 /home/kwesi/.ssh/authorized_keys
```

Verified permissions:
-rw------- 1 kwesi kwesi authorized_keys

Connection was immediately restored after fixing the permissions.

Why this matters — SSH enforces strict permission requirements
on all key files and directories. If any file in the chain is
too open SSH refuses to use it. This prevents other users on
the same system from reading or modifying your keys.

---

## SSH Security Best Practices — Reflection

1. Always use key-based authentication — never passwords.
   Keys are mathematically stronger and cannot be phished.

2. Use a passphrase on private keys. If the key file is stolen
   the passphrase prevents it from being used immediately.

3. Use ssh-agent to avoid typing the passphrase repeatedly
   while still keeping the key protected at rest.

4. Disable root login. All admin work should go through named
   accounts with sudo to create an audit trail.

5. Restrict SSH to specific users with AllowUsers. Never leave
   default accounts accessible.

6. Set strict file permissions. The .ssh folder must be 700
   and authorized_keys must be 600. SSH enforces this.

7. Restrict firewall rules to known IPs. Port 22 should only
   be open to trusted addresses not the entire internet.

8. Use ssh -v when troubleshooting. Verbose output shows
   exactly which stage a connection fails at making diagnosis
   fast and precise.

9. Use ~/.ssh/config to manage multiple servers cleanly.
   Aliases reduce errors and speed up daily workflows.

10. Audit authorized_keys regularly. Remove any keys that
    are no longer needed or belong to people who no longer
    require access.