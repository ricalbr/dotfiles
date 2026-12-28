#!/bin/sh
# Fingerprint reader (06cb:009a) on Void Linux: python-validity + open-fprintd.
#
#   sudo ./setup.sh install       install the driver and start it
#   sudo ./setup.sh enable-sudo   accept a fingerprint for sudo
#   sudo ./setup.sh disable-sudo  undo enable-sudo
#   sudo ./setup.sh uninstall     remove everything installed here
#
# Void's fprintd package stays installed: it provides fprintd-enroll and
# pam_fprintd.so. Only its daemon is overridden, from /usr/local.

set -eu

SRC=$(cd "$(dirname "$0")" && pwd)
PV=/usr/local/lib/python-validity
OF=/usr/local/lib/open-fprintd
SV=/etc/sv/python-validity
DBUS_SERVICE=/usr/local/share/dbus-1/system-services/net.reactivated.Fprint.service
DBUS_CONF=/etc/dbus-1/system.d/open-fprintd.conf
SLEEP_HOOK=/usr/libexec/elogind/system-sleep/50-python-validity
PAM_LINE='auth		sufficient	pam_fprintd.so max-tries=1 timeout=10'

die() { echo "setup: $*" >&2; exit 1; }

reload_dbus() {
    dbus-send --system --type=method_call --print-reply \
        --dest=org.freedesktop.DBus / org.freedesktop.DBus.ReloadConfig >/dev/null
}

stop_daemons() {
    [ -e /var/service/python-validity ] && sv -w 10 stop python-validity || true
    pkill -f "^/usr/bin/python3 $OF/open-fprintd" || true
    pkill -x fprintd || true
}

# Upstream sources, pinned to the reviewed commits
fetch() {
    repo=$1 commit=$2
    owner=$(stat -c %U "$SRC")
    [ -d "$SRC/$repo/.git" ] ||
        sudo -u "$owner" git clone -q "https://github.com/uunicorn/$repo" "$SRC/$repo"
    sudo -u "$owner" git -C "$SRC/$repo" checkout -q "$commit"
    [ -z "$(sudo -u "$owner" git -C "$SRC/$repo" status --porcelain)" ] ||
        die "$SRC/$repo has local changes"
}

do_install() {
    lsusb -d 06cb:009a >/dev/null || die "sensor 06cb:009a not found"
    missing=
    for pkg in git fprintd python3-usb python3-cryptography python3-dbus \
        python3-gobject python3-yaml innoextract; do
        xbps-query "$pkg" >/dev/null 2>&1 || missing="$missing $pkg"
    done
    # shellcheck disable=SC2086
    [ -z "$missing" ] || xbps-install -S $missing
    fetch python-validity a6bbc21dce7b8b3c3cd92378a0b2579a2fb45920
    fetch open-fprintd b7073730bccca36e84484e3fcb4f8253ea038d07
    stop_daemons

    # The Python packages sit next to the scripts that import them, so a
    # Python upgrade does not break them.
    rm -rf "$PV" "$OF"
    mkdir -p "$PV" "$OF" /var/lib/python-validity /etc/python-validity
    cp -r "$SRC/python-validity/validitysensor" "$PV/"
    cp "$SRC/python-validity/dbus_service/dbus-service" \
       "$SRC/python-validity/bin/validity-sensors-firmware" \
       "$SRC/python-validity/scripts/factory-reset.py" "$PV/"
    cp -r "$SRC/open-fprintd/openfprintd" "$OF/"
    cp "$SRC/open-fprintd/dbus_service/open-fprintd" "$OF/"
    chmod 700 /var/lib/python-validity

    # Keep data across reboots (/var/run is a tmpfs)
    sed -i "s|'/var/run/python-validity/'|'/var/lib/python-validity/'|" \
        "$PV/validitysensor/init_data_dir.py"
    # Log to stderr (svlogd): there may be no syslog daemon
    sed -i "s|logging.handlers.SysLogHandler(address='/dev/log')|logging.StreamHandler()|" \
        "$PV/dbus-service"
    grep -q /var/lib/python-validity/ "$PV/validitysensor/init_data_dir.py" || die "data dir patch failed"
    grep -q 'logging.StreamHandler()' "$PV/dbus-service" || die "logging patch failed"
    chown -R root:root "$PV" "$OF"
    chmod -R u=rwX,go=rX "$PV" "$OF"

    mkdir -p "$(dirname "$DBUS_SERVICE")" "$(dirname "$DBUS_CONF")"
    install -m 644 "$SRC/fprint.conf" "$DBUS_CONF"
    cat > "$DBUS_SERVICE" <<END
[D-BUS Service]
Name=net.reactivated.Fprint
Exec=/usr/bin/python3 $OF/open-fprintd
User=root
END
    chmod 644 "$DBUS_SERVICE"
    reload_dbus

    echo "Fetching the sensor firmware from Lenovo"
    /usr/bin/python3 "$PV/validity-sensors-firmware"

    mkdir -p "$SV/log" /var/log/python-validity
    chmod 700 /var/log/python-validity
    cat > "$SV/run" <<END
#!/bin/sh
sv check dbus >/dev/null || exit 1
exec 2>&1
exec /usr/bin/python3 $PV/dbus-service
END
    # The sensor reboots during its first setup; do not hammer it on failures
    printf '#!/bin/sh\nsleep 5\n' > "$SV/finish"
    printf '#!/bin/sh\nexec svlogd -tt /var/log/python-validity\n' > "$SV/log/run"
    chmod 755 "$SV/run" "$SV/finish" "$SV/log/run"
    ln -sfn /run/runit/supervise.python-validity "$SV/supervise"
    ln -sfn /run/runit/supervise.python-validity-log "$SV/log/supervise"

    cat > "$SLEEP_HOOK" <<'END'
#!/bin/sh
# The sensor loses its session during suspend
case "$1" in
    pre)  sv -w 5 stop python-validity ;;
    post) sv start python-validity ;;
