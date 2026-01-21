#!/bin/bash
#SBATCH -J Index
#SBATCH -o Index-%j.output
#SBATCH -e Index-%j.err
#SBATCH -N 1
#SBATCH -n 8
#SBATCH --mem-per-cpu=8G
#SBATCH --mail-user=jmm9413@psu.edu
#SBATCH --mail-type=ALL
#SBATCH  -t 5:30:00


module purge
module load anaconda
conda activate virome

cd /scratch/jmm9413/virome


make index ACC=Culex_tarsalis

