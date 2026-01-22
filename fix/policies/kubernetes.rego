# OPA Policy: Kubernetes Security Best Practices
# Перевіряє, чи додержуються Kubernetes manifests безпекових вимог

package kubernetes.admission

# Deny pods running as root
deny[msg] {
    input.request.kind.kind == "Pod"
    not input.request.object.spec.securityContext.runAsNonRoot
    msg := "Pods must run as non-root user (runAsNonRoot: true)"
}

# Deny containers without security context
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    not container.securityContext
    msg := sprintf("Container '%v' must have securityContext defined", [container.name])
}

# Deny containers with allowPrivilegeEscalation
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    container.securityContext.allowPrivilegeEscalation == true
    msg := sprintf("Container '%v' must not allow privilege escalation", [container.name])
}

# Deny containers without dropped capabilities
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    not container.securityContext.capabilities.drop
    msg := sprintf("Container '%v' must drop capabilities", [container.name])
}

# Deny containers not dropping ALL capabilities
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    not contains_all(container.securityContext.capabilities.drop)
    msg := sprintf("Container '%v' must drop ALL capabilities", [container.name])
}

# Deny images with 'latest' tag
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    endswith(container.image, ":latest")
    msg := sprintf("Container '%v' uses 'latest' tag - use specific version", [container.name])
}

# Deny images without version tag
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    not contains(container.image, ":")
    msg := sprintf("Container '%v' must specify image version tag", [container.name])
}

# Deny containers without resource limits
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    not container.resources.limits
    msg := sprintf("Container '%v' must have resource limits defined", [container.name])
}

# Deny containers without readOnlyRootFilesystem
deny[msg] {
    input.request.kind.kind == "Pod"
    container := input.request.object.spec.containers[_]
    not container.securityContext.readOnlyRootFilesystem == true
    msg := sprintf("Container '%v' must use readOnlyRootFilesystem", [container.name])
}

# Deny pods without seccomp profile
deny[msg] {
    input.request.kind.kind == "Pod"
    not input.request.object.spec.securityContext.seccompProfile
    msg := "Pod must have seccompProfile defined"
}

# Helper functions
contains_all(capabilities) {
    capabilities[_] == "ALL"
}

contains(str, substr) {
    contains(str, substr)
}
