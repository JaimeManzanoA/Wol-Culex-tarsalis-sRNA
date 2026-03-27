#!/bin/bash
#SBATCH -J mapperpl
#SBATCH -o mapperpl-%j.output
#SBATCH -e mapperpl-%j.err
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

mapper.pl config.txt -d -e -h -i -j -m -l 18 -r 10 -n -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s reads.fa -t reads_vs_genome.arf
