#!/usr/bin/python3
"""Use a temporary folder and the same macOS move and undo logic as the agent."""
from pathlib import Path
import runpy
from tempfile import TemporaryDirectory
from unittest.mock import patch

sorter = runpy.run_path(str(Path(__file__).resolve().parents[1] / "scripts/downloads"))
ns = sorter["sweep"].__globals__
with TemporaryDirectory() as tmp:
    root = Path(tmp)
    ns.update(ROOT=root, STATE=root / ".test")
    ns["STATE"].mkdir()
    for name in ("receipt-12.pdf", "invoice.pdf", "photo.jpg", "test.pdf.crdownload",
                 "test.pdf", "example_key.txt", "backup.pem", "unfinished.part.pdf",
                 "other.unknown", "course.zip", ".hidden.txt", "installer.pkg"):
        (root / name).write_text(name)
    (root / "Images").mkdir()
    (root / "Images/photo.jpg").write_text("original")
    (root / "Learning").symlink_to(ns["STATE"])
    (root / "link.pdf").symlink_to(root / "invoice.pdf")
    (root / "empty.pdf").touch()
    (root / "folder.pdf").mkdir()
    assert sorter["classify"]("W-2.pdf") == "Pay and tax"
    assert sorter["classify"]("event.ics") == "Travel and events"
    checks = {
        "boarding-pass.pdf": "Travel and events", "payslip.pdf": "Pay and tax",
        "course-notes.pdf": "Learning", "resume.pdf": "Career",
        "passport.jpg": "Personal documents", "presentation.pptx": "Other documents",
        "installer.zip": "Installers", "tool.dmg": "Installers", "archive.7z": "Archives",
        "recording.m4a": "Media", "photo.heic": "Images", "tax-return.pdf": "Pay and tax",
        "api_key.txt": None, "credentials.csv": None, "private.key": None,
        "unknown": None, "setup.dmg.crdownload": None, "download.part.pdf": None,
    }
    for filename, expected in checks.items():
        assert sorter["classify"](filename) == expected, filename
    sorter["sweep"]()
    assert not list(ns["STATE"].glob("*.jsonl"))
    ns["AGE"] = 0
    with (root / "installer.pkg").open() as opened:
        assert sorter["busy"](Path(opened.name))
    with patch.dict(ns, busy=lambda p:p.name == "installer.pkg"):
        sorter["sweep"](preview=True)
        assert not list(ns["STATE"].glob("*.jsonl"))
        sorter["sweep"]()
        sorter["sweep"]()
    batch, = ns["STATE"].glob("*.jsonl")
    assert len(batch.read_text().splitlines()) == 2
    assert (root / "Images/photo.jpg").read_text() == "original"
    assert (root / "photo.jpg").exists()
    try:
        sorter["move"](root / "photo.jpg", root / "Images/photo.jpg")
    except FileExistsError:
        pass
    else:
        raise AssertionError("Destination overwritten")
    assert (root / "example_key.txt").exists()
    assert (root / "test.pdf").exists()
    (root / "invoice.pdf").write_text("new")
    sorter["undo"]()
    assert (root / "invoice.pdf").read_text() == "new"
    assert (root / "receipt-12.pdf").read_text() == "receipt-12.pdf"
    (root / "invoice.pdf").rename(root / "new.pdf")
    sorter["undo"]()
    assert (root / "invoice.pdf").read_text() == "invoice.pdf"
    assert not batch.exists()
    print("Downloads tests passed")
