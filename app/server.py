import os
import json
from pathlib import Path
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

config = json.loads(
    Path(os.environ["CONFIG_PATH"]).read_text()
)

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == "/":
            status = 200
            data = {
                "message": config["message"],
                "environment": os.environ["APP_ENV"]
            }
        elif self.path == "/health":
            status = 200
            data = {"status": "healthy"}
        else:
            status = 404
            data = {"error": "Not found"}

        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

server = ThreadingHTTPServer(
    ("127.0.0.1", int(os.environ["PORT"])), Handler
)
server.serve_forever()
