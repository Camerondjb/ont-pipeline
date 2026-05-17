#!/bin/bash
# s02_check_basecalled_bam
#
# Cameron Brown 17May2026

# Crescent2 script
# Note: this script checks the Dorado basecalled BAM
# qsub s02_check_basecalled_bam

# PBS directives
#---------------

#PBS -N s02_check_basecalled_bam
#PBS -q one_hour
#PBS -l select=1:ncpus=8:mem=16g
#PBS -l walltime=01:00:00
#PBS -m abe
#PBS -M cameron.brown.944@cranfield.ac.uk
#PBS -j oe
#PBS -W sandbox=PRIVATE
#PBS -k n

# Move to working directory
ln -s "$PWD" "$PBS_O_WORKDIR/$PBS_JOBID"
cd "$PBS_O_WORKDIR"

set -euo pipefail

# ----------------------------
# USER INPUTS
# ----------------------------

base_folder="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline"
container="${base_folder}/containers/ont_pipeline_v3.0.sif"

sample="MMC234__202311"

bam="${base_folder}/data/processed/base_calling/${sample}.pass_only.basecalled.bam"
qc_dir="${base_folder}/data/processed/base_calling/qc"

mkdir -p "$qc_dir"

# ----------------------------
# CHECK INPUTS
# ----------------------------

echo "===== NODE ====="
hostname

echo "===== CHECKING INPUT BAM ====="
ls -lh "$bam"

echo "===== CHECKING CONTAINER ====="
ls -lh "$container"

echo "===== SAMTOOLS VERSION ====="
apptainer exec "$container" samtools --version | head -n 3

# ----------------------------
# BAM QC
# ----------------------------

echo "===== SAMTOOLS QUICKCHECK ====="
apptainer exec "$container" samtools quickcheck -u -v "$bam"

echo "===== READ COUNT ====="
apptainer exec "$container" samtools view -c "$bam" | tee "$qc_dir/${sample}.basecalled_read_count.txt"

echo "===== BAM HEADER ====="
apptainer exec "$container" samtools view -H "$bam" | head -n 30 | tee "$qc_dir/${sample}.basecalled_header.txt"

echo "===== FIRST 5 READS ====="

set +o pipefail
apptainer exec "$container" samtools view "$bam" | head -n 5 > "$qc_dir/${sample}.first5_reads.sam"
set -o pipefail

echo "First 5 reads saved to:"
echo "$qc_dir/${sample}.first5_reads.sam"

echo "===== QC OUTPUTS ====="
ls -lh "$qc_dir"

echo "===== COMPLETE ====="

rm -f "$PBS_O_WORKDIR/$PBS_JOBID"