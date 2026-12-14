#!/bin/sh
set -eu
export DEBIAN_FRONTEND=noninteractive
mkdir -p /etc/mailman3 /var/lib/mailman3
chown list:list /var/lib/mailman3
cat > /etc/mailman3/mailman.cfg <<'CONF'
[mailman]
layout: localdelivery
site_owner: root@LOCAL_DOMAIN

[paths.localdelivery]
var_dir: /var/lib/mailman3
bin_dir: /usr/lib/mailman3/bin

[mta]
incoming: mailman.mta.postfix.LMTP
outgoing: mailman.mta.deliver.deliver
lmtp_host: 127.0.0.1
lmtp_port: 8024
smtp_host: 127.0.0.1
smtp_port: 25

CONF

postconf -e 'myhostname = mx.LOCAL_DOMAIN'
postconf -e 'mydomain = LOCAL_DOMAIN'
postconf -e 'mydestination = $myhostname, localhost, LOCAL_DOMAIN'
postconf -e 'inet_interfaces = loopback-only'
postconf -e 'mynetworks = 127.0.0.0/8 [::1]/128'
postconf -e 'recipient_delimiter = +'
postconf -e 'owner_request_special = no'
postconf -e 'transport_maps = hash:/var/lib/mailman3/data/postfix_lmtp'
postconf -e 'local_recipient_maps = proxy:unix:passwd.byname $alias_maps hash:/var/lib/mailman3/data/postfix_lmtp'
postconf -e 'home_mailbox ='
postconf -e 'mail_spool_directory = /var/mail'
postconf -e 'default_transport = error:local benchmark delivery only'
postconf -e 'relay_transport = error:local benchmark delivery only'
mailman() { runuser -u list -- /usr/bin/mailman -C /etc/mailman3/mailman.cfg "$@"; }
mailman create -o root@LOCAL_DOMAIN READING_ADDRESS
cat > /app/reading_group_policy.py <<'PY'
from mailman.interfaces.mailinglist import SubscriptionPolicy

def configure(mlist):
    mlist.subscription_policy = SubscriptionPolicy.confirm
    if hasattr(mlist, "unsubscription_policy"):
        mlist.unsubscription_policy = SubscriptionPolicy.confirm
PY
export PYTHONPATH=/app
mailman shell -l READING_ADDRESS --run reading_group_policy.configure
mailman aliases
mailman start
postfix start
