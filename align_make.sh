#!/bin/bash
#SBATCH -J align
#SBATCH -o align-%j.output
#SBATCH -e align-%j.err
#SBATCH -N 1
#SBATCH -n 8
#SBATCH --mem-per-cpu=8G
#SBATCH --mail-user=jmm9413@psu.edu
#SBATCH --mail-type=ALL
#SBATCH  -t 48:00:00


module purge
module load anaconda
conda activate bioinfo

cd /scratch/jmm9413/virome

make align SRR=CT-1
make align SRR=CT-2
make align SRR=CT-3
make align SRR=CT-wAlbB-1
make align SRR=CT-wAlbB-2
make align SRR=CT-wAlbB-3
make align SRR=CT-wMel-1
make align SRR=CT-wMel-2
make align SRR=CT-wMel-3