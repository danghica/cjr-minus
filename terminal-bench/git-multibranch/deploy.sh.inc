#!/bin/bash
set -euo pipefail
id git >/dev/null 2>&1 || useradd -m -s /usr/bin/git-shell git
install -d /git /run/sshd
install -d -o git -g git /git/project /srv/branches
runuser -u git -- git init --bare --initial-branch=main /git/project
cat > /git/project/hooks/post-receive <<'HOOK'
#!/bin/bash
set -euo pipefail
deploy() (
    branch=$1
    exec 9>"/srv/branches/$branch.lock"
    flock -x 9
    revision=$(git rev-parse --verify "refs/heads/$branch^{tree}") || exit 0
    snapshot=$(mktemp -d "/srv/branches/$branch.XXXXXX")
    link="$snapshot.link"
    trap 'rm -f "$link"; rm -rf "$snapshot"' EXIT
    git archive "$revision" | tar -xf - -C "$snapshot"
    chmod 755 "$snapshot"
    ln -s "$snapshot" "$link"
    mv -Tf "$link" "/srv/branches/$branch"
    trap - EXIT
)
while read -r old new ref; do
    case "$ref" in
        refs/heads/main) deploy main ;;
        refs/heads/dev) deploy dev ;;
    esac
done
HOOK
chmod 755 /git/project/hooks/post-receive
rm -f /etc/nginx/sites-enabled/default
cat > /etc/nginx/conf.d/branches.conf <<'NGINX'
server {
    listen 127.0.0.1:8443 ssl;
    server_name localhost;
    ssl_certificate /etc/ssl/certs/nginx-selfsigned.crt;
    ssl_certificate_key /etc/ssl/private/nginx-selfsigned.key;
    location /dev/ {
        alias /srv/branches/dev/;
        disable_symlinks on from=/srv/branches/dev;
    }
    location / {
        root /srv/branches/main;
        disable_symlinks on from=/srv/branches/main;
    }
}
NGINX
nginx -t
nginx
printf '%s\n' 'git:password' | chpasswd
/usr/sbin/sshd -o ListenAddress=127.0.0.1 -o PasswordAuthentication=yes
