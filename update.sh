#!/bin/bash

unquote() {
	if [[ "$*" =~ ^[\"\'](.*)[\"\']$ ]]; then
		echo "${BASH_REMATCH[1]}"
	else
		echo "$*"
	fi
}

get_raw_var() {
	grep -w "$2" "$1" | cut -d '=' -f2
}

get_var() {
	unquote $(get_raw_var $1 $2)
}

update_target() {
	echo "Updating $( basename "$1")"

	# Retrieve config values
	CW_ADDRESS=$(get_var "$1" "cw_address")

	CW_CERT_NAME=$(get_var "$1" "cw_cert_name")
	CW_CERT_APIKEY=$(get_var "$1" "cw_cert_apikey")
	CW_KEY_NAME=$(get_var "$1" "cw_key_name")
	CW_KEY_APIKEY=$(get_var "$1" "cw_key_apikey")

	SSL_CERT_PATH=$(get_var "$1" "ssl_cert_path")
	SSL_KEY_PATH=$(get_var "$1" "ssl_key_path")

	RELOAD_ACTION=$(get_var "$1" "reload_action")

	# Temp files
	TEMP_CERT="$TEMP_FOLDER/temp-cert.pem"
	TEMP_KEY="$TEMP_FOLDER/temp-key.pem"

	curl -fsSL -H "X-API-Key: $CW_CERT_APIKEY" "$CW_ADDRESS/certwarden/api/v1/download/certificates/$CW_CERT_NAME" -o "$TEMP_CERT"
	curl -fsSL -H "X-API-Key: $CW_KEY_APIKEY" "$CW_ADDRESS/certwarden/api/v1/download/privatekeys/$CW_KEY_NAME" -o "$TEMP_KEY"

	# Install files if changed
	if ! cmp -s "$TEMP_CERT" "$SSL_CERT_PATH" || ! cmp -s "$TEMP_KEY" "$SSL_KEY_PATH"; then
		echo "Cert/Key changed - updating"
		install -m 644 "$TEMP_CERT" "$SSL_CERT_PATH"
		install -m 600 "$TEMP_KEY" "$SSL_KEY_PATH"

		echo "Performing reload action"
		bash -c "$RELOAD_ACTION"
	else
		echo "No changes - skipping"
	fi
}

main() {
	echo "cw-client::update - start"

	# CD to script folder
	cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

	# Setup temp folder
    TEMP_FOLDER=$(mktemp -d)
    trap 'rm -rf "$TEMP_FOLDER"' EXIT

	# Perform update on each config file
	for file in ./targets.d/*; do
		if [[ -f "$file" ]]; then
			update_target "$file"
		fi
	done

	echo "cw-client::update - complete"
}

main
