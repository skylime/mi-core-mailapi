#!/bin/bash

_dataset() {
    local name=${1}
    local mountpoint=${2}

    zfs create "${DDS}/${name}" || true
    if ! zfs get -o value -H mountpoint "${DDS}/${name}" | grep -q "^${mountpoint}$"; then
        zfs set mountpoint="${mountpoint}" "${DDS}/${name}"
    fi
}

if DDS=$(/opt/core/bin/dds); then
		_dataset redis    /var/db/redis
		_dataset limeade3 /var/db/limeade3

		znapzendzetup create --recursive --tsformat='%Y-%m-%d-%H%M%S' --donotask \
			SRC '7day=>1hour,30day=>1day,1year=>1week,10year=>1month' ${DDS}
		/usr/sbin/svcadm enable svc:/pkgsrc/znapzend:default
else
		mkdir -p /var/db/redis /var/db/limeade3
fi

chown redis    /var/db/redis
chown limeade3 /var/db/limeade3
