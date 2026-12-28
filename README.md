# image-build-cluster-proportional-autoscaler

This repo builds hardened, statically-linked Go binaries from the
[kubernetes-sigs/cluster-proportional-autoscaler](https://github.com/kubernetes-sigs/cluster-proportional-autoscaler) repo, which is published upstream at `registry.k8s.io/cpa/cluster-proportional-autoscaler`.

Binaries are compiled against [`rancher/hardened-build-base`](https://github.com/rancher/image-build-base),
using the Go native FIPS 140-3 cryptographic module snapshot `v1.26.0`.

The resulting scratch image is published at [rancher/hardened-cluster-autoscaler](https://hub.docker.com/r/rancher/hardened-cluster-autoscaler).
