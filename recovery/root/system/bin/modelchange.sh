#!/system/bin/sh
# Replace the build-time model/product names with those of the installed ROM.
#
# Set only what differs, and only once: every resetprop of a ro.* property uses up
# space in its 128 KB property area that is never given back, and setting
# ro.debuggable again makes init restart adbd.

rom=/cache/runtime.prop

i=0
while [ ! -f $rom ] && [ $i -lt 11 ]; do
    i=$((i + 1))
    sleep 1
done
[ -f $rom ] || exit 0

rom_prop() {
    sed -n "s/^$1=//p" $rom | tail -n 1
}

set_prop() {
    if [ -n "$2" ] && [ "$(getprop $1)" != "$2" ]; then
        resetprop $1 "$2"
    fi
}

name="$(rom_prop ro.vendor.oplus.market.name)"
for part in system vendor odm product system_ext; do
    set_prop ro.product.$part.model "$name"
done
set_prop ro.build.product "$(rom_prop ro.build.product)"
set_prop ro.commonsoft.ota "$(rom_prop ro.commonsoft.ota)"
