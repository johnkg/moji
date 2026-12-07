#!/usr/bin/env python3
"""Stamps build/web/sw.js with a version and the list of files to keep for offline use.

Run after `flutter build web`:   python3 tool/make_sw.py build/web
The version is a hash of the kept files, so the browser installs a new copy only when something changed.
"""
import hashlib
import json
import os
import re
import sys

SKIP_NAMES = {"sw.js", "flutter_service_worker.js", ".last_build_id"}


def rel_files(root):
    for base, _, names in os.walk(root):
        for name in names:
            path = os.path.join(base, name)
            yield os.path.relpath(path, root).replace(os.sep, "/")


def main(root):
    sw_path = os.path.join(root, "sw.js")
    sw = open(sw_path, encoding="utf-8").read()
    if "__VERSION__" not in sw:
        sys.exit("sw.js is already stamped, or is not the Moji template.")

    common, chromium, other = ["./"], [], []
    for rel in sorted(rel_files(root)):
        name = os.path.basename(rel)
        if name in SKIP_NAMES or rel.endswith((".map", ".symbols")):
            continue
        if rel.startswith("canvaskit/"):
            # Only the two builds a browser may use without special server headers.
            if rel.startswith("canvaskit/chromium/"):
                chromium.append(rel)
            elif rel.startswith("canvaskit/") and rel.count("/") == 1 and name.startswith("canvaskit."):
                other.append(rel)
            continue
        common.append(rel)

    h = hashlib.sha1()
    for rel in common[1:] + chromium + other:
        h.update(rel.encode())
        h.update(open(os.path.join(root, rel), "rb").read())
    version = h.hexdigest()[:12]

    def put(text, marker, items):
        pattern = re.compile(r"/\*%s\*/\[\]/\*END\*/" % marker)
        if not pattern.search(text):
            sys.exit("Marker %s not found in sw.js" % marker)
        return pattern.sub(lambda _: "/*%s*/%s/*END*/" % (marker, json.dumps(items)), text)

    sw = sw.replace("__VERSION__", version)
    sw = put(sw, "FILES", common)
    sw = put(sw, "CHROMIUM", chromium)
    sw = put(sw, "OTHER", other)
    open(sw_path, "w", encoding="utf-8").write(sw)

    size = sum(os.path.getsize(os.path.join(root, r)) for r in common[1:] + chromium)
    print("sw.js: version %s, %d files kept up front (about %.1f MB in Chrome or Edge)" % (version, len(common) - 1 + len(chromium), size / 1e6))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "build/web")
