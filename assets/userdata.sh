#!/bin/bash
# shellcheck disable=SC2034,2154

# --------------------------------------------------------- terraform inputs ---

TELEPORT_EDITION=${tp_edition}
TELEPORT_DOMAIN=${tp_domain}
TELEPORT_CONFIG_ENCODED=${tp_config_encoded}

# ------------------------------------------------------------------- script ---

IMDS_TOKEN=$(curl -sS -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 300")
AWS_REGION=$(curl -sS -H "X-aws-ec2-metadata-token: $IMDS_TOKEN" "http://169.254.169.254/latest/meta-data/placement/region")
echo "AWS_DEFAULT_REGION=$AWS_REGION" >>/etc/default/teleport

echo "$TELEPORT_CONFIG_ENCODED" | base64 -d >/etc/teleport.yaml

# retry: the install fails if another process holds the rpm lock during boot
for attempt in 1 2 3 4 5; do
  TELEPORT_VERSION="$(curl -fsS "https://$TELEPORT_DOMAIN/v1/webapi/automaticupgrades/channel/stable/cloud/version" | sed 's/v//')"
  curl -fsS https://cdn.teleport.dev/install.sh | bash -s "$TELEPORT_VERSION" "$TELEPORT_EDITION"
  command -v teleport >/dev/null && break
  echo "teleport install attempt $attempt failed" >&2
  sleep 30
done

if ! command -v teleport >/dev/null; then
  echo "teleport install failed" >&2
  exit 1
fi

sudo systemctl enable teleport
sudo systemctl start teleport
