#!/usr/bin/bash
# =============================================================================
# C O P Y R I G H T
# -----------------------------------------------------------------------------
# Copyright (c) 2022-2023 by Helmut Konrad Schewe. All rights reserved.
# This file is property of Helmut Konrad Schewe. Any unauthorized copy,
# use or distribution is an offensive act against international law and may
# be prosecuted under federal law. Its content is company confidential.
# =============================================================================

: "${WORKER:=1}"
: "${JOBS:=10240}"
: "${RUNTIME:=1000000}"

echo "WORKER:  ${WORKER}"
echo "RUNTIME: ${RUNTIME}"
echo "JOBS:    ${JOBS}"

for ((NUMBER=0; NUMBER < (${WORKER}-1); NUMBER++)); do
    echo "start: ${NUMBER}"
    python -m queuemo --jobs=${JOBS} --runtime=${RUNTIME} -VV >> /tmp/${NUMBER}.log &
    sleep 1
done
echo "start: ${NUMBER}"
echo "see progress in NUMBER.log"
echo "running..."
# wait for completion
queuemo --jobs=${JOBS} --runtime=${RUNTIME} -VV >> /tmp/${NUMBER}.log
