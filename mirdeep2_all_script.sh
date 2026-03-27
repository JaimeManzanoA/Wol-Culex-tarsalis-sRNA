#!/bin/bash
#SBATCH -J mirdeep2
#SBATCH -o mirdeep2-%j.output
#SBATCH -e mirdeep2-%j.err
#SBATCH --nodes=1
#SBATCH --ntasks=8
#SBATCH --mem=64G
#SBATCH --mail-user=jmm9413@psu.edu
#SBATCH --mail-type=ALL
#SBATCH --partition=basic
#SBATCH  -t 24:00:00


module purge
module load anaconda
conda activate mirdeep2

cd /storage/work/jmm9413/virome/trim2

miRDeep2.pl reads.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa reads_vs_genome.arf none ../refs/mosquito_mature_clean.fa none -z all_libraries -a 5
