#!/bin/bash
# s00.3_extract_inspect
#
# Cameron Brown 16May2026

# Crescent2 script
# Note: this script can run on a normal compute node
# qsub s00.3_extract_inspect

# PBS directives
#---------------

#PBS -N s00_3_extract_inspect
#PBS -q one_hour
#PBS -l nodes=1:ncpus=8
#PBS -l walltime=01:00:00
#PBS -m abe
#PBS -M cameron.brown.944@cranfield.ac.uk
#PBS -j oe
#PBS -W sandbox=PRIVATE
#PBS -k n


rm -f "$PBS_O_WORKDIR/$PBS_JOBID"
ln -s "$PWD" "$PBS_O_WORKDIR/$PBS_JOBID"

cd "$PBS_O_WORKDIR"

set -euo pipefail


# ----------------------------
# USER INPUTS
# ----------------------------

raw_tar="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/data/raw/MMC234__202311.tar"

extract_dir="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/data/extracted"


# ----------------------------
# SETUP
# ----------------------------

mkdir -p "${extract_dir}"


echo "===== NODE ====="
hostname

echo "===== CHECK RAW TAR ====="
ls -lh "${raw_tar}"

echo "===== EXTRACTING TAR ====="
tar -xf "${raw_tar}" -C "${extract_dir}"

echo "===== CHECK EXTRACTED DATA ====="
ls -lh "${extract_dir}"

echo "===== FILE COUNTS ====="

echo "POD5 files:"
find "${extract_dir}" -type f -name "*.pod5" | wc -l

echo "FAST5 files:"
find "${extract_dir}" -type f -name "*.fast5" | wc -l

echo "FASTQ files:"
find "${extract_dir}" -type f -name "*.fastq" | wc -l

echo "BAM files:"
find "${extract_dir}" -type f -name "*.bam" | wc -l

echo "===== EXTRACTED SIZE ====="
du -sh "${extract_dir}"

echo "===== COMPLETE ====="

rm -f "$PBS_O_WORKDIR/$PBS_JOBID"