#!/usr/bin/env bash
# Demonstrate Bash dynamic scope across nested function calls.

cluster_name='global-default'

print_cluster_name() {
    printf 'Nested function sees cluster: %s\n' "$cluster_name" || return $?
}

shadow_cluster_name() {
    local cluster_name='helper-local-shadow'
    printf 'Shadowing helper local cluster: %s\n' "$cluster_name" || return $?
    print_cluster_name || return $?
}

report_cluster_context() {
    local cluster_name=$1
    print_cluster_name || return $?
    shadow_cluster_name || return $?
    printf 'Caller function still sees cluster: %s\n' "$cluster_name" || return $?
}

if report_cluster_context 'caller-local-cluster'; then
    printf 'After caller returns, global cluster is: %s\n' "$cluster_name" || exit $?
    exit 0
fi

printf '%s\n' 'ERROR: Could not demonstrate dynamic scope.' >&2
exit 1
