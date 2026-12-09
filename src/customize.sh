# SPDX-License-Identifier: Apache-2.0
# Copyright 2026 orochislm10
[ "$(getprop ro.product.model)" = PKX110 ] || abort "Only for OnePlus 13T (PKX110)"
set_perm_recursive $MODPATH 0 0 0755 0644
set_perm $MODPATH/post-fs-data.sh 0 0 0755
set_perm $MODPATH/service.sh 0 0 0755
