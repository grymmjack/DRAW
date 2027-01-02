#!/usr/bin/env python3
"""
bbs-test.py - a little BBS on this computer, to see your art in a real terminal.

    DEV/bbs-test.py [FOLDER ...]        serve the folder(s) (default: the current one) and open SyncTERM
    DEV/bbs-test.py --no-term FOLDER    only the server; connect any telnet program yourself
    DEV/bbs-test.py --baud 9600 FOLDER  start at that speed (B on the board changes it)

SyncTERM starts with a list of its own (yours is not touched), one line for each kind of screen:

    port 2323  ANSI     .ans .asc .nfo .diz .txt .six        80x25, CP437
    port 2324  UTF-8    .utf8ans .utf8 .txt .six             also a terminal of today: telnet localhost 2324
    port 2325  RIP      .rip                                 EGA 80x25, RIPscrip on
    port 2326  IGS      .ig .igs .ig0                        Atari ST, 40 columns
    port 2327  PETSCII  .seq                                 C=64
    port 2328  IGS 80   .ig .igs .ig1                        Atari ST, 80 columns (medium resolution)
    port 2329  VT52     .vt52 .vt                            Atari ST, 40 columns, 16 colors
    port 2330  VT52 80  .vt52 .vt                            Atari ST, 80 columns, 4 colors
    port 2331  ATASCII  .ata .atascii                        Atari 400 / 800

IGS, VT52 and the UTF-8 line need a SyncTERM of 2027 or later (the 1.10a of September 2026 has neither). Its
builds: https://github.com/RealDeuce/SyncTERM, README; saved as ~/.local/bin/syncterm-dev it is used first.

On the board: a number shows a file, W shows it again each time DRAW exports it, R reads the folder
again, B the speed, Q ends the call. It listens on 127.0.0.1 only: nobody else can call it.
Python 3, nothing to install.
"""
import argparse, os, select, shutil, socket, struct, subprocess, sys, tempfile, threading, time

KINDS = [  # name, endings, what SyncTERM's list entry says
    ("ANSI", (".ans", ".asc", ".nfo", ".diz", ".txt", ".ice", ".cia", ".six"), {"ScreenMode": "80x25"}),
    ("UTF-8", (".utf8ans", ".utf8", ".txt", ".six"), {"ScreenMode": "80x25", "Encoding": "UTF-8"}),
    ("RIP", (".rip",), {"ScreenMode": "EGA80x25", "RIP": "RIPv1", "Graphics": "RIPv1"}),
    ("IGS", (".ig", ".igs", ".ig0"), {"ScreenMode": "AtariST40x25", "Graphics": "IGS (2.21)"}),
    ("PETSCII", (".seq",), {"ScreenMode": "C64"}),
    ("IGS 80", (".ig", ".igs", ".ig1"), {"ScreenMode": "AtariST80x25", "Graphics": "IGS (2.21)"}),
    ("VT52", (".vt52", ".vt"), {"ScreenMode": "AtariST40x25"}),
    ("VT52 80", (".vt52", ".vt"), {"ScreenMode": "AtariST80x25"}),
    ("ATASCII", (".ata", ".atascii"), {"ScreenMode": "Atari"}),
]
SPEEDS = [0, 300, 1200, 2400, 9600, 14400, 28800, 57600]
IAC, DONT, DO, WONT, WILL, SB, SE = 255, 254, 253, 252, 251, 250, 240
ECHO, SGA, BINARY, NAWS = 1, 3, 0, 31


class Hangup(Exception):
    pass


