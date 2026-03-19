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

miRDeep2.pl all_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/all_samples.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -z all_samples -a 5 -c
