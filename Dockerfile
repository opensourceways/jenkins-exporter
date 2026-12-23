# 多阶段构建：构建静态 Go 二进制 + distroless nonroot 运行，镜像 < 50MB。
# 基础镜像默认 SWR（集群 buildkitd 到 docker.io/gcr.io 不通）；本地可 --build-arg 覆盖。
ARG GOLANG_IMAGE=swr.cn-southwest-2.myhuaweicloud.com/base_image/opensourceways/golang:1.25
ARG DISTROLESS_IMAGE=swr.cn-southwest-2.myhuaweicloud.com/base_image/opensourceways/distroless/static-debian12:nonroot
FROM ${GOLANG_IMAGE} AS builder
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/exporter ./cmd/exporter

FROM ${DISTROLESS_IMAGE}
COPY --from=builder /out/exporter /exporter
USER 65532:65532
EXPOSE 9300
ENTRYPOINT ["/exporter"]
