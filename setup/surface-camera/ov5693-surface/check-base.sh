#!/bin/sh
# Refuse to build when the kernel's stock ov5693.c is not the one the patches
# were made against (linux-surface 7.3.10). srcversion is a hash of ov5693.c
# only. DKMS moves the stock module into original_module/ on install, so look
# there too. On failure: rebase the patches, see README.md.
expected=0A658B07380E05D9C049749
stock=$(ls /usr/lib/modules/"$1"/kernel/drivers/media/i2c/ov5693.ko* /var/lib/dkms/ov5693-surface/original_module/"$1"/*/ov5693.ko* 2>/dev/null | grep -v '\.origin$' | head -n1)
[ -n "$stock" ] || { echo "ov5693-surface: stock ov5693 not found for $1" >&2; exit 1; }
actual=$(modinfo -F srcversion "$stock")
if [ "$actual" != "$expected" ]; then
	echo "ov5693-surface: stock ov5693.c changed in $1 (srcversion $actual, expected $expected)." >&2
	echo "ov5693-surface: refusing to build; rebase the patches before using this kernel's front camera." >&2
	echo "ov5693-surface: see /usr/src/ov5693-surface-1/README.md" >&2
	exit 1
fi
