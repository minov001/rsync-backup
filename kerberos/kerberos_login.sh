#!/bin/bash

if ! [[ "$(id -u)" -eq "0" ]]; then
    echo -e "\nТребуются права root для выполнения скрипта\n"
    exit 1
fi

dir_runscript="$(dirname "$(realpath "$0")")"

[[ -f "$dir_runscript/list_users" ]] || exit 1

IFS=$'\n'

for nameuser in $(cat list_users); do

if [[ -d "$nameuser" ]]; then
echo -n "$nameuser">"$nameuser/.k5login" && chmod 600 "$nameuser/.k5login" && chown "$nameuser" "$nameuser/.k5login"
else
mkhomedir_helper "$nameuser" && chmod 700 "$nameuser" && echo -n "$nameuser">"$nameuser/.k5login" && chmod 600 "$nameuser/.k5login" && chown "$nameuser" "$nameuser/.k5login"
fi
done
