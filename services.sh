#!/bin/bash
# Shared by the container entrypoint and the offline, read-only planner.
# Only the four service flags and the checked-in port defaults are used.
. "$(dirname "${BASH_SOURCE[0]}")/ports.sh" || exit 1

ENABLE_CODE_SERVER=${ENABLE_CODE_SERVER:-true}
ENABLE_JUPYTER_LAB=${ENABLE_JUPYTER_LAB:-true}
ENABLE_JUPYTER_NOTEBOOK=${ENABLE_JUPYTER_NOTEBOOK:-true}
ENABLE_TTYD=${ENABLE_TTYD:-true}

check_flags() {
    local key
    for key in ENABLE_CODE_SERVER ENABLE_JUPYTER_LAB ENABLE_JUPYTER_NOTEBOOK ENABLE_TTYD; do
        case "${!key}" in
            true|false) ;;
            *) printf '%s must be true or false\n' "$key" >&2; return 2 ;;
        esac
    done
}

show_service() {
    if [ "$2" = true ]; then
        printf '%-18s on     %s\n' "$1" "$3"
    else
        printf '%-18s off    -\n' "$1"
    fi
}

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    case "$*" in
        --minimal)
            ENABLE_CODE_SERVER=false
            ENABLE_JUPYTER_LAB=false
            ENABLE_JUPYTER_NOTEBOOK=false
            ENABLE_TTYD=false ;;
        '') ;;
        *) echo 'Usage: bash services.sh [--minimal]' >&2; exit 2 ;;
    esac
    check_flags || exit 2
    printf 'Service            State  Container TCP port\n'
    show_service 'Code Server' "$ENABLE_CODE_SERVER" "$CODE_SERVER_PORT"
    show_service 'JupyterLab' "$ENABLE_JUPYTER_LAB" "$JUPYTER_LAB_PORT"
    show_service 'Jupyter Notebook' "$ENABLE_JUPYTER_NOTEBOOK" "$JUPYTER_NOTEBOOK_PORT"
    show_service 'ttyd' "$ENABLE_TTYD" "$TTYD_PORT"
    echo 'SSH                off    - (sshd is not started)'
    echo 'Base Compose publishes 0 host ports. For a shell use docker compose exec main bash.'
    echo 'Preview only. Uses shell flags, ignores .env and starts nothing.'
else
    check_flags || exit 2
fi
