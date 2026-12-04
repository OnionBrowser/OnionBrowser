#!/bin/sh

#  update-blocklist.sh
#  AnyoneBrowser
#
#  Created by Benjamin Erhart on 24.07.25.
#  Copyright © 2025 Anyone. All rights reserved.

load() {
    curl --remote-name --progress-bar --location $1
}

BLOCKLIST_NAME=light-onlydomains.txt

BASE=$(dirname "$0")
cd "$BASE/../Resources"

# Test if file is older then 1 day.
OLD="$(find $BLOCKLIST_NAME -mmin +1440 2>/dev/null)"

# Only download, if file is not existing or older than 1 day.
if [ ! -f "$BLOCKLIST_NAME" -o ! -z "$OLD" ]; then
	load "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/wildcard/$BLOCKLIST_NAME"
fi

# Test if file is older then 1 week.
OLD="$(find geoip -mmin +10080 2>/dev/null)"

# Only download, if files are not existing or older than 1 week.
if [ ! -f geoip -o ! -z "$OLD" ]; then
    load https://gitlab.torproject.org/tpo/core/tor/-/raw/main/src/config/geoip
    load https://gitlab.torproject.org/tpo/core/tor/-/raw/main/src/config/geoip6
fi
