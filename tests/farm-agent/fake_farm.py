"""Stand-in for the Farm Worker in the farm-agent smoke test.

Runs inside the app container's network namespace on 127.0.0.1:8080 and logs
whether the agent called /agent/connect with the expected Bearer token. It
answers 401, so the agent keeps retrying with its backoff - enough to prove the
options reached the agent.
"""

import sys
from http.server import BaseHTTPRequestHandler, HTTPServer

TOKEN = sys.argv[1]


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):  # noqa: N802 - name defined by BaseHTTPRequestHandler
        ok = self.headers.get("Authorization") == "Bearer " + TOKEN
        print(("AUTH_OK " if ok else "AUTH_BAD ") + self.path, flush=True)
        self.send_response(401)
        self.send_header("Content-Length", "0")
        self.end_headers()

    def log_message(self, *args):
        pass


HTTPServer(("127.0.0.1", 8080), Handler).serve_forever()
