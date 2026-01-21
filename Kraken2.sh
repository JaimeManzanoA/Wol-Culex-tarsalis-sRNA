#!/bin/bash
#SBATCH -J Kraken2
#SBATCH -o Kraken2-%j.output
#SBATCH -e Kraken2-%j.err
#SBATCH -N 1
#SBATCH -n 8
#SBATCH --mem-per-cpu=24G
#SBATCH --mail-user=jmm9413@psu.edu
#SBATCH --mail-type=ALL
#SBATCH  -t 48:00:00


module purge
module load anaconda
conda activate virome

cd /scratch/jmm9413/virome

make Kraken2 SRR=CT-1
make Kraken2 SRR=CT-2
make Kraken2 SRR=CT-3
make Kraken2 SRR=CT-wAlbB-1
make Kraken2 SRR=CT-wAlbB-2
make Kraken2 SRR=CT-wAlbB-3
make Kraken2 SRR=CT-wMel-1
make Kraken2 SRR=CT-wMel-2
make Kraken2 SRR=CT-wMel-3

