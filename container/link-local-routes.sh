#!/usr/bin/env bash
set -u
export LC_ALL=C

case "${1:-}" in
    "")      apply=0 ;;
    --apply) apply=1 ;;
    *) printf 'Usage: %s [--apply]\n' "$0" >&2; exit 2 ;;
esac

if (( apply && EUID != 0 )); then
    echo 'Use sudo with --apply.' >&2
    exit 1
fi

# Filter out replies from any address owned by this host.
local_ips=$(ip -o -6 addr show scope link |
    awk '{split($4, a, "/"); print tolower(a[1])}')

status=0
for path in /sys/class/net/*; do
    iface=${path##*/}
    read -r flags < "$path/flags" || continue
    (( flags & 0x8 )) && continue  # IFF_LOOPBACK

    ips=$(ip -o -6 addr show dev "$iface" scope link |
        awk '!/ tentative | dadfailed / {split($4, a, "/"); print a[1]}')
    [[ -n $ips ]] || continue
    printf '%s: local %s\n' "$iface" "${ips//$'\n'/, }"

    peers=$(ping -6 -n -I "$iface" -c 2 -w 3 ff02::1 |
        awk '/bytes from / {
            sub(/^.*bytes from /, "")
            sub(/: icmp_seq=.*$/, "")
            sub(/%.*/, "")
            addr = tolower($0)
            if (addr ~ /^fe[89ab][0-9a-f]:[0-9a-f:]+$/) print addr
        }' | sort -u)

    found=0
    while IFS= read -r peer; do
        [[ -n $peer ]] || continue
        grep -Fxq -- "$peer" <<< "$local_ips" && continue
        found=1
        cmd=(ip -6 route add "$peer/128" dev "$iface")
        printf '  %q' "${cmd[@]}"
        printf '\n'
        if (( apply )); then
            "${cmd[@]}" || status=1
        fi
    done <<< "$peers"
    (( found )) || echo '  No remote link-local replies.'
done
exit "$status"
