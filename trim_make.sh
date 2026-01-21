#!/bin/bash
#SBATCH -J trim_galore
#SBATCH -o trim_galore-%j.output
#SBATCH -e trim_galore-%j.err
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


make trim SRR=CT-1
make trim SRR=CT-2
make trim SRR=CT-3
make trim SRR=CT-wAlbB-1
make trim SRR=CT-wAlbB-2
make trim SRR=CT-wAlbB-3
make trim SRR=CT-wMel-1
make trim SRR=CT-wMel-2
make trim SRR=CT-wMel-3
