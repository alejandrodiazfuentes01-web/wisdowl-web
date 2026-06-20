#!/bin/bash
# Auto-deploy de wisdowl.com en la Orange Pi.
# Lo ejecuta el cron del usuario orangepi cada 5 min: hace git pull si hay cambios.
# Mismo patrón que deploy-como-la-seda.sh.

cd /home/orangepi/wisdowl-web || exit 1
OUT=$(git pull --ff-only 2>&1)
if [ "$OUT" != "Already up to date." ]; then
  echo "$(date '+%F %T') | $OUT" >> /home/orangepi/deploy-wisdowl.log
fi
