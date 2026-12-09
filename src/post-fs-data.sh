#!/system/bin/sh
# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 orochislm10
# Bind-mount newer HFP audio files over /odm. Only if originals are exactly 16.0.2.400's.
MODDIR=${0%/*}; F=$MODDIR/files; LOG=$MODDIR/last.log
exec >$LOG 2>&1
date
[ "$(getprop ro.product.model)" = PKX110 ] || { echo "not PKX110, skip"; exit 0; }
chk() { [ "$(md5sum "$1" | cut -d' ' -f1)" = "$2" ] || { echo "original changed: $1, skip all"; exit 0; }; }
chk /odm/etc/resourcemanager.xml 8433d4155def279e1bff8fa32a49b21f
chk /odm/etc/usecaseKvManager.xml dd7a5f352bc429635bb012d594682fb9
chk /odm/etc/mixer_paths.xml 29f3aa529667d3e5db02bf5229147a98
chk /odm/etc/acdbdata/acdb_cal.acdb a0262e8fbd9451ad1f5bcb7b799cd24a
m() { chcon u:object_r:vendor_configs_file:s0 "$F/$1" && mount -o bind "$F/$1" "$2" && echo "mounted $2"; }
m resourcemanager.xml /odm/etc/resourcemanager.xml
m usecaseKvManager.xml /odm/etc/usecaseKvManager.xml
m mixer_paths.xml /odm/etc/mixer_paths.xml
m acdb_cal.acdb /odm/etc/acdbdata/acdb_cal.acdb
touch $MODDIR/.mounted
