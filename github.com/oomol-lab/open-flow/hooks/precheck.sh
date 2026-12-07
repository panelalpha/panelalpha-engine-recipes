#!/bin/bash
# The deployment's Operator token, generated once into ~/.panelalpha (which
# survives a redeploy; ~/project does not) and adopted by the engine as the
# recipe's OPEN_FLOW_TOKEN credential (credentials.adopt_from in
# panelalpha.yaml).
#
# It runs at precheck -- before the clone, and so before the engine delivers
# the login -- because adopt_from is only read while the engine has no stored
# value for the field, which is the first deploy of an account. From then on
# the engine owns the token: it rewrites ~/.panelalpha/app-credentials.env
# from its own record on every deploy, and this file is never read again.
# A token the operator sets as the project's own OPEN_FLOW_TOKEN environment
# variable wins over it, as it does for every declared field.
#
# 40 hex characters, because Server refuses an OPEN_FLOW_TOKEN shorter than 32
# UTF-8 bytes and exits: the engine's generated password is 24.
set -e
STORE="${HOME}/.panelalpha/open-flow"
mkdir -p "${HOME}" "${STORE}"
chmod 700 "${HOME}/.panelalpha" "${STORE}"

if [ ! -s "${STORE}/operator.env" ]; then
    (umask 077; printf 'OPEN_FLOW_TOKEN=%s\n' "$(openssl rand -hex 20)" > "${STORE}/operator.env")
    echo "[panelalpha] open-flow: generated the Operator token into ${STORE}/operator.env" >&2
fi
chmod 600 "${STORE}/operator.env"