esac
exit 0
END
    chmod 755 "$SLEEP_HOOK"

    # Dangling link to a service that does not exist
    if [ -L /var/service/fprintd ] && [ ! -e /var/service/fprintd ]; then
        rm /var/service/fprintd
    fi

    ln -sfn "$SV" /var/service/python-validity
    [ -e "$SV/supervise/ok" ] && sv start python-validity || true

    echo "Waiting for the sensor (first setup can take a minute)"
    n=0
    while [ $n -lt 45 ]; do
        if dbus-send --system --print-reply --dest=net.reactivated.Fprint \
            /net/reactivated/Fprint/Manager \
            net.reactivated.Fprint.Manager.GetDefaultDevice >/dev/null 2>&1; then
            pgrep -f "$OF/open-fprintd" >/dev/null || die "the stock fprintd answered instead of open-fprintd"
            echo "Ready. As your normal user, run: fprintd-enroll && fprintd-verify"
            return
        fi
        n=$((n + 1)); sleep 2
    done
    echo "--- last log lines"; tail -n 30 /var/log/python-validity/current || true
    die "the sensor did not come up"
}

enable_sudo() {
    [ -n "${SUDO_USER:-}" ] || die "run this through sudo"
    fprintd-list "$SUDO_USER" | grep -q '#0' || die "no finger enrolled for $SUDO_USER"
    grep -q pam_fprintd /etc/pam.d/sudo && { echo "Already enabled"; return; }
    cp -p /etc/pam.d/sudo /etc/pam.d/sudo.tmp
    awk -v l="$PAM_LINE" '!d && /^auth/ {print l; d=1} {print}' /etc/pam.d/sudo > /etc/pam.d/sudo.tmp
    grep -q pam_fprintd /etc/pam.d/sudo.tmp || { rm /etc/pam.d/sudo.tmp; die "unexpected /etc/pam.d/sudo, not changed"; }
    mv /etc/pam.d/sudo.tmp /etc/pam.d/sudo
    echo "Enabled. Keep this terminal open and test 'sudo -k; sudo true' in another one."
}

disable_sudo() { sed -i '/pam_fprintd\.so/d' /etc/pam.d/sudo; }

do_uninstall() {
    disable_sudo
    stop_daemons
    rm -f /var/service/python-validity "$SLEEP_HOOK" "$DBUS_SERVICE" "$DBUS_CONF"
    sleep 6
    rm -rf "$SV" "$PV" "$OF" /var/lib/python-validity /var/log/python-validity
    reload_dbus
    echo "Removed. Prints enrolled on the sensor itself are not erased."
}

[ "$(id -u)" -eq 0 ] || die "run as root: sudo $0 ${1:-install}"
case "${1:-}" in
    install) do_install ;;
    enable-sudo) enable_sudo ;;
    disable-sudo) disable_sudo ;;
    uninstall) do_uninstall ;;
    *) sed -n '2,10p' "$0"; exit 1 ;;
esac
