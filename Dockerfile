ARG GO_IMAGE=rancher/hardened-build-base:v1.26.12b2

# Image that provides cross compilation tooling.
FROM --platform=$BUILDPLATFORM rancher/mirrored-tonistiigi-xx:1.6.1 AS xx

FROM --platform=$BUILDPLATFORM ${GO_IMAGE} AS base-builder
COPY --from=xx / /
# setup required packages
RUN set -x && \
    apk --no-cache add \
    file \
    git

# setup the autoscaler build
FROM base-builder AS autoscaler-builder
ARG PKG=github.com/kubernetes-sigs/cluster-proportional-autoscaler
RUN git clone --depth=1 https://${PKG}.git $GOPATH/src/${PKG}
ARG TAG
WORKDIR $GOPATH/src/${PKG}
RUN git fetch --all --tags --prune
RUN git checkout tags/${TAG} -b ${TAG}

ARG TARGETPLATFORM

COPY go-mod-overrides ./go-mod-overrides
RUN go-mod-overrides.sh ./go-mod-overrides

RUN xx-go --wrap && \
    GOFIPS140=v1.26.0 \
    GO_LDFLAGS="-s -w -X ${PKG}/pkg/version.VERSION=${TAG}" \
    go-build-static.sh -gcflags=-trimpath=${GOPATH}/src -o . ./...
RUN go-assert-static.sh cluster-proportional-autoscaler
RUN go-assert-fips.sh cluster-proportional-autoscaler
RUN install cluster-proportional-autoscaler /usr/local/bin

FROM scratch AS autoscaler
COPY --from=autoscaler-builder /usr/local/bin/cluster-proportional-autoscaler /cluster-proportional-autoscaler
ENTRYPOINT ["/cluster-proportional-autoscaler"]
