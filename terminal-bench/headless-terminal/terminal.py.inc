import contextlib
import os
import pty
import signal
import threading
import time
import weakref

from base_terminal import BaseTerminal


def drain(master: int) -> None:
    try:
        while os.read(master, 8192):
            pass
    except OSError:
        # Linux reports EIO at the PTY master when the slave closes.
        pass


def close_terminal(pid: int, master: int) -> None:
    with contextlib.suppress(OSError):
        os.close(master)
    with contextlib.suppress(ProcessLookupError):
        os.killpg(pid, signal.SIGHUP)
    with contextlib.suppress(ChildProcessError):
        os.waitpid(pid, os.WNOHANG)


class HeadlessTerminal(BaseTerminal):
    def __init__(self) -> None:
        pid, self._master = pty.fork()
        if pid == 0:
            os.environ.setdefault("TERM", "xterm")
            os.execl("/bin/bash", "bash", "-i")
        self._close = weakref.finalize(self, close_terminal, pid, self._master)
        threading.Thread(target=drain, args=(self._master,), daemon=True).start()

    def send_keystrokes(self, keystrokes: str, wait_sec: float = 0.0) -> None:
        remaining = memoryview(keystrokes.encode("utf-8"))
        while remaining:
            remaining = remaining[os.write(self._master, remaining):]
        if wait_sec:
            time.sleep(wait_sec)

    def close(self) -> None:
        self._close()
