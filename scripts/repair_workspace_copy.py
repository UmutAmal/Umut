#!/usr/bin/env python3
"""Repair an existing workspace copy without deleting the whole destination.

The script treats SOURCE as the authority. It preserves matching destination
files, replaces missing/unreadable/hash-mismatched files, creates missing
directories, fixes symlinks, optionally prunes entries that do not exist in
SOURCE, then performs repeated byte-level verification.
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
class Entry:
    rel: str
    kind: str
    path: Path
    mode: int
    size: int = 0
    target: str = ""


@dataclass(frozen=True)
class FileHash:
    rel: str
    size: int
    sha256: str


def relpath(path: Path, root: Path) -> str:
    return path.relative_to(root).as_posix()


def hash_file(path: Path) -> FileHash:
    hasher = hashlib.sha256()
    total = 0
    with path.open("rb") as handle:
        for chunk in iter(lambda: handle.read(CHUNK_SIZE), b""):
            total += len(chunk)
            hasher.update(chunk)
    return FileHash(rel="", size=total, sha256=hasher.hexdigest())


def hash_file_rel(entry: Entry) -> FileHash:
    result = hash_file(entry.path)
    return FileHash(rel=entry.rel, size=result.size, sha256=result.sha256)


def scan_tree(root: Path) -> tuple[dict[str, Entry], list[str]]:
    entries: dict[str, Entry] = {}
    errors: list[str] = []

    def onerror(error: OSError) -> None:
        errors.append(f"{getattr(error, 'filename', '<unknown>')}: {error}")

    for current, dirnames, filenames in os.walk(root, topdown=True, followlinks=False, onerror=onerror):
        current_path = Path(current)
        try:
            rel_current = current_path.relative_to(root)
        except ValueError:
            errors.append(f"outside-root: {current_path}")
            continue

        dirnames.sort()
        filenames.sort()

        for dirname in list(dirnames):
            path = current_path / dirname
            rel = (rel_current / dirname).as_posix() if rel_current.parts else dirname
            try:
                st = os.lstat(path)
            except OSError as exc:
                errors.append(f"{path}: {exc}")
                dirnames.remove(dirname)
                continue
            if stat.S_ISLNK(st.st_mode):
                try:
                    target = os.readlink(path)
                except OSError as exc:
                    errors.append(f"{path}: {exc}")
                    target = ""
                entries[rel] = Entry(rel=rel, kind="symlink", path=path, mode=st.st_mode, target=target)
                dirnames.remove(dirname)
            elif stat.S_ISDIR(st.st_mode):
                entries[rel] = Entry(rel=rel, kind="dir", path=path, mode=st.st_mode)
            else:
                entries[rel] = Entry(rel=rel, kind="other", path=path, mode=st.st_mode)
                dirnames.remove(dirname)

        for filename in filenames:
            path = current_path / filename
            rel = (rel_current / filename).as_posix() if rel_current.parts else filename
            try:
                st = os.lstat(path)
            except OSError as exc:
                errors.append(f"{path}: {exc}")
                continue
            if stat.S_ISREG(st.st_mode):
                entries[rel] = Entry(rel=rel, kind="file", path=path, mode=st.st_mode, size=st.st_size)
            elif stat.S_ISLNK(st.st_mode):
                try:
                    target = os.readlink(path)
                except OSError as exc:
                    errors.append(f"{path}: {exc}")
                    target = ""
                entries[rel] = Entry(rel=rel, kind="symlink", path=path, mode=st.st_mode, target=target)
            else:
                entries[rel] = Entry(rel=rel, kind="other", path=path, mode=st.st_mode)

    return entries, errors


def compute_file_hashes(entries: dict[str, Entry], workers: int) -> tuple[dict[str, FileHash], list[str]]:
    hashes: dict[str, FileHash] = {}
    errors: list[str] = []
    files = [entry for entry in entries.values() if entry.kind == "file"]

    with ThreadPoolExecutor(max_workers=workers) as executor:
        future_map = {executor.submit(hash_file_rel, entry): entry for entry in files}
        for future in as_completed(future_map):
            entry = future_map[future]
            try:
                hashes[entry.rel] = future.result()
            except OSError as exc:
                errors.append(f"{entry.path}: {exc}")

    return hashes, errors


def remove_path(path: Path) -> None:
    if path.is_symlink() or path.is_file():
        path.unlink()
    elif path.is_dir():
        shutil.rmtree(path)


def copy_file(source: Path, destination: Path) -> None:
    destination.parent.mkdir(parents=True, exist_ok=True)
    if destination.exists() and destination.is_dir() and not destination.is_symlink():
        shutil.rmtree(destination)
    fd, temp_name = tempfile.mkstemp(prefix=f".{destination.name}.", suffix=".repair", dir=destination.parent)
    temp_path = Path(temp_name)
    try:
        with os.fdopen(fd, "wb") as output, source.open("rb") as input_file:
            for chunk in iter(lambda: input_file.read(CHUNK_SIZE), b""):
                output.write(chunk)
        st = source.stat()
        os.chmod(temp_path, stat.S_IMODE(st.st_mode))
        os.utime(temp_path, (st.st_atime, st.st_mtime))
        os.replace(temp_path, destination)
    except Exception:
        temp_path.unlink(missing_ok=True)
        raise


def ensure_dir(source: Path, destination: Path) -> None:
    if destination.exists() and not destination.is_dir():
        remove_path(destination)
    destination.mkdir(parents=True, exist_ok=True)
    st = source.stat()
    os.chmod(destination, stat.S_IMODE(st.st_mode))
    os.utime(destination, (st.st_atime, st.st_mtime))


def ensure_symlink(target: str, destination: Path) -> None:
    if destination.exists() or destination.is_symlink():
        if destination.is_symlink() and os.readlink(destination) == target:
            return
        remove_path(destination)
    destination.parent.mkdir(parents=True, exist_ok=True)
    os.symlink(target, destination)


def digest(entries: dict[str, Entry], hashes: dict[str, FileHash]) -> str:
    hasher = hashlib.sha256()
    for rel in sorted(entries):
        entry = entries[rel]
        if entry.kind == "dir":
            hasher.update(f"D\0{rel}\n".encode("utf-8", "surrogateescape"))
        elif entry.kind == "symlink":
            hasher.update(f"L\0{rel}\0{entry.target}\n".encode("utf-8", "surrogateescape"))
        elif entry.kind == "file":
            file_hash = hashes[rel]
            hasher.update(f"F\0{rel}\0{file_hash.size}\0{file_hash.sha256}\n".encode("utf-8", "surrogateescape"))
        else:
            hasher.update(f"O\0{rel}\0{entry.mode}\n".encode("utf-8", "surrogateescape"))
    return hasher.hexdigest()


def repair(source: Path, destination: Path, workers: int, prune_extra: bool) -> int:
    source_entries, source_scan_errors = scan_tree(source)
    if source_scan_errors:
        print("Source scan errors:", file=sys.stderr)
        for error in source_scan_errors[:50]:
            print(error, file=sys.stderr)
        return 2

    destination.mkdir(parents=True, exist_ok=True)
    target_entries, target_scan_errors = scan_tree(destination)
    source_hashes, source_hash_errors = compute_file_hashes(source_entries, workers)
    if source_hash_errors:
        print("Source hash errors:", file=sys.stderr)
        for error in source_hash_errors[:50]:
            print(error, file=sys.stderr)
        return 2

    target_hashes, target_hash_errors = compute_file_hashes(target_entries, workers)
    if target_scan_errors or target_hash_errors:
        print(f"Destination read errors detected: scan={len(target_scan_errors)}, hash={len(target_hash_errors)}")
        for error in (target_scan_errors + target_hash_errors)[:50]:
            print(f"  {error}")

    copied = 0
    created_dirs = 0
    fixed_symlinks = 0
    pruned = 0
    failures: list[str] = []

    for rel, entry in sorted(source_entries.items()):
        dst_path = destination / rel
        try:
            if entry.kind == "dir":
                ensure_dir(entry.path, dst_path)
                created_dirs += 1
            elif entry.kind == "symlink":
                ensure_symlink(entry.target, dst_path)
                fixed_symlinks += 1
            elif entry.kind == "file":
                target_entry = target_entries.get(rel)
                needs_copy = (
                    target_entry is None
                    or target_entry.kind != "file"
                    or target_hashes.get(rel) != source_hashes[rel]
                )
                if needs_copy:
                    copy_file(entry.path, dst_path)
                    copied += 1
                    if copied == 1 or copied % 250 == 0:
                        print(f"Copied/replaced files: {copied}")
            else:
                failures.append(f"Unsupported source entry: {rel}")
        except Exception as exc:
            failures.append(f"{rel}: {exc}")

    if prune_extra:
        extras = sorted(set(target_entries) - set(source_entries), key=lambda item: item.count("/"), reverse=True)
        for rel in extras:
            try:
                remove_path(destination / rel)
                pruned += 1
            except Exception as exc:
                failures.append(f"extra {rel}: {exc}")

    print(
        "Repair pass summary: "
        f"dirs_touched={created_dirs}, symlinks_touched={fixed_symlinks}, "
        f"files_copied_or_replaced={copied}, extras_pruned={pruned}, failures={len(failures)}"
    )
    if failures:
        for failure in failures[:100]:
            print(f"  FAILURE {failure}", file=sys.stderr)
        return 1
    return 0


def verify_rounds(source: Path, destination: Path, workers: int, rounds: int) -> int:
    source_entries, source_errors = scan_tree(source)
    if source_errors:
        print("Source verification scan errors:", file=sys.stderr)
        for error in source_errors[:50]:
            print(error, file=sys.stderr)
        return 2
    source_hashes, source_hash_errors = compute_file_hashes(source_entries, workers)
    if source_hash_errors:
        print("Source verification hash errors:", file=sys.stderr)
        for error in source_hash_errors[:50]:
            print(error, file=sys.stderr)
        return 2
    source_digest = digest(source_entries, source_hashes)
    print(
        f"Source: entries={len(source_entries)}, files={sum(1 for e in source_entries.values() if e.kind == 'file')}, "
        f"digest={source_digest}"
    )

    for index in range(1, rounds + 1):
        target_entries, target_errors = scan_tree(destination)
        target_hashes, target_hash_errors = compute_file_hashes(target_entries, workers)
        if target_errors or target_hash_errors:
            print(f"Verify round {index}/{rounds}: read errors scan={len(target_errors)} hash={len(target_hash_errors)}")
            for error in (target_errors + target_hash_errors)[:50]:
                print(f"  {error}")
            return 1

        target_digest = digest(target_entries, target_hashes)
        print(
            f"Verify round {index}/{rounds}: entries={len(target_entries)}, "
            f"files={sum(1 for e in target_entries.values() if e.kind == 'file')}, digest={target_digest}"
        )
        if target_entries.keys() != source_entries.keys() or target_digest != source_digest:
            missing = sorted(set(source_entries) - set(target_entries))
            extra = sorted(set(target_entries) - set(source_entries))
            print(f"Mismatch: missing={len(missing)}, extra={len(extra)}", file=sys.stderr)
            for item in missing[:50]:
                print(f"  missing {item}", file=sys.stderr)
            for item in extra[:50]:
                print(f"  extra {item}", file=sys.stderr)
            return 1

    return 0


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--destination", required=True, type=Path)
    parser.add_argument("--workers", default=12, type=int)
    parser.add_argument("--verify-rounds", default=10, type=int)
    parser.add_argument("--prune-extra", action="store_true")
    parser.add_argument("--repair-passes", default=3, type=int)
    return parser.parse_args()


def main() -> int:
    args = parse_args()
    source = args.source.expanduser().resolve()
    destination = args.destination.expanduser().resolve()
    if not source.is_dir():
        print(f"Source is not a directory: {source}", file=sys.stderr)
        return 2
    if args.workers < 1 or args.verify_rounds < 1 or args.repair_passes < 1:
        print("workers, verify-rounds, and repair-passes must be >= 1", file=sys.stderr)
        return 2

    # ── HEDEF KORUMASI ────────────────────────────────────────────────────
    # 2026-11-25'te bulundu: hedef hiç doğrulanmıyordu. `--prune-extra` hedefte
    # kaynakta olmayan HER girdiyi siliyor; yanlış bir `--destination` verildiğinde
    # araç ilgisiz bir klasörü budayabiliyordu. Aşağıdaki denetimler bunu kapatır.
    if destination == source:
        print("Destination and source are the same directory.", file=sys.stderr)
        return 2
    if destination == Path(destination.anchor) or destination == Path.home():
        print(f"Refusing to repair a filesystem root or home directory: {destination}", file=sys.stderr)
        return 2
    if destination in source.parents:
        print(f"Destination is an ancestor of source: {destination}", file=sys.stderr)
        return 2
    if source in destination.parents:
        print(f"Destination is inside source: {destination}", file=sys.stderr)
        return 2
    if destination.exists() and not destination.is_dir():
        print(f"Destination exists and is not a directory: {destination}", file=sys.stderr)
        return 2
    if args.prune_extra and destination.exists():
        # Budama yalnız BOŞ olmayan bir hedefte anlamlıdır; boş hedefte zaten
        # silinecek bir şey yoktur, dolu hedefte ise kullanıcı neyi kaybettiğini
        # görmelidir.
        extra = sorted(set(p.name for p in destination.iterdir()) - set(p.name for p in source.iterdir()))
        if extra:
            print(f"Prune will remove {len(extra)} top-level entries not present in source:", file=sys.stderr)
            for name in extra[:20]:
                print(f"  - {name}", file=sys.stderr)
            if os.environ.get("ONAY") != "1":
                print("Refusing to prune without ONAY=1.", file=sys.stderr)
                return 2

    print(f"Source authority: {source}")
    print(f"Destination to repair: {destination}")
    for pass_index in range(1, args.repair_passes + 1):
        print(f"Repair pass {pass_index}/{args.repair_passes}")
        result = repair(source, destination, args.workers, args.prune_extra)
        if result != 0:
            return result
        verify_result = verify_rounds(source, destination, args.workers, 1)
        if verify_result == 0:
            print("Single verification passed after repair pass.")
            break
        if pass_index == args.repair_passes:
            return verify_result

    return verify_rounds(source, destination, args.workers, args.verify_rounds)


if __name__ == "__main__":
    raise SystemExit(main())
