#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
"""
What the test desktop's dock costs, for `nest mem` and `nest cpu`.

    usage.py mem [LABEL]        memory now: RSS, private (anonymous) memory, PSS, threads
    usage.py cpu SECONDS        CPU use over SECONDS, per thread, of the dock and of the nested KWin

PSS (proportional set size) is the figure to watch: shared libraries are counted
in part, so it is closest to what the dock really adds to the machine. The
anonymous part is its own heap. Both include the test hook's own cost (it
reads a file every 50 ms: about 0.7% of a core).
"""

import os
import re
import subprocess
import sys
import time


def pid_of(pattern):
    out = subprocess.run(["pgrep", "-f", pattern], capture_output=True, text=True).stdout.split()
    return out[0] if out else None


def dock():
    nest = os.environ.get("POWERDOCK_NEST", os.path.expanduser("~/.cache/powerdock-nest"))
    pid = pid_of("^" + re.escape(nest) + "/prefix/bin/powerdock")
    if not pid:
        sys.exit("no dock running in the test desktop")
    return pid


def memory(label):
    pid = dock()
    status = open(f"/proc/{pid}/status").read()

    def field(name):
        return int(re.search(rf"^{name}:\s+(\d+)", status, re.M).group(1))

    pss = int(re.search(r"^Pss:\s+(\d+)", open(f"/proc/{pid}/smaps_rollup").read(), re.M).group(1))
    print(f"{label:30s} RSS {field('VmRSS') / 1024:6.1f} MB   private {field('RssAnon') / 1024:6.1f} MB   "
          f"PSS {pss / 1024:6.1f} MB   threads {field('Threads')}   fds {len(os.listdir(f'/proc/{pid}/fd'))}")


def threads(pid):
    out = {}
    for tid in os.listdir(f"/proc/{pid}/task"):
        try:
            stat = open(f"/proc/{pid}/task/{tid}/stat").read()
        except OSError:
            continue
        name = re.search(r"\((.*)\)", stat).group(1)
        rest = stat.rsplit(")", 1)[1].split()
        out[tid] = (name, int(rest[11]) + int(rest[12]))
    return out


def cpu(seconds):
    pid = dock()
    kwin = pid_of("socket wayland-pdtest")
    before, kbefore = threads(pid), (threads(kwin) if kwin else {})
    time.sleep(seconds)
    after, kafter = threads(pid), (threads(kwin) if kwin else {})
    total = 0.0
    for tid, (name, ticks) in sorted(after.items(), key=lambda kv: -kv[1][1]):
        share = (ticks - before.get(tid, (name, 0))[1]) / seconds
        total += share
        if share >= 0.05:
            print(f"  {name:20s} {share:5.1f}%")
    ktotal = sum(t - kbefore.get(i, (n, 0))[1] for i, (n, t) in kafter.items()) / seconds
    print(f"dock {total:.1f}% of one core over {seconds:g} s (nested KWin {ktotal:.1f}%)")


if len(sys.argv) >= 2 and sys.argv[1] == "mem":
    memory(sys.argv[2] if len(sys.argv) > 2 else "now")
elif len(sys.argv) == 3 and sys.argv[1] == "cpu":
    cpu(float(sys.argv[2]))
else:
    print(__doc__)
