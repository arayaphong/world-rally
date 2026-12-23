#!/usr/bin/env python3
"""Serve the browser game on this computer, optionally building it first."""

import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import os
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
ZIP = ROOT / "game/World_Rally_Fever_-_Born_on_the_Road_1996.zip"
ASSETS = ROOT / "build/native-assets"
SITE = ROOT / "build/web"
# The same limits as the private page host: own files only, no eval, blob workers allowed.
STRICT = ("default-src 'none'; script-src 'self' blob: 'wasm-unsafe-eval'; style-src 'self' 'unsafe-inline'; "
          "connect-src 'self'; img-src 'self' data: blob:; worker-src 'self' blob:")


class Handler(SimpleHTTPRequestHandler):
    strict = False
    extensions_map = SimpleHTTPRequestHandler.extensions_map | {".wasm": "application/wasm", ".js": "text/javascript"}

    def end_headers(self):
        self.send_header("Cache-Control", "no-cache")
        if self.strict:
            self.send_header("Content-Security-Policy", STRICT)
        super().end_headers()

    def log_message(self, *args):
        pass


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build", action="store_true", help="build build/web before serving")
    parser.add_argument("--port", type=int, default=8080)
    parser.add_argument("--strict", action="store_true", help="send the content security policy used by the tests")
    args = parser.parse_args()
    if args.build:
        if not (ASSETS / "assets").is_dir():
            if not ZIP.is_file():
                raise SystemExit(f"Game ZIP not found: {ZIP}")
            subprocess.run([sys.executable, "-B", ROOT / "scripts/prepare_native_resources.py", ZIP, ASSETS], check=True)
        subprocess.run(["bash", ROOT / "scripts/build_web.sh", ASSETS, SITE], check=True)
    if not (SITE / "rally.wasm").is_file():
        raise SystemExit("Web build not found. Run ./run_web.py --build first.")
    Handler.strict = args.strict
    server = ThreadingHTTPServer(("127.0.0.1", args.port), partial(Handler, directory=os.fspath(SITE)))
    print(f"http://localhost:{server.server_port}", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
