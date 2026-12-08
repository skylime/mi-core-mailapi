#!/bin/bash
# Make django app production ready

# Configure settings.py
# _insertreplace FILE KEY VALUE
_insertreplace() {
        local file="${1}"; shift
        local key="${1}"; shift
        local value="${*}"
        if [[ "${value}" != "True"  && \
                  "${value}" != "False" && \
                  "${value:0:1}" != "[" ]]; then
                value="\"${value}\""
        fi
        if grep -q "${key}" ${file}; then
                gsed -i "s|^${key} \+=.*|${key} = ${value}|g" ${file}
        else
                echo "${key} = ${value}" >> ${file}
        fi
}

LIMEADE_SETTINGS='/opt/limeade3/limeade3/settings.py'
SECRET_KEY=$(< /dev/urandom tr -dc _A-Z-a-z-0-9 | head -c${1:-100})

_insertreplace ${LIMEADE_SETTINGS} SECRET_KEY "${SECRET_KEY}"
_insertreplace ${LIMEADE_SETTINGS} DEBUG "False"
_insertreplace ${LIMEADE_SETTINGS} TEMPLATE_DEBUG "False"
_insertreplace ${LIMEADE_SETTINGS} ALLOWED_HOSTS "[ '$(hostname)', '127.0.0.1', '::1' ]"

# Overwrite database settings
cat >> ${LIMEADE_SETTINGS} << EOF
DATABASES = {
        "default": {
                "ENGINE": "django.db.backends.sqlite3",
                "NAME": "/var/db/limeade3/db.sqlite3",
        }
}
EOF

# Run migration
cd /opt/limeade3 && /opt/limeade3/manage.py migrate --noinput

# Fix permissions
chown -R limeade3:limeade3 /opt/limeade3 /var/db/limeade3

svcadm enable svc:/network/gunicorn:limeade
