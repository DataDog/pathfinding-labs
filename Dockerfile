# Stage 1: build plabs binary
FROM golang:1.26 AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /plabs ./cmd/plabs


# Stage 2: runtime image
FROM debian:bookworm-slim

# Match the version plabs downloads so there's no mismatch when used as fallback.
# plabs prefers its own managed binary (~/.plabs/bin/terraform); this is the
# system fallback for first-run scenarios before plabs init has been run.
ARG TERRAFORM_VERSION=1.7.0
# Keep the per-architecture SHA-256 values in sync with this version. Version-only overrides fail closed.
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
      amd64) TF_ARCH="amd64"; TF_SHA256="2bac080244845ebd434baf5e8557bd06d53b3c8bc01b7e496b390a56cb40ac5c" ;; \
      arm64) TF_ARCH="arm64"; TF_SHA256="33094b8c677460e7c6496a89770ae702bb8d9c6613d4a8485897da006d1919b5" ;; \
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
