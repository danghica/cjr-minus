set timeout 150
spawn telnet 127.0.0.1 SERIAL_PORT
expect {
    -exact "localhost login: " {}
    timeout { exit 1 }
    eof { exit 1 }
}
send -- "root\r"
expect -exact "# "
send -- "stty -echo\r"
expect -exact "# "
set command {ip link set eth0 up && ip addr add 10.0.2.15/24 dev eth0 && ip route replace default via 10.0.2.2 && apk --repositories-file /dev/null -X /media/cdrom/apks add openssh && printf '%s\n' 'root:GUEST_PASSWORD' | chpasswd && ssh-keygen -A && /usr/sbin/sshd -o PermitRootLogin=yes -o PasswordAuthentication=yes && printf 'CJR_%s\n' SSH_READY}
send -- "$command\r"
expect {
    -exact "CJR_SSH_READY" { exit 0 }
    timeout { exit 1 }
    eof { exit 1 }
}
