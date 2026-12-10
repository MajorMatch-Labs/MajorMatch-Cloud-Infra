#!/usr/bin/env bash
# Run inside Ubuntu after copying gateway-infra to /opt/majormatch/gateway-infra.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y python3 openssh-client curl ca-certificates sqlite3
install -d -m 700 /root/.ssh
install -d /var/log/majormatch
python3 -m py_compile /opt/majormatch/gateway-infra/scripts/joy3_edge_node.py
cat > /usr/local/bin/majormatch-edge <<'EOF'
#!/bin/bash
set -euo pipefail
cd /opt/majormatch/gateway-infra
exec python3 -u scripts/joy3_edge_node.py
EOF
chmod 755 /usr/local/bin/majormatch-edge
echo 'Ready: run majormatch-edge inside Ubuntu.'
