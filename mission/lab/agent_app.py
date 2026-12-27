"""Independent test service for B4-1. Not the course binary. No file serving."""
import os
import pwd
import socket
import tempfile
from pathlib import Path

def check(index, label, success):
    print(f"[{index}/5] {label} [{'OK' if success else 'FAIL'}]", flush=True)
    if not success:
        raise SystemExit(1)

print("B4-1 LAB SUBSTITUTE | Boot Sequence", flush=True)
check(1, "User Account", os.geteuid() != 0 and pwd.getpwuid(os.geteuid()).pw_name == "agent-admin")
base = Path("/opt/agent-app")
env = dict(AGENT_HOME=str(base), AGENT_PORT="15034",
           AGENT_UPLOAD_DIR=str(base / "upload_files"),
           AGENT_KEY_PATH=str(base / "api_keys/t_secret.key"),
           AGENT_LOG_DIR="/var/log/agent-app")
check(2, "Environment Variables", all(os.getenv(k) == v for k,v in env.items()))
key = Path(env["AGENT_KEY_PATH"])
check(3, "Lab key and upload directory", key.is_file() and
      key.read_bytes().rstrip(b"\n") == b"b41-lab-only" and
      os.access(env["AGENT_UPLOAD_DIR"], os.W_OK | os.X_OK))
with socket.socket() as server:
    server.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    try:
        server.bind(("0.0.0.0", int(env["AGENT_PORT"])))
    except OSError as error:
        print(error)
        check(4, "Port Availability", False)
    check(4, "Port Availability", True)
    try:
        with tempfile.TemporaryFile(dir=env["AGENT_LOG_DIR"]) as probe:
            probe.write(b"probe")
            probe.flush()
    except OSError:
        check(5, "Log Permission", False)
    check(5, "Log Permission", True)
    server.listen(8)
    print("Agent READY (lab substitute)", flush=True)
    while True:
        client, _ = server.accept()
        client.close()
