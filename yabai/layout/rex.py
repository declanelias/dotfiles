import json
import subprocess
from pathlib import Path


def start_side_rex_server() -> None:
    state = Path.home() / ".local/state/rex-side"
    state.mkdir(mode=0o700, parents=True, exist_ok=True)
    endpoint = f"unix://{state}/server.sock"

    start_server(endpoint, state)
    register_host("side", endpoint)


def start_server(endpoint: str, state: Path) -> None:
    subprocess.run(
        ["rex", "-S", endpoint, "server", "start", "--state-dir", str(state)],
        check=True,
    )


def register_host(name: str, endpoint: str) -> None:
    if host_exists(name, endpoint):
        return
    subprocess.run(["rex", "hosts", "add", name, endpoint], check=True)


def host_exists(name: str, endpoint: str) -> bool:
    output = subprocess.check_output(["rex", "hosts", "--json"], text=True)
    for entry in json.loads(output)["hosts"]:
        host = entry["host"]
        if host["label"].casefold() != name.casefold():
            continue
        if endpoint not in host["endpoints"]:
            raise ValueError(f"Rex host {name!r} already points to another server")
        return True
    return False
