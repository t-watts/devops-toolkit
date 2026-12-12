#!/bin/bash

# Kubernetes Helper Functions
#
# A collection of Bash functions and aliases I use to simplify everyday Kubernetes administration, troubleshooting, and testing.
#
# Load into your current shell:
#   source kubernetes/helpers.sh
#
# To load automatically, add the following to ~/.bashrc:
#   source "$HOME/devops-toolkit/kubernetes/helpers.sh"
#
# These functions use KUBE_PS1_BINARY if set, otherwise they default to kubectl. They respect the active kubeconfig.
#
# Usage examples:
#   kimages -A
#   kresources -n cattle-system
#   kevents -A
#   kwarnings -A
#   kpn <node-name>
#   kx <pod-name>
#   kgrep pods tls-ca 2 -A
#   klogcheck 10m
#   kcurler
#   klogger "ERROR: Connection failed" 5
#
# See 02-troubleshooting-helpers.md for additional examples.
# Verify your active cluster and namespace before running commands.
#
#
kimages () 
{ 
    "${KUBE_PS1_BINARY:-kubectl}" get pods "$@" -o go-template='{{range .items}}{{range .status.containerStatuses}}{{if .state.running}}{{.image}}{{"\n"}}{{end}}{{end}}{{end}}' | sort | uniq -c | sort -nr
}
kresources () 
{ 
    local bin="${KUBE_PS1_BINARY:-kubectl}";
    "$bin" api-resources --verbs=list --namespaced -o name | xargs -r -n 1 "$bin" get --show-kind --ignore-not-found "$@"
}
kevents () 
{ 
    "${KUBE_PS1_BINARY:-kubectl}" get events --sort-by=.lastTimestamp "$@"
}
kpods-on-node () 
{ 
    if [[ -z "$1" ]]; then
        echo "Usage: kpods-on-node <node-name>";
        return 1;
    fi;
    local node="$1";
    shift;
    "${KUBE_PS1_BINARY:-kubectl}" get pods -A -o wide --field-selector "spec.nodeName=$node" "$@"
}
kx () 
{ 
    if [[ -z "${1:-}" ]]; then
        echo "Usage: kx <pod-name> [options]";
        return 1;
    fi;
    local bin="${KUBE_PS1_BINARY:-kubectl}";
    local pod="$1";
    shift;
    if "$bin" exec "$pod" "$@" -- bash -c 'exit 0' > /dev/null 2>&1; then
        "$bin" exec -it "$pod" "$@" -- bash;
    else
        "$bin" exec -it "$pod" "$@" -- sh;
    fi
}
kgrep () 
{ 
    if [[ $# -lt 2 ]]; then
        echo "Usage: kgrep <resource> <string> [before] [after] [options]";
        return 1;
    fi;
    local bin="${KUBE_PS1_BINARY:-kubectl}";
    local resource="$1";
    local pattern="$2";
    local before=2;
    local after=2;
    shift 2;
    if [[ "${1:-}" =~ ^[0-9]+$ ]]; then
        before="$1";
        after="$1";
        shift;
        if [[ "${1:-}" =~ ^[0-9]+$ ]]; then
            after="$1";
            shift;
        fi;
    fi;
    "$bin" get "$resource" -o yaml "$@" | grep --color=auto -F --color=auto -B "$before" -A "$after" -- "$pattern"
}
klogcheck () 
{ 
    local bin="${KUBE_PS1_BINARY:-kubectl}";
    local since="${1:-10m}";
    local pattern='\b(err|errors?|warn(ing)?s?|wrn|fail(ed|ure|ing)?|unsuccessful|stopped|corrupt(ed|ion)?|missing|lacking|unused|discard(ed)?|deprecated|unable|expired|bad|fatal|panic|exception|timeout|denied|refused)\b|not have|timed out';
    local pods ns pod logs matches;
    local scanned=0 found=0 failed=0;
    local color=never;
    [[ -t 1 ]] && color=always;
    if (( $# > 0 )); then
        shift;
    fi;
    if (( $# == 0 )); then
        set -- -A;
    fi;
    pods=$("$bin" get pods "$@" -o jsonpath='{range .items[*]}{.metadata.namespace}{"\t"}{.metadata.name}{"\n"}{end}') || return 1;
    printf '\033[1;36mScanning pod logs from the last %s...\033[0m\n' "$since";
    while IFS='	' read -r ns pod; do
        [[ -z "$pod" ]] && continue;
        ((scanned+=1));
        if ! logs=$("$bin" logs "$pod" -n "$ns" --since="$since" --all-containers=true --timestamps=true --request-timeout=20s 2> /dev/null); then
            ((failed+=1));
        fi;
        if matches=$(printf '%s\n' "$logs" | grep -Ei --color="$color" "$pattern"); then
            ((found+=1));
            printf '\n\033[1;31mPOD: %s/%s\033[0m\n' "$ns" "$pod";
            printf '%s\n' "$matches";
        fi;
    done <<< "$pods";
    printf '\n\033[1;36mSCAN SUMMARY\033[0m\n';
    printf 'Pods scanned:             %s\n' "$scanned";
    printf 'Pods with potential issues: %s\n' "$found";
    printf 'Log retrieval failures:   %s\n' "$failed"
}
alias kpn='kpods-on-node'
alias kwarnings='kevents --field-selector type=Warning'
