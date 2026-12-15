"""Archived decoder identities; filenames describe implementation roles."""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
ARCHIVE = ROOT / "tests/fixtures/retired-daimos/system/kernel/core"
# These tags are the existing assembler ABI identities used by emit().
# Do not change the archived source text or its external symbols.
VARIANTS = {
    "cursor_blt": "v1435",
    "shared_blt": "v1436",
    "single_zero": "v1437",
    "halfword_blt": "v1438",
    "five_saved_ac": "v1439",
    "compact_frame": "v1440",
    "trusted_geometry": "v1441",
}


def sources(variant):
    return (ARCHIVE / ("d6codec_block_vfs_" + variant + ".s"),
            ARCHIVE / ("d6codec_block_core_" + variant + ".s"))
