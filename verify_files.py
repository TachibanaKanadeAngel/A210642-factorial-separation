"""Verify the bytes of release files, independently of the arithmetic replay."""
from hashlib import sha256
from pathlib import Path

ROOT = Path(__file__).resolve().parent


def main():
    seen = set()
    for row in (ROOT / "SHA256SUMS").read_text(encoding="utf-8").splitlines():
        digest, name = row.split("  ", 1)
        path = (ROOT / name).resolve()
        if not path.is_relative_to(ROOT) or path in seen or not path.is_file():
            raise SystemExit(f"Missing, repeated or invalid entry: {name}")
        if sha256(path.read_bytes()).hexdigest() != digest:
            raise SystemExit(f"Checksum mismatch: {name}")
        seen.add(path)
    if not seen:
        raise SystemExit("Empty manifest")
    print(f"PASS: {len(seen)} release files match SHA256SUMS.")


if __name__ == "__main__":
    main()
