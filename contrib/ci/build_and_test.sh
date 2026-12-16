#!/bin/sh
set -e
export LC_ALL=C.UTF-8
mkdir -p build && cd build
rm * -rf
meson .. \
    -Dvapi=true \
    -Dprint_profiles=false \
    -Dargyllcms_sensor=false \
    -Dsane=true \
    -Dlibcolordcompat=true $@
ninja -v || bash

# the daemon dlopens its sensor drivers from LIBDIR
ninja install
ldconfig
cp "/usr/local/share/dbus-1/system.d/org.freedesktop.ColorManager.conf" "/etc/dbus-1/system.d/"
rm -f "/usr/local/share/dbus-1/system-services/org.freedesktop.ColorManager.service"

pkill -x dbus-daemon 2>/dev/null || true
mkdir -p "/run/dbus"
rm -f "/run/dbus/pid"
dbus-daemon --system --fork
/usr/local/libexec/colord --create-dummy-sensor &
COLORD_PID=$!
sleep 5
ninja test -v || { kill "$COLORD_PID"; exit 1; }
kill "$COLORD_PID"
cd ..
