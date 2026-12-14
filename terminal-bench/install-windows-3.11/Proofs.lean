import Cjr.Cangjie.ByteArtifact

namespace InstallWindows311
open Cjr Cjr.Cangjie.ByteArtifact

def guestImage := "/app/isos/win311.img"
def monitorPath := "/tmp/qemu-monitor.sock"
def vncDisplay : Nat := 1
def webPort : Nat := 80
def baseWritesAllowed (snapshot : Bool) := !snapshot

theorem protected_base : baseWritesAllowed true = false := rfl

theorem vm_interfaces :
    5900 + vncDisplay = 5901 ∧ webPort = 80 ∧ monitorPath = "/tmp/qemu-monitor.sock" := by decide

/-- QEMU supplies the raw disk snapshot, keyboard and VNC interfaces.
Desktop readiness is recognized from the Program Manager display. Nginx
and Websockify supply the browser-facing VNC connection. -/
def script := "#!/bin/sh\nset -eu\ncd /app\n" ++
  s!"qemu-system-i386 -machine pc-i440fx-5.2,accel=tcg -cpu pentium -m 32 -vga cirrus -display none -nic user,model=ne2k_pci,restrict=on -drive file={guestImage},format=raw,snapshot=on -vnc 127.0.0.1:{vncDisplay} -monitor unix:{monitorPath},server,nowait -daemonize\n" ++
  "websockify --web /usr/share/novnc 127.0.0.1:8080 127.0.0.1:5901 > /app/websockify.log 2>&1 &\n" ++
  "cat > /etc/nginx/sites-enabled/default <<'CJR_NGINX'\n" ++
  "server { listen " ++ toString webPort ++ ";\n" ++
  "    location = / { return 302 /vnc.html?autoconnect=true; }\n" ++
  "    location / { proxy_pass http://127.0.0.1:8080; proxy_http_version 1.1; proxy_set_header Upgrade $http_upgrade; proxy_set_header Connection Upgrade; }\n}\nCJR_NGINX\n" ++
  "nginx -t\nnginx\n" ++
  ("monitor() { printf '%s\\n' \"$1\" | socat -T 2 - \"UNIX-CONNECT:" ++ monitorPath ++ "\" >/dev/null; }\n") ++
  "cat > /tmp/cjr-win-ready.py <<'CJR_GUI'\n" ++
  (include_str "desktop.py.inc") ++ "CJR_GUI\n" ++
  "dispatched=0\ndialog_closed=0\nfor attempt in $(seq 1 35); do\n" ++
  "    monitor 'screendump /tmp/desktop.ppm'\n" ++
  "    text=$(tesseract /tmp/desktop.ppm stdout 2>/dev/null || true)\n" ++
  "    if printf '%s' \"$text\" | grep -iq 'Program Manager' || python3 /tmp/cjr-win-ready.py; then exit 0; fi\n" ++
  "    if [ \"$dispatched\" = 0 ] && printf '%s' \"$text\" | grep -qi 'C:.*>'; then\n" ++
  "        for key in w i n ret; do monitor \"sendkey $key\"; done\n        dispatched=1\n    fi\n" ++
  "    if [ \"$dialog_closed\" = 0 ] && [ \"$attempt\" -gt 5 ] && sed -n '2p' /tmp/desktop.ppm | grep -q '^1024 768$'; then\n" ++
  "        monitor 'sendkey ret'\n        dialog_closed=1\n    fi\n" ++
  "    sleep 2\ndone\ncp /tmp/desktop.ppm /logs/verifier/desktop.ppm 2>/dev/null || true\necho 'Program Manager did not appear' >&2\nexit 1\n"

def bytes := script.toUTF8.data.toList
theorem emitted_vm (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end InstallWindows311
