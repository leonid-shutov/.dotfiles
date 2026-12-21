#!/usr/bin/env bash
#
# ov5693: is a format set while the sensor is still runtime-PM active applied
# on the next stream-on?
#
# Each trial streams 2592x1944 for DUR seconds, stops, waits GAP seconds, sets
# 1296x972 and streams again, reading the sensor's output-size registers
# (0x3808/0x380a) over I2C while it streams. With the default autosuspend the
# sensor is still active at the second stream-on only now and then, after a
# first stream shorter than 1 s; power/control=on keeps it powered, which makes
# the case deterministic. GAP 2.5 lets it suspend, so resume reprograms the
# mode (control).
#
# Builds two modules for the running kernel from this folder: stock
# (ov5693.c.v7.3.10 + 0001, what linux-surface ships, checked against
# check-base.sh) and stock + 0004 only, then runs the trials with each.
# Afterwards the installed module is loaded again. Stops WirePlumber, which
# holds the camera, for about two minutes: audio devices vanish meanwhile.
# Run as your user; it asks for sudo once. The log goes to
# ~/.cache/ov5693-repro-0004.log.

set -euo pipefail

dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log=${XDG_CACHE_HOME:-$HOME/.cache}/ov5693-repro-0004.log
mkdir -p "$(dirname "$log")"
exec > >(tee "$log") 2>&1

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

build() {
    local out=$work/$1 p
    shift
    mkdir -p "$out"
    cp "$dir/ov5693.c.v7.3.10" "$out/ov5693.c"
    echo 'obj-m += ov5693.o' > "$out/Makefile"
    for p; do
        patch -s --no-backup-if-mismatch -p4 -d "$out" < "$(echo "$dir/$p"-*.patch)"
    done
    make -s -C "/usr/lib/modules/$(uname -r)/build" M="$out" modules >/dev/null
}

"$dir/check-base.sh" "$(uname -r)"
build stock 0001
build fixed 0001 0004
stock=$work/stock/ov5693.ko
fixed=$work/fixed/ov5693.ko
expected=$(sed -n 's/^expected=//p' "$dir/check-base.sh")
if [[ $(modinfo -F srcversion "$stock") != "$expected" ]]; then
    echo "the stock build does not match the kernel's stock module"
    exit 1
fi

sudo -v

stream_pid=

# The sensor module is held while bound to the IPU6 ISYS, so ISYS goes first.
load() {
    sudo rmmod intel_ipu6_isys
    sudo rmmod ov5693
    if [[ $1 == installed ]]; then sudo modprobe ov5693; else sudo insmod "$1"; fi
    sudo modprobe intel_ipu6_isys
}

restore() {
    set +e
    echo "== restore"
    [[ -n $stream_pid ]] && pkill -INT -f -- "v4l2-ctl -d $video --stream-mmap" && sleep 1
    [[ -n ${pm:-} ]] && echo auto | sudo tee "${pm%runtime_status}control" >/dev/null
    load installed
    sleep 3
    echo "loaded srcversion: $(cat /sys/module/ov5693/srcversion 2>/dev/null)"
    systemctl --user start wireplumber.service
    rm -rf "$work"
}
trap restore EXIT

# Only WirePlumber holds the camera (libcamera runs inside it). PipeWire keeps
# running, so audio clients stay connected instead of falling back to ALSA.
systemctl --user stop wireplumber.service

find_media() {
    local m
    media=
    for _ in {1..100}; do
        for m in /dev/media*; do
            media-ctl -d "$m" -p 2>/dev/null | grep -q '^- entity [0-9]*: ov5693 ' && media=$m && return
        done
        sleep 0.1
    done
    echo "no media device with ov5693"
    exit 1
}

graph() {
    local p
    p=$(media-ctl -d "$media" -p)
    sensor=$(sed -n 's/^- entity [0-9]*: \(ov5693 [0-9]*-[0-9a-f]*\) .*/\1/p' <<<"$p")
    csi=$(awk -v s="$sensor" 'index($0, ": " s " (") { f = 1 } f && /->/ { match($0, /"[^"]+"/); print substr($0, RSTART + 1, RLENGTH - 2); exit }' <<<"$p")
    cap=$(awk -v s="$csi" 'index($0, ": " s " (") { f = 1 } f && /->/ { match($0, /"[^"]+"/); print substr($0, RSTART + 1, RLENGTH - 2); exit }' <<<"$p")
    # libcamera normally enables this link; it is off after ISYS loads.
    media-ctl -d "$media" -l "\"$csi\":1 -> \"$cap\":0[1]"
    video=$(media-ctl -d "$media" -e "$cap")
    bus=${sensor#ov5693 }; bus=${bus%-*}
    addr=$(printf '0x%x' "$((16#${sensor##*-}))")
    pm=$(echo /sys/bus/i2c/drivers/ov5693/i2c-*/power/runtime_status)
}

configure() {
    media-ctl -d "$media" -V "\"$sensor\":0 [fmt:SBGGR10_1X10/$1x$2]"
    media-ctl -d "$media" -V "\"$csi\":0 [fmt:SBGGR10_1X10/$1x$2]"
    v4l2-ctl -d "$video" --set-fmt-video="width=$1,height=$2,pixelformat=BG10"
}

# Streams in the background; frames may never arrive, timeout ends it.
stream() {
    timeout -s INT "$1" v4l2-ctl -d "$video" --stream-mmap --stream-count=20 --stream-to=/dev/null 2>&1 \
        | grep -v '^[<>]*$' | sed 's/^/    v4l2-ctl: /' &
    stream_pid=$!
}

regs() {
    local b
    b=($(sudo i2ctransfer -f -y "$bus" w2@"$addr" 0x38 0x08 r4)) || { echo "i2c-read-failed"; return; }
    echo "$(( b[0] << 8 | b[1] ))x$(( b[2] << 8 | b[3] ))"
}

trial() {
    local dur=$1 gap=$2 first second state
    configure 2592 1944
    stream "$dur"
    sleep 0.15
    first=$(regs)
    wait "$stream_pid" || echo "    capture ended with status $? (timeout stopped it: no frames)"
    sleep "$gap"
    state=$(cat "$pm")
    configure 1296 972
    stream 1.5
    sleep 0.4
    second=$(regs)
    wait "$stream_pid" || echo "    capture ended with status $? (timeout stopped it: no frames)"
    stream_pid=
    local verdict=OK
    [[ $second == 1296x972 ]] || verdict=BUG
    printf '  dur %-4s gap %-4s first stream %-9s | sensor %-9s at 2nd stream-on, sensor outputs %-9s (want 1296x972) %s\n' \
        "$dur" "$gap" "$first" "$state" "$second" "$verdict"
    sleep 2.5
}

run() {
    echo "== $1: $(modinfo -F srcversion "$2")"
    load "$2"
    find_media
    graph
    echo "  $sensor -> $csi -> $video, i2c-$bus $addr"
    sleep 2.5
    local ctl=${pm%runtime_status}control
    echo "  power/control=on: the sensor stays powered between streams"
    echo on | sudo tee "$ctl" >/dev/null
    trial 0.4 0
    trial 1.5 0
    echo auto | sudo tee "$ctl" >/dev/null
    echo "  power/control=auto: short first streams, the sensor may stay active"
    for _ in {1..6}; do
        trial 0.3 0
    done
    echo "  control: the sensor suspends before the second stream"
    trial 0.4 2.5
}

run stock "$stock"
run "stock+0004" "$fixed"
