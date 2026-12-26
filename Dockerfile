# Build container
FROM golang:1.26 AS builder

WORKDIR /build
COPY go.mod go.sum ./

RUN set -eux && \
    go mod download && \
    go mod verify

COPY . .

RUN set -eux && \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 \
    go build \
    -trimpath \
    -o main cmd/votelistener/main.go

# Prod container
FROM debian:trixie-slim

RUN set -eux && \
    apt-get update && \
    apt-get upgrade -y && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -u 1000 container

COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/ca-certificates.crt
COPY --from=builder /build/main /srv/votelistener/main

USER 1000
WORKDIR /srv/votelistener

CMD ["/srv/votelistener/main"]
