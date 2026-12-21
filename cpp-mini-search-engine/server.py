#!/usr/bin/env python3
"""Local HTTP server for the C++ Mini Search Engine web UI."""

from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
import json
import os
from pathlib import Path
import subprocess
from urllib.parse import parse_qs, urlparse

BASE_DIR = Path(__file__).resolve().parent
FRONTEND_DIR = BASE_DIR / "frontend"
DOCS_DIR = (BASE_DIR / "docs").resolve()
SEARCH_BIN = BASE_DIR / "search"


class SearchHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=str(FRONTEND_DIR), **kwargs)

    def _send_json(self, status: int, payload: bytes) -> None:
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(payload)

    def do_GET(self) -> None:
        parsed = urlparse(self.path)

        if parsed.path == "/api/search":
            params = parse_qs(parsed.query)
            query = params.get("q", [""])[0]

            if not SEARCH_BIN.exists():
                err = json.dumps({"error": "Compiled binary './search' not found. Run: g++ -std=c++17 -Wall -Wextra src/main.cpp -o search"}).encode("utf-8")
                self._send_json(500, err)
                return

            try:
                proc = subprocess.run(
                    [str(SEARCH_BIN), "--json", query],
                    cwd=str(BASE_DIR),
                    capture_output=True,
                    text=True,
                    timeout=5,
                )
                if proc.returncode != 0:
                    err = json.dumps({"error": proc.stderr.strip() or "Search binary exited with an error."}).encode("utf-8")
                    self._send_json(500, err)
                    return

                self._send_json(200, proc.stdout.encode("utf-8"))
            except Exception as exc:
                err = json.dumps({"error": str(exc)}).encode("utf-8")
                self._send_json(500, err)
            return

        if parsed.path == "/api/doc":
            params = parse_qs(parsed.query)
            rel_path = params.get("path", [""])[0]
            target = (BASE_DIR / rel_path).resolve()

            if not target.is_relative_to(DOCS_DIR) or not target.is_file():
                err = json.dumps({"error": "Document not found."}).encode("utf-8")
                self._send_json(404, err)
                return

            content = target.read_text(encoding="utf-8", errors="replace")
            payload = json.dumps({"filename": rel_path, "content": content}).encode("utf-8")
            self._send_json(200, payload)
            return

        super().do_GET()


def main() -> None:
    port = int(os.environ.get("PORT", "8080"))
    server = ThreadingHTTPServer(("127.0.0.1", port), SearchHandler)
    print(f"Search UI running at http://127.0.0.1:{port}")
    print("Press Ctrl+C to stop.")
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nStopping server.")
        server.server_close()


if __name__ == "__main__":
    main()
