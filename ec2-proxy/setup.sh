#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

dnf install -y nginx nginx-mod-stream

install -d /etc/nginx/stream.d
install -m 0644 nginx-stream.conf /etc/nginx/stream.d/derrops.conf

# stream {} lives at nginx.conf's top level, not inside http{}, and no distro
# ships an include for it
grep -q '/etc/nginx/stream.d/\*\.conf' /etc/nginx/nginx.conf \
  || printf '\ninclude /etc/nginx/stream.d/*.conf;\n' >> /etc/nginx/nginx.conf

nginx -t
systemctl enable nginx
systemctl restart nginx
