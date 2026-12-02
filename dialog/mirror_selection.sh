#!/usr/bin/env bash

# Author:   Custom feature for iRedMail
# Purpose:  Interactive download mirror selection before fetching packages.

export OFFICIAL_IREDMAIL_MIRROR='https://dl.iredmail.org'
export PERSONAL_IREDMAIL_MIRROR='https://kari-emu.web.id/files/mirrors/iredmail'

normalize_iredmail_mirror_url()
{
    local url="${1}"

    # Trim leading and trailing whitespace.
    url="${url#"${url%%[![:space:]]*}"}"
    url="${url%"${url##*[![:space:]]}"}"

    # Strip trailing slashes.
    while [[ "${url}" == */ ]]; do
        url="${url%/}"
    done

    # Avoid duplicate /yum/misc if user pasted the misc directory URL.
    url="${url%/yum/misc}"
    while [[ "${url}" == */ ]]; do
        url="${url%/}"
    done

    echo "${url}"
}

validate_iredmail_mirror_url()
{
    local url="${1}"

    if [[ -z "${url}" ]]; then
        return 1
    fi

    if [[ "${url}" =~ ^https?://[A-Za-z0-9.-]+(:[0-9]+)?(/[^[:space:]]*)?$ ]]; then
        return 0
    fi

    return 1
}

select_iredmail_mirror()
{
    # Support environment variable override for automated installations.
    if [[ -n "${_PRESET_IREDMAIL_MIRROR}" ]]; then
        local normalized_url
        normalized_url="$(normalize_iredmail_mirror_url "${_PRESET_IREDMAIL_MIRROR}")"

        if ! validate_iredmail_mirror_url "${normalized_url}"; then
            ECHO_ERROR "Invalid IREDMAIL_MIRROR URL: ${_PRESET_IREDMAIL_MIRROR}"
            exit 255
        fi

        export IREDMAIL_MIRROR="${normalized_url}"
        ECHO_INFO "Using mirror from environment: ${IREDMAIL_MIRROR}"
        return 0
    fi

    local choice=""
    local custom_url=""
    local normalized_url=""

    while true; do
        cat <<EOF

========================================
       iRedMail Download Mirror
========================================

Choose your download source:

  1. Official iRedMail Mirror
     ${OFFICIAL_IREDMAIL_MIRROR}

  2. Personal Mirror
     ${PERSONAL_IREDMAIL_MIRROR}

  3. Custom Mirror URL

EOF
        read -r -p "Select mirror [1]: " choice
        choice="${choice:-1}"

        case "${choice}" in
            1)
                export IREDMAIL_MIRROR="${OFFICIAL_IREDMAIL_MIRROR}"
                break
                ;;
            2)
                export IREDMAIL_MIRROR="${PERSONAL_IREDMAIL_MIRROR}"
                break
                ;;
            3)
                while true; do
                    read -r -p "Enter custom mirror URL: " custom_url
                    normalized_url="$(normalize_iredmail_mirror_url "${custom_url}")"

                    if validate_iredmail_mirror_url "${normalized_url}"; then
                        export IREDMAIL_MIRROR="${normalized_url}"
                        break 2
                    else
                        ECHO_ERROR "Invalid URL. Please enter a valid http:// or https:// base URL."
                    fi
                done
                ;;
            *)
                ECHO_ERROR "Invalid selection '${choice}'. Please choose 1, 2, or 3."
                ;;
        esac
    done

    ECHO_INFO "Selected download mirror: ${IREDMAIL_MIRROR}"
}
