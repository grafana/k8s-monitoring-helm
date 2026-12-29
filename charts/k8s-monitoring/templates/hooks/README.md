<!--alex disable hook-->
<!--alex disable hooks-->

# Helm Hooks

This directory contains Helm hooks that ensure proper deployment order and reliability of the k8s-monitoring chart.

## Pre Install/Upgrade Hooks

### Validate Configuration

This pre-install/pre-upgrade hook validates each enabled collector's generated Alloy config before any chart resources
are applied. For every enabled collector it creates a hook-annotated `ConfigMap` containing the rendered `config.alloy`
(byte-identical to the config the collector will run) and a `Pod` that runs the Alloy image. The pod runs `alloy validate` against the config; the install or upgrade is
aborted on any syntax or load error. Alloy is invoked directly rather than through a shell, so distroless Alloy images
work.

The pod has an `activeDeadlineSeconds` (`configValidator.activeDeadlineSeconds`, 180 by default), so a pod that cannot
pull its image or be scheduled fails with `DeadlineExceeded` and does not wait for Helm's timeout.

When validation fails, the `Pod` is kept so you can read its logs. The `ConfigMap` holds the config, which can embed
credentials. With Helm 3.19 or later (including Helm 4), Helm deletes it when validation fails. Older Helm versions
leave it until the next install or upgrade replaces it, so delete it by hand if that matters.

This hook is opt-in. Enable it with `configValidator.enabled: true`. The validator image and pod settings
(`configValidator.image`, `podLabels`, `podAnnotations`, `securityContext`, `resources`, `nodeSelector`,
`tolerations`, `serviceAccount`, `extraArgs`) can be set explicitly, mirroring the Alloy Operator hooks. When the
image is not set, it defaults to the per-collector Alloy image, then to the Alloy version pinned by this chart's
Alloy Operator. `alloy validate` writes nothing to disk and needs no privileges, so the default `securityContext`
meets the `restricted` Pod Security Standard (non-root user 473, read-only root filesystem, no privilege escalation, all
capabilities dropped, `RuntimeDefault` seccomp). Set `configValidator.securityContext` to `null` to remove it, or
`configValidator.securityContext.runAsUser` to `null` on platforms that assign their own user IDs, such as OpenShift.

Because `alloy validate` runs nothing, Windows collectors are validated with the Linux Alloy image, so the pod needs no
Windows node. `configValidator.nodeSelector` defaults to `kubernetes.io/os: linux` so the pod lands on a Linux node in
mixed clusters. If a collector sets `image.distroless: true`, the validator uses the matching `-distroless` tag. A collector's `--feature.*` flags in `alloy.extraArgs` (such as community components) are passed to
`alloy validate`; its other flags are for `alloy run` and are not. `alloy validate` also fails on deprecated functions
(such as `env()` or `nonsensitive()`) in your own `extraConfig`, which `alloy run` only warns about. The chart's own
generated config does not use them.

Steps:

1.  Renders one `ConfigMap` and one `Pod` per enabled collector with the `pre-install,pre-upgrade` hook annotations.
2.  Pod runs `alloy validate` on the rendered config.
3.  A non-zero exit aborts the install or upgrade before normal chart resources are applied.

## Post Install/Upgrade Hooks

### Add Finalizer

This post-install/post-upgrade hook adds a finalizer to the Alloy Operator Deployment. This ensures that the operator
can not be deleted before the Alloy instances are cleaned up, preventing orphaned resources.

Steps:

1.  Adds a finalizer to the Alloy Operator Deployment

## Pre Delete Hooks

### Remove Alloy and Finalizer

This pre-delete hook requests deletion of the Alloy instances created by this Helm chart, waits for their deletion with
a bounded timeout, and then removes the finalizer from the Alloy Operator Deployment. If Alloy instances remain when the
timeout expires, the hook fails and leaves the operator Deployment finalizer in place so the operator can continue
cleanup.

Steps:

1.  Deletes all Alloy instances created by this Helm chart
2.  Waits up to `alloy-operator.waitForAlloyRemoval.timeoutSeconds` for all Alloy instances to be deleted
3.  Removes the finalizer from the Alloy Operator Deployment

The hook Job has a deadline 60 seconds longer than the Alloy deletion timeout. Configure the deletion timeout below
the Helm or Flux uninstall timeout so the hook can fail with diagnostics before its caller times out.
