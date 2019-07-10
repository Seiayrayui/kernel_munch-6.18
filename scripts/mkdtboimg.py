#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0
"""Create an Android DT table image (dtbo.img) from .dtbo files.

Minimal in-tree replacement for the Android mkdtboimg.py tool, which is
not part of this tree: writes a version 0 DT table header followed by
one entry per input blob, with id/rev/custom fields zeroed.
"""
import argparse
import struct
import sys

DT_TABLE_MAGIC = 0xD7B7AB1E
HEADER_SIZE = 32
ENTRY_SIZE = 32


def create(output, page_size, inputs):
    blobs = []
    for path in inputs:
        with open(path, "rb") as f:
            blobs.append(f.read())
    if not blobs:
        sys.exit("mkdtboimg: no input .dtbo files")
    offset = HEADER_SIZE + ENTRY_SIZE * len(blobs)
    entries = b""
    for blob in blobs:
        entries += struct.pack(">8I", len(blob), offset, 0, 0, 0, 0, 0, 0)
        offset += len(blob)
    header = struct.pack(">8I", DT_TABLE_MAGIC, offset, HEADER_SIZE,
                         ENTRY_SIZE, len(blobs), HEADER_SIZE,
                         page_size, 0)
    with open(output, "wb") as f:
        f.write(header)
        f.write(entries)
        for blob in blobs:
            f.write(blob)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    p = sub.add_parser("create", help="create a DT table image")
    p.add_argument("output")
    p.add_argument("--page_size", type=int, default=4096)
    p.add_argument("inputs", nargs="+")
    args = parser.parse_args()
    create(args.output, args.page_size, args.inputs)


if __name__ == "__main__":
    main()
