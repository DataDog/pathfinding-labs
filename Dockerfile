# Stage 1: build plabs binary
FROM golang:1.26 AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /plabs ./cmd/plabs


# Stage 2: runtime image
FROM debian:bookworm-slim

# System terraform for running terraform directly in the container. plabs itself
# never uses it: `plabs init` downloads and checksum-verifies its own managed
# binary (~/.plabs/bin/terraform), and plabs puts that binary first on PATH for
# terraform runs and demo/cleanup scripts. Keep this version equal to
# TerraformVersion in internal/terraform/installer.go so both binaries match.
ARG TERRAFORM_VERSION=1.15.3
# Keep the per-architecture SHA-256 values in sync with this version (copy them
# from the signed release SHA256SUMS). Version-only overrides fail closed.
ARG TARGETARCH

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    bash \
    ca-certificates \
    curl \
    git \
    jq \
    python3 \
    python3-pip \
    unzip \
    zip \
    && rm -rf /var/lib/apt/lists/*

# Install Terraform
RUN set -eux; \
    ARCH=$(dpkg --print-architecture); \
    case "$ARCH" in \
      amd64) TF_ARCH="amd64"; TF_SHA256="c3d4b579064745a5f7e918125db23b12ba52a8a7287adb9f32c49d637e02e3bf" ;; \
      arm64) TF_ARCH="arm64"; TF_SHA256="9824eb010b835b2c872440a337a69acfa1782d36c24d3c09fe5defe75defc511" ;; \
      *) echo "Unsupported architecture: $ARCH" && exit 1 ;; \
    esac; \
    curl -fsSL "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_${TF_ARCH}.zip" \
      -o /tmp/terraform.zip && \
    echo "$TF_SHA256  /tmp/terraform.zip" | sha256sum -c - && \
    unzip /tmp/terraform.zip -d /usr/local/bin && \
    rm /tmp/terraform.zip && \
    terraform version

# Install AWS CLI v2
RUN set -eux; \
    ARCH=$(dpkg --print-architecture); \
    case "$ARCH" in \
      amd64) AWS_ARCH="x86_64" ;; \
      arm64) AWS_ARCH="aarch64" ;; \
      *) echo "Unsupported architecture: $ARCH" && exit 1 ;; \
    esac; \
    curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" \
      -o /tmp/awscliv2.zip && \
    unzip /tmp/awscliv2.zip -d /tmp && \
    /tmp/aws/install && \
    rm -rf /tmp/awscliv2.zip /tmp/aws && \
    aws --version

# Install AWS SSM Session Manager plugin (required for `aws ssm start-session`)
RUN set -eux; \
    ARCH=$(dpkg --print-architecture); \
    case "$ARCH" in \
      amd64) SSM_ARCH="ubuntu_64bit" ;; \
      arm64) SSM_ARCH="ubuntu_arm64" ;; \
      *) echo "Unsupported architecture: $ARCH" && exit 1 ;; \
    esac; \
    curl -fsSL "https://s3.amazonaws.com/session-manager-downloads/plugin/latest/${SSM_ARCH}/session-manager-plugin.deb" \
      -o /tmp/session-manager-plugin.deb && \
    dpkg -i /tmp/session-manager-plugin.deb && \
    rm /tmp/session-manager-plugin.deb && \
    session-manager-plugin --version

COPY --from=builder /plabs /usr/local/bin/plabs

ENV TERM=xterm-256color
ENV HOME=/root

ENTRYPOINT ["bash"]
