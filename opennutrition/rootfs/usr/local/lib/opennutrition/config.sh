#!/command/with-contenv bashio
# shellcheck shell=bash

# Shared Bashio helpers for the S6 services. Sourced before any app or nginx
# process starts, so option parsing and secret handling stay in one place.

opennutrition_bool() {
    local option="${1}"
    if bashio::config.true "${option}"; then
        printf 'true'
    else
        printf 'false'
    fi
}

opennutrition_db_url() {
    local host port name user password ssl
    host="$(bashio::config 'db_host' 'db21ed7f-postgres-latest')"
    port="$(bashio::config 'db_port' '5432')"
    name="$(bashio::config 'db_name' 'opennutrition')"
    user="$(bashio::config 'db_user' 'opennutrition')"
    password="$(bashio::config 'db_password' '')"
    ssl="$(bashio::config 'db_ssl' 'disable')"

    if [[ -z "${password}" ]]; then
        bashio::exit.nok "db_password is required. Set it to the POSTGRES_PASSWORD of the Postgres app."
    fi

    case "${ssl}" in
        disable|require) ;;
        *)
            bashio::exit.nok "db_ssl must be 'disable' or 'require', got '${ssl}'"
            ;;
    esac

    # jq's @uri percent-encodes characters that would otherwise break a URL,
    # including '@', '/', '?' and '#' in generated passwords.
    local encoded_user encoded_password encoded_name
    encoded_user="$(printf '%s' "${user}" | jq -sRr @uri)"
    encoded_password="$(printf '%s' "${password}" | jq -sRr @uri)"
    encoded_name="$(printf '%s' "${name}" | jq -sRr @uri)"

    printf 'postgres://%s:%s@%s:%s/%s?sslmode=%s' \
        "${encoded_user}" "${encoded_password}" "${host}" "${port}" "${encoded_name}" "${ssl}"
}
