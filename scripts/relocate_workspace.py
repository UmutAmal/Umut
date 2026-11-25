#!/usr/bin/env python3
"""Copy the Umuty workspace to external storage and verify it repeatedly.

The macOS Finder/rsync/ditto path can stall on iCloud/FileProvider metadata
such as `dataless` or `com.apple.provenance`. This script intentionally copies
file bytes, modes, mtimes, directories, and symlinks while skipping extended
attributes and file flags that are not needed for the repository.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import shutil
import stat
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor, as_completed
from dataclasses import dataclass
from pathlib import Path


CHUNK_SIZE = 1024 * 1024


@dataclass(frozen=True)
class TreeDigest:
    files: int
    dirs: int
    symlinks: int
    other: int
    bytes_total: int
    digest: str


@dataclass(frozen=True)
class FileEntry:
    rel: str
    path: Path


@dataclass(frozen=True)
class SymlinkEntry:
    rel: str
    target: str


def _normalise_rel(path: Path) -> str:
    return path.as_posix()


def _hash_file(path: Path) -> tuple[int, str]:
    hasher = hashlib.sha256()
    size = 0
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(CHUNK_SIZE), b""):
            size += len(chunk)
            hasher.update(chunk)
    return size, hasher.hexdigest()


def collect_entries(root: Path) -> tuple[list[str], list[SymlinkEntry], list[FileEntry], list[str]]:
    dirs: list[str] = []
    symlinks: list[SymlinkEntry] = []
    files: list[FileEntry] = []
    other: list[str] = []

    for current, dirnames, filenames in os.walk(root, topdown=True, followlinks=False):
        current_path = Path(current)
        dirnames.sort()
        filenames.sort()
        rel_current = current_path.relative_to(root)

        for dirname in list(dirnames):
            path = current_path / dirname
            rel = _normalise_rel((rel_current / dirname) if rel_current.parts else Path(dirname))
            mode = os.lstat(path).st_mode
            if stat.S_ISLNK(mode):
                symlinks.append(SymlinkEntry(rel=rel, target=os.readlink(path)))
                dirnames.remove(dirname)
            elif stat.S_ISDIR(mode):
                dirs.append(rel)
            else:
                other.append(rel)
                dirnames.remove(dirname)

        for filename in filenames:
            path = current_path / filename
            rel = _normalise_rel((rel_current / filename) if rel_current.parts else Path(filename))
            mode = os.lstat(path).st_mode
            if stat.S_ISLNK(mode):
                symlinks.append(SymlinkEntry(rel=rel, target=os.readlink(path)))
            elif stat.S_ISREG(mode):
                files.append(FileEntry(rel=rel, path=path))
            else:
                other.append(rel)

    return sorted(dirs), sorted(symlinks, key=lambda item: item.rel), sorted(files, key=lambda item: item.rel), sorted(other)


def digest_tree(root: Path, workers: int) -> TreeDigest:
    hasher = hashlib.sha256()
    dirs, symlinks, files, other = collect_entries(root)
    bytes_total = 0

    for rel in dirs:
        hasher.update(f"D\0{rel}\n".encode("utf-8", "surrogateescape"))

    for item in symlinks:
        hasher.update(f"L\0{item.rel}\0{item.target}\n".encode("utf-8", "surrogateescape"))

    for rel in other:
        hasher.update(f"O\0{rel}\n".encode("utf-8", "surrogateescape"))

    def hash_entry(entry: FileEntry) -> tuple[str, int, str]:
        size, file_hash = _hash_file(entry.path)
        return entry.rel, size, file_hash

    hashed_files: list[tuple[str, int, str]] = []
    with ThreadPoolExecutor(max_workers=workers) as executor:
        futures = [executor.submit(hash_entry, entry) for entry in files]
        for future in as_completed(futures):
            hashed_files.append(future.result())

    for rel, size, file_hash in sorted(hashed_files):
        bytes_total += size
        hasher.update(f"F\0{rel}\0{size}\0{file_hash}\n".encode("utf-8", "surrogateescape"))

    return TreeDigest(
        files=len(files),
        dirs=len(dirs),
        symlinks=len(symlinks),
        other=len(other),
        bytes_total=bytes_total,
        digest=hasher.hexdigest(),
    )


def copy_file(source: Path, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    fd, temp_name = tempfile.mkstemp(prefix=f".{destination.name}.", suffix=".tmp", dir=destination.parent)
    temp_path = Path(temp_name)
    try:
        with os.fdopen(fd, "wb") as output, source.open("rb") as input_file:
            for chunk in iter(lambda: input_file.read(CHUNK_SIZE), b""):
                output.write(chunk)
        source_stat = source.stat()
        os.chmod(temp_path, stat.S_IMODE(source_stat.st_mode))
        os.utime(temp_path, (source_stat.st_atime, source_stat.st_mtime))
        os.replace(temp_path, destination)
    except Exception:
        try:
            temp_path.unlink(missing_ok=True)
        finally:
            raise


def copy_tree(source: Path, destination: Path, workers: int) -> None:
    dirs, symlinks, files, other = collect_entries(source)
    if other:
        raise RuntimeError(f"Unsupported filesystem entries: {other[:10]}")

    destination.mkdir(parents=True, exist_ok=True)
    for rel in dirs:
        src_path = source / rel
        dst_path = destination / rel
        dst_path.mkdir(parents=True, exist_ok=True)
        source_stat = src_path.stat()
        os.chmod(dst_path, stat.S_IMODE(source_stat.st_mode))
        os.utime(dst_path, (source_stat.st_atime, source_stat.st_mtime))

    for item in symlinks:
        dst_path = destination / item.rel
        dst_path.parent.mkdir(parents=True, exist_ok=True)
        if dst_path.exists() or dst_path.is_symlink():
            dst_path.unlink()
        os.symlink(item.target, dst_path)

    def copy_entry(entry: FileEntry) -> str:
        copy_file(entry.path, destination / entry.rel)
        return entry.rel

    copied = 0
    with ThreadPoolExecutor(max_workers=workers) as executor:
        futures = [executor.submit(copy_entry, entry) for entry in files]
        for future in as_completed(futures):
            future.result()
            copied += 1
            if copied == len(files) or copied % 250 == 0:
                print(f"Copied files: {copied}/{len(files)}", flush=True)


def format_digest(digest: TreeDigest) -> str:
    return (
        f"files={digest.files}, dirs={digest.dirs}, symlinks={digest.symlinks}, "
        f"other={digest.other}, bytes={digest.bytes_total}, sha256={digest.digest}"
    )


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--destination", required=True, type=Path)
    parser.add_argument("--verify-rounds", default=10, type=int)
    parser.add_argument("--replace-destination", action="store_true")
    parser.add_argument("--workers", default=16, type=int)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    source = args.source.expanduser().resolve()
    destination = args.destination.expanduser()

    if not source.is_dir():
        print(f"Source is not a directory: {source}", file=sys.stderr)
        return 2
    if args.verify_rounds < 1:
        print("--verify-rounds must be >= 1", file=sys.stderr)
        return 2
    if args.workers < 1:
        print("--workers must be >= 1", file=sys.stderr)
        return 2

    destination_parent = destination.parent
    destination_parent.mkdir(parents=True, exist_ok=True)
    destination = destination.resolve() if destination.exists() else destination_parent.resolve() / destination.name

    if source == destination or source in destination.parents:
        print("Destination must not be inside the source tree.", file=sys.stderr)
        return 2

    print(f"Source: {source}", flush=True)
    print(f"Destination: {destination}", flush=True)
    print(f"Workers: {args.workers}", flush=True)
    print("Computing source digest...", flush=True)
    source_digest = digest_tree(source, workers=args.workers)
    print(f"Source digest: {format_digest(source_digest)}", flush=True)

    if destination.exists():
        if not args.replace_destination:
            print(f"Destination exists; pass --replace-destination to overwrite: {destination}", file=sys.stderr)
            return 2
        print("Removing existing destination...", flush=True)
        shutil.rmtree(destination)

    print("Copying workspace bytes without extended attributes...", flush=True)
    destination.mkdir(parents=True, exist_ok=True)
    copy_tree(source, destination, workers=args.workers)

    for round_index in range(1, args.verify_rounds + 1):
        dest_digest = digest_tree(destination, workers=args.workers)
        print(f"Verify round {round_index}/{args.verify_rounds}: {format_digest(dest_digest)}", flush=True)
        if dest_digest != source_digest:
            print("Digest mismatch between source and destination.", file=sys.stderr)
            return 1

    print("Recomputing source digest after copy...", flush=True)
    final_source_digest = digest_tree(source, workers=args.workers)
    print(f"Final source digest: {format_digest(final_source_digest)}", flush=True)
    if final_source_digest != source_digest:
        print("Source changed during relocation; rerun the script to resync.", file=sys.stderr)
        return 1

    print("Workspace relocation copy verified successfully.", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
