from __future__ import annotations

import argparse
import functools
import ssl
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class GodotWebHandler(SimpleHTTPRequestHandler):
    extensions_map = {
        **SimpleHTTPRequestHandler.extensions_map,
        ".html": "text/html; charset=utf-8",
        ".js": "application/javascript",
        ".wasm": "application/wasm",
        ".pck": "application/octet-stream",
        ".png": "image/png",
    }

    def end_headers(self) -> None:
        self.send_header("Cache-Control", "no-cache")
        self.send_header("X-Content-Type-Options", "nosniff")
        super().end_headers()


def main() -> None:
    parser = argparse.ArgumentParser(description="Serve the Escape Vector Godot Web export.")
    parser.add_argument("--host", default="0.0.0.0")
    parser.add_argument("--port", type=int, default=8788)
    parser.add_argument("--root", default="/home/valk/escape-vector-web/current")
    parser.add_argument("--certfile", default="", help="TLS certificate chain for HTTPS.")
    parser.add_argument("--keyfile", default="", help="TLS private key for HTTPS.")
    args = parser.parse_args()

    root = Path(args.root).expanduser().resolve()
    if not root.is_dir():
        raise SystemExit(f"Web root does not exist: {root}")
    if not (root / "index.html").is_file():
        raise SystemExit(f"Web root has no index.html: {root}")

    handler = functools.partial(GodotWebHandler, directory=str(root))
    server = ThreadingHTTPServer((args.host, args.port), handler)
    scheme = "http"

    if args.certfile or args.keyfile:
        if not args.certfile or not args.keyfile:
            raise SystemExit("--certfile and --keyfile must be provided together.")

        certfile = Path(args.certfile).expanduser().resolve()
        keyfile = Path(args.keyfile).expanduser().resolve()
        if not certfile.is_file():
            raise SystemExit(f"TLS certificate does not exist: {certfile}")
        if not keyfile.is_file():
            raise SystemExit(f"TLS private key does not exist: {keyfile}")

        context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
        context.load_cert_chain(certfile=str(certfile), keyfile=str(keyfile))
        server.socket = context.wrap_socket(server.socket, server_side=True)
        scheme = "https"

    print(f"Serving Escape Vector Web from {root} on {scheme}://{args.host}:{args.port}/", flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
