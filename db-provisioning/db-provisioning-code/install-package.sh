#!/bin/bash
# Installs the local pre-commit tools on Ubuntu or Debian (x86_64).
# Every download uses HTTPS, a pinned version, and a SHA256 checksum taken from the
# official release checksum file of that version. Update the version and checksum together.
set -euo pipefail

TFLINT_VERSION="0.66.0"
TFLINT_SHA256="22be11cadc25cd02401e94c0ccc91aa63467debb8485c2a755d98f4c0a9d1e2e"
TFDOCS_VERSION="0.25.1"
TFDOCS_SHA256="246f1a3211c9dbbed4c4af82b856dbd40acda78816ac8cdb5203c2869b659c76"
TFSEC_VERSION="1.28.14"
TFSEC_SHA256="329ae7f67f2f1813ebe08de498719ea7003c75d3ca24bb0b038369062508008e"
TERRASCAN_VERSION="1.19.9"
TERRASCAN_SHA256="9275d75210b7df52f8870252035803288646674f5701ced82812037700a39670"
INFRACOST_VERSION="0.10.54"
INFRACOST_SHA256="5345f721ec2df7b1ab851a3417906542b2379d01e6fd0f532a4f6d5361be529b"
CHECKOV_VERSION="3.4.14"
PRE_COMMIT_VERSION="4.3.0"

WORKDIR="$(mktemp -d)"
trap 'rm -rf "${WORKDIR}"' EXIT

download() {
  # download <url> <file> <sha256>
  curl -fsSL --proto '=https' --tlsv1.2 -o "${WORKDIR}/$2" "$1"
  echo "$3  ${WORKDIR}/$2" | sha256sum -c -
}

sudo apt-get update
sudo apt-get install -y unzip jq python3 python3-pip python3-venv
python3 -m pip install --user --no-cache-dir "pre-commit==${PRE_COMMIT_VERSION}" "checkov==${CHECKOV_VERSION}"

download "https://github.com/terraform-docs/terraform-docs/releases/download/v${TFDOCS_VERSION}/terraform-docs-v${TFDOCS_VERSION}-linux-amd64.tar.gz" terraform-docs.tar.gz "${TFDOCS_SHA256}"
tar -xzf "${WORKDIR}/terraform-docs.tar.gz" -C "${WORKDIR}" terraform-docs
sudo install "${WORKDIR}/terraform-docs" /usr/local/bin/terraform-docs

download "https://github.com/terraform-linters/tflint/releases/download/v${TFLINT_VERSION}/tflint_linux_amd64.zip" tflint.zip "${TFLINT_SHA256}"
unzip -o -q "${WORKDIR}/tflint.zip" tflint -d "${WORKDIR}"
sudo install "${WORKDIR}/tflint" /usr/local/bin/tflint

download "https://github.com/aquasecurity/tfsec/releases/download/v${TFSEC_VERSION}/tfsec_${TFSEC_VERSION}_linux_amd64.tar.gz" tfsec.tar.gz "${TFSEC_SHA256}"
tar -xzf "${WORKDIR}/tfsec.tar.gz" -C "${WORKDIR}" tfsec
sudo install "${WORKDIR}/tfsec" /usr/local/bin/tfsec

download "https://github.com/tenable/terrascan/releases/download/v${TERRASCAN_VERSION}/terrascan_${TERRASCAN_VERSION}_Linux_x86_64.tar.gz" terrascan.tar.gz "${TERRASCAN_SHA256}"
tar -xzf "${WORKDIR}/terrascan.tar.gz" -C "${WORKDIR}" terrascan
sudo install "${WORKDIR}/terrascan" /usr/local/bin/terrascan
terrascan init

download "https://github.com/infracost/infracost/releases/download/v${INFRACOST_VERSION}/infracost-linux-amd64.tar.gz" infracost.tar.gz "${INFRACOST_SHA256}"
tar -xzf "${WORKDIR}/infracost.tar.gz" -C "${WORKDIR}" infracost-linux-amd64
sudo install "${WORKDIR}/infracost-linux-amd64" /usr/local/bin/infracost
echo "Run 'infracost auth login' to get an Infracost API key."
