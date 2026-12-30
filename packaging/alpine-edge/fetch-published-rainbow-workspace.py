"""Fetch the exact durable signed Rainbow Workspace APKs for a normal Lilac build."""
import hashlib
import json
from pathlib import Path
import sys
from urllib.request import urlopen

BASE = "https://mytop-project.github.io/carabiner/apk/unstable/snapshots/rainbow-workspace/"
SOURCE = "87fecdef33d0c20524a7843fde9b42c7c8b4ec45"
VERSION = "6.8.4-r15"
KEY = "onii-rainbow.rsa.pub"
KEY_SHA256 = "aa611c0260789271b3101fb1901e8a53bdb974a86bbb29b1761bdfb59dcb4348"
MANIFEST = "rainbow-workspace-provenance.json"
MANIFEST_SHA256 = {
    "aarch64": "00d4a543b76f36b56e44e10f13779ca4122efd74c755e95af8271036962fecb8",
    "x86_64": "92e9a860730e9192e902806196069f3cdfa7ec87591f77dbd5909b78cf398b14",
}


def sha(data):
    return hashlib.sha256(data).hexdigest()


def download(url):
    with urlopen(url, timeout=60) as response:
        return response.read()


def fetch(arch, out, read=download):
    if arch not in MANIFEST_SHA256:
        raise ValueError("Unsupported native Rainbow Workspace architecture")
    prefix = f"{BASE}{SOURCE}/{VERSION}/{arch}/"
    receipt = read(prefix + MANIFEST)
    if sha(receipt) != MANIFEST_SHA256[arch]:
        raise ValueError("Published Rainbow Workspace provenance digest changed")
    manifest = json.loads(receipt)
    if (
        manifest["source"] != SOURCE
        or manifest["version"] != VERSION
        or manifest["arch"] != arch
        or manifest["keySha256"] != KEY_SHA256
    ):
        raise ValueError("Published Rainbow Workspace identity mismatch")
    key = read(prefix + KEY)
    if sha(key) != KEY_SHA256:
        raise ValueError("Published Rainbow package signing key changed")
    names = {f"onii-rainbow-workspace-{VERSION}.apk", f"onii-rainbow-workspace-dev-{VERSION}.apk"}
    if set(manifest["packages"]) != names:
        raise ValueError("Published Rainbow Workspace package set changed")
    packages = {}
    for name, digest in manifest["packages"].items():
        payload = read(prefix + name)
        if sha(payload) != digest:
            raise ValueError("Published Rainbow Workspace package checksum changed")
        packages[name] = payload
    # Native apk will validate the signed packages under the existing Onii Rainbow public key.
    out.mkdir(parents=True, exist_ok=False)
    keydir = out / "signing-key"
    keydir.mkdir()
    (keydir / KEY).write_bytes(key)
    package_dir = out / "repo" / "onii" / arch
    package_dir.mkdir(parents=True)
    for name, payload in packages.items():
        (package_dir / name).write_bytes(payload)
    (out / MANIFEST).write_bytes(receipt)
    (out / "published-workspace.txt").write_text(
        f"source_sha={SOURCE}\narch={arch}\npackage_version={VERSION}\n"
    )
    print(f"Fetched existing signed Rainbow Workspace {VERSION} ({arch}) from {SOURCE}")


if __name__ == "__main__":
    fetch(sys.argv[1], Path(sys.argv[2]))
