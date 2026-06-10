#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 1 ]]; then
  echo "Usage: $0 <public-ip> [version]" >&2
  exit 1
fi

PUBLIC_IP="$1"
VERSION="${2:-${MINECRAFT_VERSION:-26.1.2}}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
ANSIBLE_DIR="${REPO_ROOT}/ansible"
INVENTORY_PATH="${ANSIBLE_DIR}/inventory.ini"
SOURCE_KEY="${REPO_ROOT}/.ssh/minecraft-part2"
PRIVATE_KEY="${HOME}/.ssh/minecraft-part2"

if [[ ! -f "${SOURCE_KEY}" ]]; then
  echo "Missing SSH private key: ${SOURCE_KEY}" >&2
  exit 1
fi

mkdir -p "${HOME}/.ssh"
cp "${SOURCE_KEY}" "${PRIVATE_KEY}"
chmod 600 "${PRIVATE_KEY}"

cat > "${INVENTORY_PATH}" <<EOF
[minecraft]
${PUBLIC_IP} ansible_user=ec2-user ansible_ssh_private_key_file=${PRIVATE_KEY} ansible_python_interpreter=/usr/bin/python3
EOF

ansible-playbook -i "${INVENTORY_PATH}" "${ANSIBLE_DIR}/minecraft.yml" --extra-vars "minecraft_version=${VERSION}"
