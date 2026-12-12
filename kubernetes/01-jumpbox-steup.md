# 01 - Jumpbox Setup

## Overview

This guide establishes a baseline Linux administration host for managing Kubernetes clusters and cloud infrastructure.

The jumpbox provides a centralized environment for cluster administration, troubleshooting, automation, and deployment operations.

## 1. Prerequisites

- Newly provisioned Linux instance
- SSH or equivalent remote access
- Non-root user with sudo privileges
- Access to package repositories and required download sources
- Network connectivity to the Kubernetes API, once deployed

## 2. Identify the Operating System

Verify the operating system, kernel, and CPU architecture.

```bash
cat /etc/os-release
uname -r
uname -m
```

Check available system resources.

```bash
nproc
free -h
df -h
```

Architecture is particularly important when downloading
standalone binaries.

| System Architecture | Common Binary Identifier |
|---|---|
| x86_64 | amd64 |
| aarch64 | arm64 |

## 3. Update System Packages

### Amazon Linux 2023

```bash
sudo dnf check-release-update
sudo dnf upgrade --releasever=latest -y
```

For controlled environments, specify an approved release
version instead of latest.

### Rocky Linux / RHEL

```bash
sudo dnf upgrade -y
```

### Ubuntu / Debian

```bash
sudo apt update
sudo apt upgrade -y
```

Reboot if required after applying system updates.

```bash
sudo reboot
```

Reconnect to the jumpbox before continuing.

## 4. Install Essential Packages

### Amazon Linux 2023

```bash
sudo dnf install -y \
    git \
    wget \
    jq \
    unzip \
    tar \
    gzip \
    vim \
    bash-completion \
    bind-utils \
    iproute \
    openssl \
    ca-certificates \
    tmux
```

Amazon Linux 2023 normally includes curl-minimal.
If curl is not installed:

```bash
command -v curl || sudo dnf install -y curl-minimal
```

### Rocky Linux / RHEL

```bash
sudo dnf install -y \
    git \
    curl \
    wget \
    jq \
    unzip \
    tar \
    gzip \
    vim \
    bash-completion \
    bind-utils \
    iproute \
    openssl \
    ca-certificates \
    tmux
```

### Ubuntu / Debian

```bash
sudo apt install -y \
    git \
    curl \
    wget \
    jq \
    unzip \
    tar \
    gzip \
    vim \
    bash-completion \
    dnsutils \
    iproute2 \
    openssl \
    ca-certificates \
    tmux
```

### Package Reference

| Package | Purpose |
|---|---|
| git | Source control and repository management |
| curl | HTTP requests and API troubleshooting |
| wget | Download files and binaries |
| jq | Parse and manipulate JSON |
| unzip | Extract ZIP archives |
| tar / gzip | Manage compressed archives |
| vim | Terminal-based text editing |
| bash-completion | Command-line autocompletion |
| bind-utils / dnsutils | DNS troubleshooting |
| iproute / iproute2 | Network diagnostics |
| openssl | TLS and certificate troubleshooting |
| ca-certificates | Trusted certificate authorities |
| tmux | Persistent terminal sessions |

## 5. Configure Directory Structure

Create directories for Kubernetes configurations, scripts,
repositories, and locally installed binaries.

```bash
mkdir -p ~/.kube
mkdir -p ~/bin
mkdir -p ~/scripts
mkdir -p ~/repos

chmod 700 ~/.kube
```

Recommended directory layout:

```text
$HOME/
├── .kube/
│   └── config
├── bin/
├── scripts/
├── repos/
└── .bashrc
```

The kubeconfig file will be created or securely transferred
when configuring Kubernetes access.

### Directory Reference

| Directory | Purpose |
|---|---|
| ~/.kube | Kubernetes client configurations |
| ~/bin | User-specific executable binaries |
| ~/scripts | Local administration scripts |
| ~/repos | Git repositories |
| /usr/local/bin | System-wide executable binaries |
| /opt | Third-party software installations |

## 6. Configure the Shell Environment

