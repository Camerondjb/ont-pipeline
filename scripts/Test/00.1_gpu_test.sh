#!/bin/bash
# s00.1_gpu_test
#
# Cameron Brown 16May2026

#PBS -N s00.1_gpu_test
#PBS -q gpu_T4
#PBS -l select=1:ncpus=8:ngpus=1:mem=32g
#PBS -l walltime=01:00:00
#PBS -j oe
#PBS -m abe
#PBS -M cameron.brown.944@cranfield.ac.uk

cd "$PBS_O_WORKDIR"

set -e

echo "===== NODE ====="
hostname

echo "===== NVIDIA SMI ====="
nvidia-smi

echo "===== APPTAINER GPU TEST ====="

apptainer exec --nv \
"/mnt/beegfs/home/cameron.brown.944/projects/ONT-Pipeline/containers/ont_pipeline_v3.0.sif" \
dorado --help

echo "===== COMPLETE ====="

rm -f "$PBS_O_WORKDIR/$PBS_JOBID"