# Kubernetes Tools

A few useful tools I've installed on my jumpbox to make working with Kubernetes a little easier.

## Stern

Stern allows you to tail logs from multiple pods and containers at the same time instead of running kubectl logs individually.

GitHub: https://github.com/stern/stern

### Installation

Linux (amd64):

```bash
VERSION=1.35.0

curl -LO https://github.com/stern/stern/releases/download/v${VERSION}/stern_${VERSION}_linux_amd64.tar.gz

curl -LO https://github.com/stern/stern/releases/download/v${VERSION}/checksums.txt

grep "stern_${VERSION}_linux_amd64.tar.gz$" checksums.txt | sha256sum -c -
```

If the checksum passes, extract and install:

```bash
tar -xzf stern_${VERSION}_linux_amd64.tar.gz
sudo install -m 0755 stern /usr/local/bin/stern

stern --version
```
I also use a Bash alias (sr) to explicitly target my RKE2 cluster.  See my [Bash configuration](../bash/01-bashrc.md).

---

## kubens

kubens makes switching between Kubernetes namespaces much quicker than using kubectl config set-context.

GitHub: https://github.com/ahmetb/kubectx

### Installation

I use the Bash implementation because it allows me to specify which kubectl binary to use.

```bash
sudo git clone https://github.com/ahmetb/kubectx.git /opt/kubectx
sudo ln -s /opt/kubectx/kubens /usr/local/bin/kubens
```

### Useful Commands

```bash
# List namespaces
kubens

# Switch namespaces
kubens cattle-system
kubens kube-system
kubens default

# Show current namespace
kubens -c

# Switch back to previous namespace
kubens -
```

### Bash Integration

I use `kns` as a shortcut for `kubens` and configure it to use the appropriate kubectl binary for my active cluster.

See my [Bash configuration](../bash/01-bashrc.md) for details.


---

## kube-ps1

Displays the active Kubernetes context and namespace in the terminal prompt. Especially useful when working with multiple clusters.

GitHub: https://github.com/jonmosco/kube-ps1

### Installation

```bash
git clone https://github.com/jonmosco/kube-ps1.git ~/.kube-ps1
```

Add the following to ~/.bashrc:

```bash
source ~/.kube-ps1/kube-ps1.sh
PS1='$(kube_ps1) '"$PS1"
```

Reload:

```bash
source ~/.bashrc
```