Back up the existing Bash configuration.

```bash
cp ~/.bashrc ~/.bashrc.$(date +%Y%m%d-%H%M%S).bak
```

Edit the configuration.

```bash
vi ~/.bashrc
```

Add the following:

```bash
# User-specific executables
case ":$PATH:" in
    *":$HOME/bin:"*) ;;
    *) export PATH="$HOME/bin:$PATH" ;;
esac

# Bash command completion
if [[ -f /usr/share/bash-completion/bash_completion ]]; then
    source /usr/share/bash-completion/bash_completion
fi

# Jumpbox prompt
PS1='JUMP \[\e[1;32m\]\h\[\e[0m\] | \[\e[1;34m\]\w\[\e[0m\] | \[\e[1;33m\]\$ \[\e[0m\]'
```

Reload the shell configuration.

```bash
source ~/.bashrc
```

Example prompt:

```text
JUMP jumpbox | ~ | $
```

Kubernetes context and namespace information will be added
later using kube-ps1.

## 7. Configure Network Access

The jumpbox must be able to communicate with the Kubernetes API endpoint.

Common network requirements:

| Port | Protocol | Purpose |
|---|---|---|
| 22 | TCP | SSH access, if used |
| 443 | TCP | HTTPS, package downloads, managed Kubernetes APIs |
| 6443 | TCP | Standard Kubernetes API server |
| 53 | UDP/TCP | DNS resolution |

Actual requirements depend on the infrastructure and Kubernetes distribution.

For AWS environments:

- Prefer private network connectivity to Kubernetes nodes.
- Use Session Manager where practical.
- Restrict inbound SSH to trusted source addresses if needed.
- Restrict Kubernetes API access to authorized networks.
- Verify route tables, security groups, and VPC connectivity.
- Ensure outbound access to required package repositories.
- Prefer IAM roles over long-lived AWS access keys.

Do not expose SSH or Kubernetes API ports to the entire internet unnecessarily.

## 8. Validate Network Connectivity

### Display Network Interfaces

```bash
ip -br addr
```

### Display Routing Table

```bash
ip route
```

### Verify DNS Resolution

```bash
dig github.com
```

### Verify HTTPS Connectivity

```bash
curl -I --connect-timeout 5 https://github.com
```

### Verify Kubernetes API Connectivity

Once the cluster has been provisioned, replace the example hostname and port with the actual API endpoint.

```bash
API_HOST="api.example.com"
API_PORT="6443"
```

Verify DNS:

```bash
getent hosts "$API_HOST"
```

Verify TCP connectivity:

```bash
timeout 5 bash -c ">/dev/tcp/$API_HOST/$API_PORT"
```

Inspect the TLS connection:

```bash
timeout 10 openssl s_client \
    -connect "$API_HOST:$API_PORT" \
    -servername "$API_HOST" </dev/null
```

These tests verify network connectivity and provide TLS diagnostic information. Kubernetes authentication and authorization will be validated after configuring kubectl.

For Amazon EKS, the API endpoint normally uses port 443.

## 9. Configure Git (Optional)

Configure your Git identity if contributing to repositories from the jumpbox.

```bash
git config --global user.name "YOUR NAME"
git config --global user.email "YOUR EMAIL"
git config --global init.defaultBranch main
```

Verify the configuration.

```bash
git config --global --list
```

Use a GitHub-provided noreply email address if you do not want to expose your personal email in public commits.

Clone the DevOps Toolkit repository if desired.

```bash
cd ~/repos
git clone https://github.com/t-watts/devops-toolkit.git
```

Use SSH authentication or an approved credential manager when pushing changes to authenticated repositories.

Never embed access tokens directly in repository URLs.

## 10. Final Validation

Verify essential tools are installed.

```bash
git --version
curl --version
jq --version
openssl version
tmux -V
```

Verify directory permissions.

```bash
ls -ld ~/.kube ~/bin ~/scripts ~/repos
```

Verify time synchronization.

```bash
timedatectl status
```
