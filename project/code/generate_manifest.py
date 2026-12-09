#!/usr/bin/env python3
"""Build a QIIME 2 paired-end manifest from one folder of FASTQ files."""

import argparse
import csv
from pathlib import Path
import re
import sys


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reads_dir", type=Path, help="Folder containing paired FASTQs")
    args = parser.parse_args()
    if not args.reads_dir.is_dir():
        parser.error(f"FASTQ folder does not exist: {args.reads_dir}")

    # Recognize sample_R1_001.fastq.gz, sample_R1.fastq.gz and sample_1.fq.gz.
    # Use the prefix before the read marker as the sample ID.
    filename_pattern = re.compile(r"(.+)_(?:R([12])(?:_001)?|([12]))\.(?:fastq|fq)(?:\.gz)?$")
    pairs = {}
    for path in sorted(args.reads_dir.iterdir()):
        if not path.is_file() or not path.name.endswith((".fastq", ".fq", ".fastq.gz", ".fq.gz")):
            continue
        match = filename_pattern.fullmatch(path.name)
        if match is None:
            parser.error(f"Unrecognized FASTQ filename: {path.name}")
        sample_id, read, numeric_read = match.groups()
        sample_id = re.sub(r"_S[0-9]+$", "", sample_id)
        if not sample_id:
            parser.error(f"No sample ID before the sample-number suffix: {path.name}")
        direction = read or numeric_read
        pair = pairs.setdefault(sample_id, {})
        if direction in pair:
            parser.error(f"More than one read {direction} file for sample {sample_id}")
        pair[direction] = path.resolve()

    if not pairs:
        parser.error("No FASTQ pairs found")
    for sample_id, pair in pairs.items():
        if len(pair) != 2:
            parser.error(f"Missing forward or reverse read for sample {sample_id}")

    # QIIME receives the server's absolute paths, generated at runtime.
    writer = csv.writer(sys.stdout, delimiter="\t", lineterminator="\n")
    writer.writerow(["sample-id", "forward-absolute-filepath", "reverse-absolute-filepath"])
    for sample_id, pair in sorted(pairs.items()):
        writer.writerow([sample_id, pair["1"], pair["2"]])


if __name__ == "__main__":
    main()