class Call:
    """One caller: telnet off the bytes, keys one at a time, output at a modem's speed."""

    def __init__(self, sock, kind, folders, baud):
        self.s, self.kind, self.folders, self.baud = sock, kind, folders, baud
        self.name, self.ends, _ = kind
        self.keys, self.tail, self.size = bytearray(), b"", None
        self.raw(bytes([IAC, WILL, ECHO, IAC, WILL, SGA, IAC, DO, SGA, IAC, WILL, BINARY, IAC, DO, BINARY, IAC, DO, NAWS]))

    def raw(self, data):
        try:
            self.s.sendall(data)
        except OSError:
            raise Hangup

    def pump(self, wait):
        """Read what came in, for at most wait seconds."""
        if not select.select([self.s], [], [], wait)[0]:
            return
        try:
            data = self.s.recv(4096)
        except OSError:
            data = b""
        if not data:
            raise Hangup
        data, i = self.tail + data, 0
        self.tail = b""
        while i < len(data):
            if data[i] != IAC:
                self.keys.append(data[i])
                i += 1
                continue
            rest = data[i:]
            if len(rest) < 2:
                self.tail = rest
                break
            if rest[1] == IAC:
                self.keys.append(IAC)
                i += 2
            elif rest[1] == SB:
                end = rest.find(bytes([IAC, SE]))
                if end < 0:
                    self.tail = rest
                    break
                if rest[2] == NAWS and end >= 7:
                    self.size = struct.unpack(">HH", rest[3:7])
                i += end + 2
            elif rest[1] in (WILL, WONT, DO, DONT):
                if len(rest) < 3:
                    self.tail = rest
                    break
                i += 3
            else:
                i += 2

    def key(self, wait=None):
        """The next key (b'' after wait seconds without one)."""
        end = None if wait is None else time.time() + wait
        while not self.keys:
            left = 60 if end is None else end - time.time()
            if left <= 0:
                return b""
            self.pump(left)
        k = bytes(self.keys[:1])
        del self.keys[:1]
        return k

    def send(self, data, stoppable=False):
        """data as the modem would: 10 bits a byte. A key stops it: returns False."""
        data = data.replace(b"\xff", b"\xff\xff")
        step = max(1, self.baud // 10 // 50) if self.baud else 65536
        t = time.time()
        for i in range(0, len(data), step):
            self.raw(data[i:i + step])
            if self.baud:
                t += step * 10 / self.baud
                self.pump(max(0, t - time.time()))
            if stoppable and self.keys:
                self.keys.clear()
                return False
        return True

    def say(self, text):
        text = text.replace("\n", "\r\n")
        if self.name == "PETSCII":  # upper / lower case change places there, and CR is the line's end
            text = text.replace("\r\n", "\r").swapcase()
        elif self.name == "ATASCII":  # its line end is 155
            self.raw(text.encode("ascii", "replace").replace(b"\r\n", b"\x9b"))
            return
        self.raw(text.encode("utf-8" if self.name == "UTF-8" else "cp437", "replace"))

    def clear(self):
        if self.name == "PETSCII":
            self.raw(b"\x0e\x93\x05")
        elif self.name == "ATASCII":
            self.raw(b"\x7d")
        elif self.name.startswith(("IGS", "VT52")):  # VT52: the cursor home and the screen empty
            self.raw(b"\x1bE")
        elif self.name == "RIP":  # its own reset, then the text screen
            self.raw(b"\r\n!|*\r\n\x1b[0m\x1b[2J\x1b[H")
        else:
            self.raw(b"\x1b[0m\x1b[2J\x1b[H")

    def files(self):
        out = []
        for folder in self.folders:
            for f in sorted(os.listdir(folder), key=str.lower):
                p = os.path.join(folder, f)
                if f.lower().endswith(self.ends) and os.path.isfile(p):
                    out.append(p)
        return out

    def show(self, path):
        with open(path, "rb") as f:
            data = f.read()
        if path.lower().endswith((".ans", ".asc", ".nfo", ".diz", ".txt", ".ice", ".cia")) and self.name == "ANSI":
            cut = data.rfind(b"\x1aSAUCE00") if b"\x1aSAUCE00" in data else data.rfind(b"\x1aCOMNT")
            if cut < 0:
                cut = data.find(b"\x1a")
            comment = data.find(b"\x1aCOMNT")
            if 0 <= comment < cut or cut < 0 <= comment:
                cut = comment
            if cut >= 0:
                data = data[:cut]
        if b"\r" not in data and self.name not in ("IGS", "IGS 80", "VT52", "VT52 80", "PETSCII", "ATASCII"):
            data = data.replace(b"\n", b"\r\n")
        self.clear()
        self.send(data, stoppable=True)

    def watch(self, path):
        was = None
        while True:
            try:
                st = os.stat(path)
                now = (st.st_mtime_ns, st.st_size)
            except OSError:
                now = was
            if now != was and now[1] > 0:
                time.sleep(0.15)  # (the program that writes it gets done)
                was = now
                self.show(path)
            if self.key(0.3):
                return

    def number(self, first, limit):
        """A file's number: digits up to ENTER, or as soon as it can only be one file."""
        t = first
        self.raw(first)
        while int(t) * 10 <= limit:
            k = self.key()
            if k in (b"\r", b"\n", b"\x9b"):
                break
            if k in (b"\x08", b"\x7f", b"\x14", b"\x7e"):
                return 0
            if k.isdigit():
                t += k
                self.raw(k)
        return int(t)

    def run(self):
        self.pump(0.3)
        last = ""
        while True:
            files = self.files()
            wide = 40 if self.name in ("PETSCII", "IGS", "VT52", "ATASCII") else 80
            self.clear()
            self.say("DRAW TEST BOARD - %s\n" % self.name)
            self.say("%s%s\n\n" % ("SPEED " + (str(self.baud) if self.baud else "FULL"), "" if not self.size else "   YOUR SCREEN %d X %d" % self.size))
            if not files:
                self.say("NO %s FILES HERE YET\n" % " ".join(e for e in self.ends))
            for n, p in enumerate(files[:18], 1):
                size = "%d" % os.path.getsize(p)
                self.say("%2d %s %s\n" % (n, os.path.basename(p)[:wide - 14].ljust(wide - 14), size.rjust(8)))
            if len(files) > 18:
                self.say("... AND %d MORE\n" % (len(files) - 18))
            self.say("\nNUMBER=SHOW W=WATCH R=READ AGAIN\nB=SPEED Q=QUIT%s: " % ("  ENTER=" + os.path.basename(last)[:14] if last else ""))
            k = self.key().upper()
            if k == b"Q":
                return
            if k == b"B":
                self.baud = SPEEDS[(SPEEDS.index(self.baud) + 1) % len(SPEEDS)] if self.baud in SPEEDS else 0
                continue
            watching = k == b"W"
            if watching:
                self.say("\nWATCH WHICH NUMBER? ")
                k = self.key()
            if k.isdigit() and k != b"0":
                n = self.number(k, min(len(files), 18))
                if not 1 <= n <= min(len(files), 18):
                    continue
                last = files[n - 1]
            elif k not in (b"\r", b"\n", b"\x9b") or not last:
                continue
            if watching:
                self.watch(last)
            else:
                self.show(last)
                self.key()


def serve(port, kind, folders, baud):
    srv = socket.socket()
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind(("127.0.0.1", port))
    srv.listen(4)

    def answer(sock):
        try:
            sock.setsockopt(socket.IPPROTO_TCP, socket.TCP_NODELAY, 1)
            Call(sock, kind, folders, baud).run()
        except Hangup:
            pass
        finally:
            sock.close()

    def loop():
        while True:
            threading.Thread(target=answer, args=(srv.accept()[0],), daemon=True).start()
    threading.Thread(target=loop, daemon=True).start()


def main():
    a = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    a.add_argument("folders", nargs="*", default=["."])
    a.add_argument("--port", type=int, default=2323, help="the first of the ports, one a kind")
    a.add_argument("--baud", type=int, default=0, help="0 = full speed")
    a.add_argument("--term", help="this SyncTERM (default: syncterm-dev, else syncterm)")
    a.add_argument("--no-term", action="store_true", help="do not start SyncTERM")
    o = a.parse_args()
    for f in o.folders:
        if not os.path.isdir(f):
            sys.exit("no such folder: " + f)
    entries = []
    for i, kind in enumerate(KINDS):
        try:
            serve(o.port + i, kind, o.folders, o.baud)
        except OSError as e:
            sys.exit("port %d: %s (another bbs-test.py? --port picks others)" % (o.port + i, e.strerror))
        print("  %-8s telnet localhost %d   %s" % (kind[0], o.port + i, " ".join(kind[1])))
        opts = dict({"Address": "127.0.0.1", "Port": o.port + i, "ConnectionType": "Telnet", "AddressFamily": "IPv4"}, **kind[2])
        entries.append("[DRAW %s]\n" % kind[0] + "".join("\t%s=%s\n" % kv for kv in opts.items()))
    term = None if o.no_term else o.term or shutil.which("syncterm-dev") or shutil.which("syncterm")
    try:
        if term:
            with tempfile.TemporaryDirectory(prefix="bbs-test-") as d:
                with open(os.path.join(d, "list.lst"), "w") as f:
                    f.write("\n".join(entries))
                print("SyncTERM opens: pick a line, ENTER. The server ends with it.")
                subprocess.run([term, "-b" + os.path.join(d, "list.lst"), "-n" + os.path.join(d, "syncterm.ini")])
        else:
            if not o.no_term:
                print("SyncTERM is not on this computer (https://syncterm.net): connect another terminal.")
            print("Ctrl+C ends it.")
            while True:
                time.sleep(3600)
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
