# Final Form

![Jumpbox terminal example](images/bash-steup.png)

# Bash Configuration

These are the custom aliases, functions, and prompt settings I use on my Linux jumpbox to manage Kubernetes clusters and Terraform infrastructure.

## Terraform Alias

Run formatting, validation, and planning with a single command.

```bash
alias tf="terraform fmt && terraform validate && terraform plan"
```

## SSH Aliases

Quickly connect to Kubernetes nodes without typing out the full SSH command.

Replace the example IP addresses and usernames as needed.

```bash
alias cp1='ssh -i ~/.ssh/id_ed25519 rocky@CONTROL_PLANE_IP'
alias wk1='ssh -i ~/.ssh/id_ed25519 rocky@WORKER_1_IP'
alias wk2='ssh -i ~/.ssh/id_ed25519 rocky@WORKER_2_IP'
```

## Kubernetes Environment Switching

I use separate kubeconfig files and kubectl binaries to manage EKS and RKE2 from the same jumpbox.

```bash
use-rancher() {
    export KUBECONFIG="$HOME/.kube/rancher-lab.yaml"
    KUBE_PS1_BINARY=kubectl-rke2
}

use-eks() {
    export KUBECONFIG="$HOME/.kube/config"
    KUBE_PS1_BINARY=kubectl
}
```

## Kubernetes Prompt

Requires [kube-ps1](https://github.com/jonmosco/kube-ps1).

```bash
source ~/.kube-ps1/kube-ps1.sh

# Shorten long EKS context names
kube_cluster_short() {
    echo "${1##*/}"
}

KUBE_PS1_CLUSTER_FUNCTION=kube_cluster_short

# Prompt colors
KUBE_PS1_SYMBOL_COLOR=blue
KUBE_PS1_CTX_COLOR=green
KUBE_PS1_NS_COLOR=yellow
KUBE_PS1_SYMBOL_PADDING=true

PS1='JUMP \[\e[1;32m\]\h\[\e[0m\] | \[\e[1;34m\]\w\[\e[0m\] | $(kube_ps1) \[\e[1;33m\]\$ \[\e[0m\]'

# Default environment on login
use-rancher
```

## Kubernetes Aliases

Use the kubectl binary associated with the active environment.

```bash
alias k='"$KUBE_PS1_BINARY"'
```

Aliases that always target the RKE2 cluster:

```bash
alias kr='kubectl-rke2 --kubeconfig=$HOME/.kube/rancher-lab.yaml'
alias hr='helm --kubeconfig=$HOME/.kube/rancher-lab.yaml'
alias sr='stern --kubeconfig=$HOME/.kube/rancher-lab.yaml'
```

## Namespace Switching

Requires the Bash implementation of [kubens](https://github.com/ahmetb/kubectx).

```bash
alias kubens='KUBECTL="$KUBE_PS1_BINARY" /usr/local/bin/kubens'
alias kns='KUBECTL="$KUBE_PS1_BINARY" /usr/local/bin/kubens'
```

## Apply Changes

Add the desired configuration to ~/.bashrc and reload it.

```bash
source ~/.bashrc
```

## Usage Examples

```bash
use-rancher
kns cattle-system
k get pods
sr -n cattle-system .

kns kube-system
k get pods

use-eks
```

Make sure the kubeconfig paths and kubectl binaries match your environment before using the cluster switching functions.

