#!/usr/bin/env python3
"""Decode a draw.io <diagram> element's content to raw mxGraph XML.

draw.io compresses each <diagram> element's inner text by default
(URL-encode -> raw deflate -> base64). This reads that text from stdin
and prints the decompressed mxGraphModel XML. If the input is already
plain XML (compression turned off at export time), it's printed as-is.
"""
import sys
import base64
import zlib
import urllib.parse

data = sys.stdin.read().strip()

if data.lstrip().startswith("<"):
    # Already plain XML - nothing to decode.
    print(data)
    sys.exit(0)

try:
    raw = base64.b64decode(data)
    xml = zlib.decompress(raw, -15).decode("utf-8")
    xml = urllib.parse.unquote(xml)
    print(xml)
except Exception as e:
    print(f"Could not decode as compressed draw.io content: {e}", file=sys.stderr)
    print(data)
    sys.exit(1)
