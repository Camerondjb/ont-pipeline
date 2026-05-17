#!/bin/bash
# s01_basecall_pass_pod5
#
# Cameron Brown 16May2026

# Crescent2 script
# Note: this script should be run on a GPU compute node
# qsub s01_basecall_pass_pod5

# PBS directives
#---------------

#PBS -N s01_basecall_pass_pod5
#PBS -q gpu_T4
#PBS -l select=1:ncpus=8:ngpus=1:mem=32g
#PBS -l walltime=04:00:00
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

container="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/containers/ont_pipeline_v3.0.sif"

model="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/models/dna_r10.4.1_e8.2_400bps_hac@v5.2.0"

pod5_dir="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/data/extracted/MMC234__202311"

output_dir="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/data/processed/base_calling"

pass_pod5_dir="${output_dir}/MMC234__202311_pass_pod5_links"

output_bam="${output_dir}/MMC234__202311.pass_only.basecalled.bam"


# ----------------------------
# SETUP
# ----------------------------

mkdir -p "${output_dir}"

rm -rf "${pass_pod5_dir}"
mkdir -p "${pass_pod5_dir}"


echo "===== NODE ====="
hostname

echo "===== NVIDIA SMI BEFORE ====="
nvidia-smi

echo "===== DORADO VERSION ====="
apptainer exec --nv \
"${container}" \
dorado --version


echo "===== CHECKING INPUTS ====="

echo "Container:"
ls -lh "${container}"

echo "Model directory:"
ls -ldh "${model}"

echo "Original POD5 directory:"
ls -ldh "${pod5_dir}"

echo "Output directory:"
ls -ldh "${output_dir}"


echo "===== COUNTING POD5 FILES ====="

total_pod5=$(find "${pod5_dir}" -type f -name "*.pod5" | wc -l)
pass_pod5=$(find "${pod5_dir}" -type f -name "*pass*.pod5" | wc -l)
fail_pod5=$(find "${pod5_dir}" -type f -name "*fail*.pod5" | wc -l)

echo "Total POD5 files: ${total_pod5}"
echo "Pass POD5 files: ${pass_pod5}"
echo "Fail POD5 files: ${fail_pod5}"

if [ "${pass_pod5}" -eq 0 ]; then
    echo "ERROR: No pass POD5 files found in ${pod5_dir}"
    rm -f "$PBS_O_WORKDIR/$PBS_JOBID"
    exit 1
fi


echo "===== CREATING PASS-ONLY POD5 LINK DIRECTORY ====="

shopt -s nullglob
pass_files=("${pod5_dir}"/*pass*.pod5)

for pod5_file in "${pass_files[@]}"; do
    ln -sf "${pod5_file}" "${pass_pod5_dir}/$(basename "${pod5_file}")"
done

linked_pass_pod5=$(find "${pass_pod5_dir}" -type l -name "*.pod5" | wc -l)

echo "Pass POD5 links created: ${linked_pass_pod5}"

if [ "${linked_pass_pod5}" -ne "${pass_pod5}" ]; then
    echo "ERROR: Number of pass POD5 links does not match original pass POD5 count."
    rm -f "$PBS_O_WORKDIR/$PBS_JOBID"
    exit 1
fi

echo "Pass-only POD5 directory:"
ls -ldh "${pass_pod5_dir}"


echo "===== BASECALLING ALL PASS POD5 FILES ====="

apptainer exec --nv \
"${container}" \
dorado basecaller \
"${model}" \
"${pass_pod5_dir}" \
> "${output_bam}"


echo "===== CHECKING OUTPUT BAM ====="

ls -lh "${output_bam}"


echo "===== COUNTING BASECALLED READS ====="

read_count=$(apptainer exec --nv \
"${container}" \
samtools view -c "${output_bam}")

echo "Basecalled reads in BAM: ${read_count}"

if [ "${read_count}" -eq 0 ]; then
    echo "ERROR: Output BAM contains zero reads."
    rm -f "$PBS_O_WORKDIR/$PBS_JOBID"
    exit 1
fi


echo "===== NVIDIA SMI AFTER ====="
nvidia-smi

echo "===== COMPLETE ====="

echo "===== TEMP PASS POD5 LINK DIRECTORY KEPT FOR DEBUGGING ====="
echo "${pass_pod5_dir}"

rm -f "$PBS_O_WORKDIR/$PBS_JOBID"
