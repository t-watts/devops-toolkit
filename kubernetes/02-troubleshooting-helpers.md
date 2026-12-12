# Kubernetes Troubleshooting Helpers

A collection of Bash functions I've added to my jumpbox to simplify everyday Kubernetes administration and troubleshooting.

These functions use the kubectl binary and kubeconfig associated with my active cluster. See my [Bash configuration](../bash/01-bashrc.md) for details on my multi-cluster setup.

## kimages - Running Container Images

Lists running container images and their counts, sorted by the most frequently used images.

```bash
kimages
kimages -A
kimages -n cattle-system
kimages -A | head -10
```
![Running container images](images/kimages.png)

## kresources - Resource Inventory

Lists namespaced resources, including resources that aren't returned by kubectl get all.

```bash
kresources
kresources -A
kresources -n cattle-system
kresources -o name
kresources -l app=rancher
```

## kevents / kwarnings - Cluster Events

Quickly review Kubernetes events and warnings.

```bash
kevents -A
kevents -n cattle-system
kevents -A | tail -20
kwarnings -A
```

Events are sorted by lastTimestamp where populated.

![K8s Events](images/kevents.png)

## kpn - Pods on a Node

Lists all pods assigned to a specific node across all namespaces.

```bash
kpn rke2-wk-01
kpn rke2-wk-01 -w
kpn rke2-wk-01 --no-headers | wc -l
```

Useful when troubleshooting node issues or checking workloads before draining a node.

![Pods running on a node](images/kpn.png)

## kx - Pod Shell

Opens an interactive shell inside a container. Tries Bash first and falls back to sh.

```bash
kx my-pod
kx my-pod -n cattle-system
kx my-pod -c my-container
```

![Kubectl exec into pod](images/kx.png)

## kgrep - Resource Search

Searches Kubernetes resource YAML for a specific string. The number of lines displayed above and below each match can be customized.

```bash
kgrep pods tls-ca
kgrep pods tls-ca 5
kgrep pods tls-ca 2 5
kgrep cm tls-ca 3 -A
kgrep pods tls-ca 2 -n cattle-system
```
![K8s grep](images/kgrep.png)

Useful for tracking down references to certificates, ConfigMaps, volume mounts and other configurations.

## klogcheck - Pod Log Scan

Scans pod logs for potential errors and warnings within a specified time window.

```bash
klogcheck
klogcheck 5m
klogcheck 1h
klogcheck 10m -n cattle-system
```

Only displays pods with matching log entries and includes a summary of the scan.
![K8s Log Check](images/klogcheck.png)
Keyword matches are an indication of potential problems, not necessarily actual errors.

