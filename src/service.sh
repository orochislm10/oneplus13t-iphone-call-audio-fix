#!/system/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 orochislm10
# If the audio HAL started before our mounts were visible, restart it once.
MODDIR=${0%/*}
[ -f $MODDIR/.mounted ] || exit 0
rm -f $MODDIR/.mounted
until [ "$(getprop sys.boot_completed)" = 1 ]; do sleep 2; done
H=$(pidof audiohalservice.qti)
[ -n "$H" ] && ! grep -q OPLUS_HFP_SUPPORT /proc/$H/root/odm/etc/resourcemanager.xml && setprop ctl.restart vendor.audio-hal-aidl && echo "hal restarted" >> $MODDIR/last.log
