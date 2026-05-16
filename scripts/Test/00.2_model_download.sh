#!/bin/bash
# s00.2_model_download
#
# Cameron Brown 16May2026

# Crescent2 script
# Note: this script should be run on a compute node
# qsub s00.2_model_download

# PBS directives
#---------------

#PBS -N s00_2_model_download
#PBS -q gpu_T4
#PBS -l select=1:ncpus=8:ngpus=1:mem=32g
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

container="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/containers/ont_pipeline_v3.0.sif"
models_dir="/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/models"
model_name="dna_r10.4.1_e8.2_400bps_hac@v5.2.0"


# ----------------------------
# SETUP
# ----------------------------

mkdir -p "${models_dir}"


echo "===== NODE ====="
hostname

echo "===== NVIDIA SMI ====="
nvidia-smi

echo "===== DORADO VERSION ====="
apptainer exec --nv \
"${container}" \
dorado --version

echo "===== DOWNLOADING MODEL ====="
apptainer exec --nv \
"${container}" \
dorado download \
--model "${model_name}" \
--models-directory "${models_dir}"

echo "===== CHECKING MODEL DIRECTORY ====="
ls -lh "${models_dir}"

echo "===== COMPLETE ====="

rm -f "$PBS_O_WORKDIR/$PBS_JOBID"

