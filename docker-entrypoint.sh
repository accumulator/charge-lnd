#!/usr/bin/env sh

# Docker does not expand a leading '~' in ENV values, and the shell does not
# expand it inside quoted variable expansions. Normalize the paths ourselves so
# that both absolute paths and '~'-relative values work.
expand_tilde() {
  case "$1" in
    "~") printf '%s' "$HOME" ;;
    "~/"*) printf '%s' "$HOME/${1#\~/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

LND_DIR=$(expand_tilde "${LND_DIR:-$HOME/.lnd}")
TLS_CERT_PATH=$(expand_tilde "${TLS_CERT_PATH:-$LND_DIR/tls.cert}")
MACAROON_PATH=$(expand_tilde "$MACAROON_PATH")

if [ -z "$MACAROON_PATH" ]
then
  exec /usr/local/bin/charge-lnd \
    --grpc "${GRPC_LOCATION}" \
    --lnddir "${LND_DIR}" \
    --tlscert "${TLS_CERT_PATH}" \
    -c "${CONFIG_LOCATION}" \
    "$@"
else
  exec /usr/local/bin/charge-lnd \
    --grpc "${GRPC_LOCATION}" \
    --lnddir "${LND_DIR}" \
    --tlscert "${TLS_CERT_PATH}" \
    --macaroon "${MACAROON_PATH}" \
    -c "${CONFIG_LOCATION}" \
    "$@"
fi
