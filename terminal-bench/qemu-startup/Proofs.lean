import Cjr.Cangjie.ByteArtifact

namespace QemuStartup
open Cjr Cjr.Cangjie.ByteArtifact

def image := "/app/alpine.iso"
def host := "127.0.0.1"
def port : Nat := 6665
def serial := s!"telnet:{host}:{port},server,nowait"
def prompt := "localhost login: "

theorem endpoint_matches : serial = "telnet:127.0.0.1:6665,server,nowait" := by decide
theorem input_and_prompt : image = "/app/alpine.iso" ∧ prompt = "localhost login: " := by decide

/-- QEMU provides the serial transport and Alpine supplies ttyS0's login.
The setup completes after seeing the actual login prompt, without logging in. -/
def script := "#!/bin/sh\nset -eu\n" ++
  "apt-get update\napt-get install -y --no-install-recommends xorriso\n" ++
  "mkdir -p /app/serial-boot\ncd /app/serial-boot\n" ++
  s!"xorriso -osirrox on -indev '{image}' -extract /boot/vmlinuz-lts vmlinuz -extract /boot/initramfs-lts initramfs\n" ++
  s!"qemu-system-x86_64 -m 768 -display none -monitor none -cdrom '{image}' -kernel vmlinuz -initrd initramfs -append 'console=ttyS0 modules=loop,squashfs,sd-mod,usb-storage quiet' -serial '{serial}' -daemonize\n" ++
  s!"export READY_PROMPT='{prompt}'\n" ++
  "expect <<'EXPECT'\nset timeout 150\nspawn telnet 127.0.0.1 6665\nexpect {\n" ++
  "  -exact $env(READY_PROMPT) { exit 0 }\n  eof { exit 1 }\n  timeout { exit 1 }\n}\nEXPECT\n"

def bytes := script.toUTF8.data.toList
theorem emitted_boot (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end QemuStartup
