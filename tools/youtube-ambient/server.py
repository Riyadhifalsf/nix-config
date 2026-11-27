#!/usr/bin/env python3
"""Local-only color receiver for the YouTube Ambient Desktop prototype."""
from http.server import BaseHTTPRequestHandler, HTTPServer
from pathlib import Path
import json, re

OUT = Path.home() / '.cache/youtube-ambient/color.json'
HEX = re.compile(r'^#[0-9a-fA-F]{6}$')
class Handler(BaseHTTPRequestHandler):
    def do_POST(self):
        if self.path != '/color':
            self.send_error(404); return
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if size > 1024: raise ValueError('payload too large')
            data = json.loads(self.rfile.read(size))
            color = data.get('color', '')
            if not isinstance(color, str) or not HEX.fullmatch(color): raise ValueError('invalid color')
            OUT.parent.mkdir(parents=True, exist_ok=True)
            OUT.write_text(json.dumps({'color': color.lower()}))
            self.send_response(204); self.end_headers()
        except Exception:
            self.send_error(400)
    def log_message(self, *_): pass
HTTPServer(('127.0.0.1', 8765), Handler).serve_forever()
