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

TELEPORT_VERSION="$(curl "https://$TELEPORT_DOMAIN/v1/webapi/automaticupgrades/channel/stable/cloud/version" | sed 's/v//')"

echo "$TELEPORT_CONFIG_ENCODED" | base64 -d >/etc/teleport.yaml
curl https://cdn.teleport.dev/install.sh | bash -s $TELEPORT_VERSION $TELEPORT_EDITION

sudo systemctl enable teleport
sudo systemctl start teleport
