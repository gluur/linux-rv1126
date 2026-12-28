#!/usr/bin/env python3
"""check-drivers.py <device tree, compiled> <vmlinux>: lists the parts of the device tree that are on and have no driver in this kernel."""
import struct
import sys

tree, kernel = (open(f, "rb").read() for f in sys.argv[1:3])
magic, _, at, names = struct.unpack(">4I", tree[:16])
assert magic == 0xD00DFEED, "not a device tree"
path, off, found, nodes = [], [], {}, []
while True:
    (kind,) = struct.unpack(">I", tree[at : at + 4])
    at += 4
    if kind == 1:
        end = tree.index(b"\0", at)
        path.append(tree[at:end].decode())
        nodes.append({})
        at = (end + 4) & ~3
    elif kind == 2:
        node, name = nodes.pop(), "/".join(path)
        if "compatible" in node and node.get("status", b"okay\0") in (b"okay\0", b"ok\0"):
            found[name] = node["compatible"].rstrip(b"\0").split(b"\0")
        if node.get("status", b"okay\0") not in (b"okay\0", b"ok\0"):
            off.append(name)
        path.pop()
    elif kind == 3:
        length, name = struct.unpack(">2I", tree[at : at + 8])
        begin = names + name
        nodes[-1][tree[begin : tree.index(b"\0", begin)].decode()] = tree[at + 8 : at + 8 + length]
        at = (at + 8 + length + 3) & ~3
    elif kind == 9:
        break
missing = 0
for name, kinds in sorted(found.items()):
    # A part inside one that is off is off too.
    if any(name.startswith(o + "/") for o in off):
        continue
    # A table of drivers holds these names in fields of 128 bytes, so zeros follow.
    if not any(k + b"\0\0" in kernel for k in kinds):
        missing += 1
        print("no driver:", name, b", ".join(kinds).decode())
print(len(found), "parts are on,", missing, "without a driver of their own")
