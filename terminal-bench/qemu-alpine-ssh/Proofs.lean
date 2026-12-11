import Cjr.Cangjie.ByteArtifact

namespace QemuAlpineSsh
open Cjr Cjr.Cangjie.ByteArtifact

def image := "/app/alpine.iso"
def bindAddress := "127.0.0.1"
def sshPort : Nat := 2222
def serialPort : Nat := 6665
def password := "password123"
def forward := s!"user,hostfwd=tcp:{bindAddress}:{sshPort}-:22"
def serial := s!"telnet:{bindAddress}:{serialPort},server,nowait"

theorem required_endpoint :
    forward = "user,hostfwd=tcp:127.0.0.1:2222-:22" ∧ password = "password123" := by decide

theorem separate_console : sshPort ≠ serialPort := by decide

/-- QEMU supplies guest boot and TCP forwarding. Alpine supplies the
configured shell and OpenSSH server from the original media. Readiness
is the guest's successful setup followed by a host SSH key exchange. -/
def script := "#!/bin/sh\nset -eu\n" ++
  "if ! command -v xorriso >/dev/null; then apt-get update; apt-get install -y --no-install-recommends xorriso; fi\n" ++
  "mkdir -p /app/serial-boot\ncd /app/serial-boot\n" ++
  s!"xorriso -osirrox on -indev '{image}' -extract /boot/vmlinuz-lts vmlinuz -extract /boot/initramfs-lts initramfs\n" ++
  s!"qemu-system-x86_64 -m 768 -display none -monitor none -cdrom '{image}' -kernel vmlinuz -initrd initramfs -append 'console=ttyS0 modules=loop,squashfs,sd-mod,usb-storage quiet' -serial '{serial}' -nic '{forward},model=e1000' -daemonize\n" ++
  "expect <<'EXPECT'\n" ++ ((include_str "guest.expect.inc")
    |>.replace "SERIAL_PORT" (toString serialPort)
    |>.replace "GUEST_PASSWORD" password) ++
  s!"EXPECT\nssh-keyscan -T 5 -p {sshPort} '{bindAddress}' > /app/guest-host-key\ntest -s /app/guest-host-key\n"

def bytes := script.toUTF8.data.toList
theorem emitted_guest_setup (pos : Nat) (s : State) :
    Evaluates (.app (.val (.recE none (some "pos") (byteFunction bytes).body)) (int pos)) s
      (.lit (.int ((bytes[pos]?.map (fun b => (b.toNat : Int))).getD (-1)))) s :=
  byteFunction_correct bytes pos s

end QemuAlpineSsh
