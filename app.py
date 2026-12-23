from http.server import BaseHTTPRequestHandler, HTTPServer

port = 3000


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        body = b"Hello from Python running inside Kubernetes!"
        self.send_response(200)
        self.send_header("Content-Type", "text/plain")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


print(f"Server running at port {port}", flush=True)
HTTPServer(("", port), Handler).serve_forever()
