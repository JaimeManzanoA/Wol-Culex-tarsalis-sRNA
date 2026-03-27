# Exploration of the sRNA profiles in C. tarsalis cells harboring Wolbachia

## Run this in cluster to access the account, or request local computing space

This allows to use the university resources instead more appropriately.

``` 
salloc -N 1 -n 2 --mem-per-cpu=5gb -t 4:00:00


#for a bit more intense work
salloc -N 1 -n 4 --mem-per-cpu=8gb -t 6:00:00

#for alignment
salloc -N 1 -n 8 --mem-per-cpu=8gb -t 6:00:00

ssh -Y jmm9413@submit.hpc.psu.edu
``` 

#####################################
export PATH=$PATH:~/scratch/tools/mirdeep2/bin

## Copy data from previous projects / archival repository

This allows to collect data from the storage

``` 
#!/bin/bash

src="/storage/group/jlr54/default/Sultan_Asad_2022/Wolbachia-culex tarsalis Cell line data/CT-wolbachia small RNA seq data/Small RNA seq data from NYU"
dst="/scratch/jmm9413/virome/reads"

#Use this one for moving them to the work directory 
dst="/storage/work/jmm9413/virome/reads"

mkdir -p "$dst"

# --- CT ---
cp "$src/CT-RM-1_S10_L002_R1_001.fastq.gz" "$dst/CT-1.fastq.gz"
cp "$src/CT-RM-2_S11_L002_R1_001.fastq.gz" "$dst/CT-2.fastq.gz"
cp "$src/CT-RM-3_S12_L002_R1_001.fastq.gz" "$dst/CT-3.fastq.gz"

# --- CT-wAlbB ---
cp "$src/CT-wAlbB-RM-1_S13_L002_R1_001.fastq.gz" "$dst/CT-wAlbB-1.fastq.gz"
cp "$src/CT-wAlbB-RM-2_S14_L002_R1_001.fastq.gz" "$dst/CT-wAlbB-2.fastq.gz"
cp "$src/CT-wAlbB-RM-3_S15_L002_R1_001.fastq.gz" "$dst/CT-wAlbB-3.fastq.gz"

# --- CT-wMel ---
cp "$src/CT-wMel-RM-1_S16_L002_R1_001.fastq.gz" "$dst/CT-wMel-1.fastq.gz"
cp "$src/CT-wMel-RM-2_S17_L002_R1_001.fastq.gz" "$dst/CT-wMel-2.fastq.gz"
cp "$src/CT-wMel-RM-3_S18_L002_R1_001.fastq.gz" "$dst/CT-wMel-3.fastq.gz"

``` 

## Also, copied the refs directory and Makefile from The collaboration with Gerard (archival data in group)

## qc to test the adaptors

``` 
fastqc -o ../ CT-1.fastq.gz
``` 

For the next steps, it is important to prepare a samples.txt file

CT-1
CT-2
CT-3
CT-wAlbB-1
CT-wAlbB-2
CT-wAlbB-3
CT-wMel-1
CT-wMel-2
CT-wMel-3

### Command to modify for unix 

If any script doesn't work in the command line, it is very likely due to the end of line sequence (LF or CRLF). This command helps to fix the problem
```
dos2unix
``` 

## Trim the libraries and QC
Run the script in the cluster
```
sbatch trim_make.sh
``` 
### Run either the parallel script, or the chunk of scripts
```
cat samples.txt | parallel --lb make qc_trim SRR={}

make trim SRR=CT-1
make trim SRR=CT-2
make trim SRR=CT-3
make trim SRR=CT-wAlbB-1
make trim SRR=CT-wAlbB-2
make trim SRR=CT-wAlbB-3
make trim SRR=CT-wMel-1
make trim SRR=CT-wMel-2
make trim SRR=CT-wMel-3

``` 

Now do the qc 
qc_trim
```
cat samples.txt | parallel --lb make qc_trim SRR={}
```
### Index the reference genome
It was already indexed from the directory. See previous readme from jovana and gerard for more info

I used either of these to copy the refs directory from the lab storage.
```
cp -r /storage/home/jmm9413/work/Blasting/refs/refs_culex_tarsalis /scratch/jmm9413/virome/refs

## or
cp -r /storage/group/jlr54/default/Jaime_Manzano/Virome2/refs/refs_culex_tarsalis /scratch/jmm9413/virome/refs
```

#### Also, got the previously established kraken database as well from this other path
```
cp -r /storage/group/jlr54/default/Jaime_Manzano/Virome2/refs/bact_database /scratch/jmm9413/virome/refs
```

### Align the libraries to reference genome. Need to specify each genome for each time I run the script
```
sbatch align_make.sh
```
### Next, align with kraken using the kraken2 script with sbatch. This will help us remove the reads that map to bacteria genome 

```
sbatch kraken2.sh
```

## New contig assembly workflow using the makefile.

### Use virome env!!!!! in the virome directory
```
cat samples.txt | parallel --lb make velvet SRR={}
cat samples.txt | parallel --lb make spades SRR={}
```

### Now, use cdhit env
```
cat samples.txt | parallel --lb make combine_contigs SRR={}
```

Then keep the contigs of 200 or more using bioinfo env
```
cat samples.txt | parallel --lb make split SRR={}
```

####  I ran the blast pipeline to change the names of the contigs to their closest blast hit. Please check the blast R scripts  


###THEN 

################### I moved the content of the folder to a new one callled renamed_contigs

Now align the reads to the contigs. Since there are contigs longer than 200bp in all the samples, I will use the samples.txt, instead of samples_200.txt

cat samples.txt | parallel --lb make profile200 SRR={}

####And split the contigs!
cat samples.txt | parallel --lb make split_sam200 SRR={}

#####Split bams
cat samples.txt | parallel --lb make split_bam SRR={}


##################Copy the plotGeralDistributionPerBaseByReads.pl from the stats folder in the original study (Jasons back up). Make a copy in the current stats folder
####Actually, copy all These
calcDensityPerBase.pl  
calcDistributionPerBaseSumStrand_publication.R  
calcDistributionPerBase_publication.R  
calcDistributionPerBase_publication_zoom_piRNAs.R  
plotGeralDistributionPerBaseByReads.pl  
test_bioperl.pl

####Also copy the most current makefile there. 

#####Use this script to get the profiles 
#############Activate stats env
conda activate /storage/home/jmm9413/micromamba/envs/stats

ls ../sam200/CT-1/ | parallel --lb make -f ../Makefile stats200 SRR=CT-1 CONT200={}
ls ../sam200/CT-2/ | parallel --lb make -f ../Makefile stats200 SRR=CT-2 CONT200={}
ls ../sam200/CT-3/ | parallel --lb make -f ../Makefile stats200 SRR=CT-3 CONT200={}

ls ../sam200/CT-wAlbB-1/ | parallel --lb make -f ../Makefile stats200 SRR=CT-wAlbB-1 CONT200={}
ls ../sam200/CT-wAlbB-2/ | parallel --lb make -f ../Makefile stats200 SRR=CT-wAlbB-2 CONT200={}
ls ../sam200/CT-wAlbB-3/ | parallel --lb make -f ../Makefile stats200 SRR=CT-wAlbB-3 CONT200={}

ls ../sam200/CT-wMel-1/ | parallel --lb make -f ../Makefile stats200 SRR=CT-wMel-1 CONT200={}
ls ../sam200/CT-wMel-2/ | parallel --lb make -f ../Makefile stats200 SRR=CT-wMel-2 CONT200={}
ls ../sam200/CT-wMel-3/ | parallel --lb make -f ../Makefile stats200 SRR=CT-wMel-3 CONT200={}


####copy profiles in pdf into a profiles folder

mkdir -p profiles
cp /scratch/jmm9413/virome/stats/sam200/*/*distribution_by_reads.pdf /scratch/jmm9413/virome/profiles/

### In the folder profiles, use 

ls *.pdf > profiles.csv

To create a csv file with a list of them. The idea is to facilitate selection.

#####I need to have a file with all contigs. Go to renamed_contigs directory and use
cat *_renamed.fasta > renamed_contigs.fasta

###Now I download it and place it in the profiles folder of my desktop windows

####Processed the contigs using R (in the profiles folder in windows) I moved the product document (curated_contigs.fasta) to the virome directory
####Now I proceed with cd-hit to remove redundancy

####Need cdhit env 
conda activate cdhit 

cd-hit -i curated_contigs.fasta -o non_redundant_contigs.fasta -c 0.90 -aS 0.90


Result: 
jmm9413@p-sc-2369 ~/scratch/virome
$ seqkit stats curated_contigs.fasta non_redundant_contigs.fasta
file                         format  type  num_seqs  sum_len  min_len  avg_len  max_len
curated_contigs.fasta        FASTA   DNA        150   55,825      200    372.2      991
non_redundant_contigs.fasta  FASTA   DNA         73   28,000      200    383.6      991

#############Now I have to do the coocurrence graphs 

#Need to create an build first 
bowtie2-build non_redundant_contigs.fasta non_redundant_contigs.fasta


Now I need to map all my reads to them 

cat samples.txt | parallel --lb make coocurrence SRR={}


#######################Now I need to count the mapped reads. But I need to create an annotation file from my contigs for that

seqkit fx2tab -l -n -i non_redundant_contigs.fasta > contig_lengths.txt

awk 'BEGIN {OFS="\t"} {print $1, ".", "contig", 1, $2, ".", "+", ".", "gene_id \"" $1 "\";"}' contig_lengths.txt > non_redundant_contigs.gtf

############Use with stats environment (will count the reads)
conda activate /storage/home/jmm9413/micromamba/envs/stats
###############Use bioinfo instead 
featureCounts -F GTF -t contig -a non_redundant_contigs.gtf -o counts.txt co_sam/co_bam/CT-1.bam co_sam/co_bam/CT-2.bam co_sam/co_bam/CT-3.bam co_sam/co_bam/CT-wAlbB-1.bam co_sam/co_bam/CT-wAlbB-2.bam co_sam/co_bam/CT-wAlbB-3.bam co_sam/co_bam/CT-wMel-1.bam co_sam/co_bam/CT-wMel-2.bam co_sam/co_bam/CT-wMel-3.bam

####Then I downloaded the counts files and used the RPKM R script

This are the samples used for each group of contigs 

cluster_1 -> all 
cluster_2 -> all 
cluster_3 -> all but CT-wMel-1.bam 
cluster_4 -> all
cluster_5 -> all 

###################Take the contig cluster files and place them along with the Makefile into NA_ba directory 

##############In case I forgot to run (for instance, when I previously did the contig assembly). I have to use this 

cat samples.txt | parallel --lb make filtering SRR={}
make cluster_all

Now I need to combine the output files from clusters and use cd-hit on them.

Then remove contigs shorter than 300.

Use this in virome folder
cat extended_contigs/*/contigs.fasta > final_contigs/contigs.fasta

then use cd-hit

cd-hit-est -i final_contigs/contigs.fasta -o final_contigs/contigs2.fasta -c 0.95 -n 10

###Finally, reduce the number of the contigs to only the ones with >200 bp
####Use bioinfo environment 

seqtk seq -L 200 final_contigs/contigs2.fasta > final_contigs/contigs_final.fasta

###sort them by size
seqkit sort -l -r final_contigs/contigs_final.fasta > final_contigs/contigs_final_sorted.fasta 


#########Viruses selected from the blast results

Calbertado virus isolate CALper polyprotein gene    KX669689.1  CALper isolate
Culex narnavirus 1 strain CxNV1                      MK628543.1 Reference genome
American nodavirus pp9ad                    ##It most likely is Flock house virus
phasivirus phasiense isolate 19-7282-1      L 	NC_038262.1  M 	NC_038261.1   S    	NC_038263.1     Reference genome
Anopheles gambiae densonucleosis virus          NC_011317.1              Reference genome
Flock house virus isolate IP-VIA-022011      ##segment 1 and 2  NC_004146.1   	NC_004144.1   Reference genome
Culex pipiens pallens densovirus strain JZ-16  #########It is anopheles gambiae densonucleosis virus 

#######################Recover files from oldscratch


cp -r /oldscratch/jmm9413/virome /scratch/jmm9413

wget -O refs/Wuhan_Mosquito_Virus_6.fa.gz https://ftp.ncbi.nlm.nih.gov/genomes/all/GCA/031/525/425/GCA_031525425.1_ASM3152542v1/GCA_031525425.1_ASM3152542v1_genomic.fna.gz

### NOTE: Made a back up copy in the work directory (It did not include the reads and refs directories since they are very heavy and I had other back ups of those)

## Index the reference_viruses.fa file, and align to the prepared reads
```
make index ACC=reference_viruses
cat samples.txt | parallel --lb make coocurrence_final SRR={}

```
### Prepare custom gtf file and run featurecounts
```
seqkit fx2tab -l -n -i refs/reference_viruses.fa > refs/refs_lengths.txt
awk 'BEGIN {OFS="\t"} {print $1, ".", "contig", 1, $2, ".", "+", ".", "gene_id \"" $1 "\";"}' refs/refs_lengths.txt > refs/reference_viruses.gtf

featureCounts -F GTF -t contig -a refs/reference_viruses.gtf -o refs/counts.txt co_sam2/co_bam/CT-1.bam co_sam2/co_bam/CT-2.bam co_sam2/co_bam/CT-3.bam co_sam2/co_bam/CT-wAlbB-1.bam co_sam2/co_bam/CT-wAlbB-2.bam co_sam2/co_bam/CT-wAlbB-3.bam co_sam2/co_bam/CT-wMel-1.bam co_sam2/co_bam/CT-wMel-2.bam co_sam2/co_bam/CT-wMel-3.bam

```
The resulting counts.txt was used as input for the script RPKM2 in R, in order to get a heatmap of viral coocurrence in each cell culture sample

## Index viral reference genomes, and align samples to each genome independently to prepare sRNA profiles

Before starting, we need to create a viruses.txt file in the virome directory, which will include a list of the referenge genomes name files without the .fa termination. It will serve for using parallel calls.
```
cat viruses.txt | parallel --lb make index ACC={}


```

Now lets prepare the code for the alignment.


### Alignment required for sRNA profiling of viruses
```
make coocurrence_all ACC=reference_viruses
```
### Remove all secondary and chimeric alignments
```
samtools view -h -F 256 -F 2048 viruses/all.sam > viruses/all_filtered.sam
samtools view -bS viruses/all_filtered.sam > viruses/all_filtered.bam
samtools sort viruses/all_filtered.bam -o viruses/all_filtered.bam
samtools index viruses/all_filtered.bam

```

### Split sam files
Run this code in viruses directory
```
mkdir -p split

for contig in $(samtools view -H all_filtered.bam | grep '^@SQ' | awk '{print $2}' | cut -d ':' -f 2); do samtools view -h all_filtered.bam $contig > split/${contig}.sam; done

```
Then, go to viruses/split directory and change the names of the sam files respectively (their current name wouldm be the heading og the viral genome/accession code). We should use the same names as in the viruses.txt file.

calbertado_virus
culex_narnavirus_1
densovirus
FHV_1
FHV_2
PCLV_L
PCLV_M
PCLV_S

### Create the sRNA profiles for each virus. 
Go to stats folder 
Use stats directory 

```
conda deactivate

conda activate /storage/home/jmm9413/micromamba/envs/stats

make -f ../Makefile stats_virus2 SRR=calbertado_virus
make -f ../Makefile stats_virus2 SRR=culex_narnavirus_1
make -f ../Makefile stats_virus2 SRR=densovirus
make -f ../Makefile stats_virus2 SRR=FHV_1
make -f ../Makefile stats_virus2 SRR=FHV_2
make -f ../Makefile stats_virus2 SRR=PCLV_L
make -f ../Makefile stats_virus2 SRR=PCLV_M
make -f ../Makefile stats_virus2 SRR=PCLV_S

```
## Profiles per cell type
The previous code works perfectly to know the overall sRNA profiles. In this case, we require to separate the profiles for each cell type, so we have to align each cell type libraries separately. The code modifications are the following:

```
make coocurrence_type ACC=reference_viruses TYPE=CT
make coocurrence_type ACC=reference_viruses TYPE=CT-wMel
make coocurrence_type ACC=reference_viruses TYPE=CT-wAlbB

make bam_type TYPE=CT
make bam_type TYPE=CT-wMel
make bam_type TYPE=CT-wAlbB

mkdir -p split_CT
for contig in $(samtools view -H CT_filtered.bam | grep '^@SQ' | awk '{print $2}' | cut -d ':' -f 2); do samtools view -h CT_filtered.bam $contig > split_CT/${contig}.sam; done

mkdir -p split_CT-wMel
for contig in $(samtools view -H CT-wMel_filtered.bam | grep '^@SQ' | awk '{print $2}' | cut -d ':' -f 2); do samtools view -h CT-wMel_filtered.bam $contig > split_CT-wMel/${contig}.sam; done

mkdir -p split_CT-wAlbB
for contig in $(samtools view -H CT-wAlbB_filtered.bam | grep '^@SQ' | awk '{print $2}' | cut -d ':' -f 2); do samtools view -h CT-wAlbB_filtered.bam $contig > split_CT-wAlbB/${contig}.sam; done

```
Remember to change the names of the .sam accordingly in each of the split directories. Then run the new code for sRNA profiles depending on the treatments.

Script to do it quickly (use in each of the split directories)

```
mv -i KX669689.1_Calbertado.sam calbertado_virus.sam
mv -i MK628543.1_Culex_narnavirus.sam culex_narnavirus_1.sam
mv -i NC_011317.1_Anopheles.sam densovirus.sam
mv -i NC_004146.1_Flock1.sam FHV_1.sam
mv -i NC_004144.1_Flock2.sam FHV_2.sam
mv -i NC_038262.1_PhasiL.sam PCLV_L.sam
mv -i NC_038261.1_PhasiM.sam PCLV_M.sam
mv -i NC_038263.1_PhasiS.sam PCLV_S.sam
```

Now we reached the final step of getting the general sRNA profiles, and the ones for each cell type. We just need to call out the stats_virus2 and stats_virus_type script from the makefile

Remember to go to stats directory, and use stats directory 

```
conda deactivate
conda activate /storage/home/jmm9413/micromamba/envs/stats
```
### General
```
make -f ../Makefile stats_virus2 SRR=calbertado_virus
make -f ../Makefile stats_virus2 SRR=culex_narnavirus_1
make -f ../Makefile stats_virus2 SRR=densovirus
make -f ../Makefile stats_virus2 SRR=FHV_1
make -f ../Makefile stats_virus2 SRR=FHV_2
make -f ../Makefile stats_virus2 SRR=PCLV_L
make -f ../Makefile stats_virus2 SRR=PCLV_M
make -f ../Makefile stats_virus2 SRR=PCLV_S

```

### CT
```
make -f ../Makefile stats_virus_type SRR=calbertado_virus TYPE=CT
make -f ../Makefile stats_virus_type SRR=culex_narnavirus_1 TYPE=CT
make -f ../Makefile stats_virus_type SRR=densovirus TYPE=CT
make -f ../Makefile stats_virus_type SRR=FHV_1 TYPE=CT
make -f ../Makefile stats_virus_type SRR=FHV_2 TYPE=CT
make -f ../Makefile stats_virus_type SRR=PCLV_L TYPE=CT
make -f ../Makefile stats_virus_type SRR=PCLV_M TYPE=CT
make -f ../Makefile stats_virus_type SRR=PCLV_S TYPE=CT

```

### CT-wAlbB
```
make -f ../Makefile stats_virus_type SRR=calbertado_virus TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=culex_narnavirus_1 TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=densovirus TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=FHV_1 TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=FHV_2 TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=PCLV_L TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=PCLV_M TYPE=CT-wAlbB
make -f ../Makefile stats_virus_type SRR=PCLV_S TYPE=CT-wAlbB

```

### CT-wMel
```
make -f ../Makefile stats_virus_type SRR=calbertado_virus TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=culex_narnavirus_1 TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=densovirus TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=FHV_1 TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=FHV_2 TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=PCLV_L TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=PCLV_M TYPE=CT-wMel
make -f ../Makefile stats_virus_type SRR=PCLV_S TYPE=CT-wMel

```
Lets create a new directory called profiles_viruses

```
mkdir -p profiles_viruses
mkdir -p profiles_viruses/CT
mkdir -p profiles_viruses/CT-wAlbB
mkdir -p profiles_viruses/CT-wMel

cp viruses/split/*/*Geral_base_distribution_by_reads.pdf profiles_viruses
cp viruses/split_CT/*/*Geral_base_distribution_by_reads.pdf profiles_viruses/CT
cp viruses/split_CT-wAlbB/*/*Geral_base_distribution_by_reads.pdf profiles_viruses/CT-wAlbB
cp viruses/split_CT-wMel/*/*Geral_base_distribution_by_reads.pdf profiles_viruses/CT-wMel


```
















####New align with shortstack ?? It is special for sRNA handling. It will be connected to miRDeep2. 

I will try to Install pear, shortstack and miRDeep2 in virome env

```
conda install bioconda::pear
conda install bioconda::shortstack
conda install bioconda::mirdeep2

```

Now do the trimming (this part goes after using the "trim" in the makefile)

``` 
make trim2 SRR=CT-1
make trim2 SRR=CT-2
make trim2 SRR=CT-3
make trim2 SRR=CT-wAlbB-1
make trim2 SRR=CT-wAlbB-2
make trim2 SRR=CT-wAlbB-3
make trim2 SRR=CT-wMel-1
make trim2 SRR=CT-wMel-2
make trim2 SRR=CT-wMel-3

```
Now align using align2. But first we need to get the references. In my case I had them pre indexed, so I just retrieved them from my database

```
cp -r /storage/group/jlr54/default/Jaime_Manzano/Virome2/refs/refs_culex_tarsalis /storage/work/jmm9413/virome/refs/

make align2 SRR=CT-1
make align2 SRR=CT-2
make align2 SRR=CT-3
make align2 SRR=CT-wAlbB-1
make align2 SRR=CT-wAlbB-2
make align2 SRR=CT-wAlbB-3
make align2 SRR=CT-wMel-1
make align2 SRR=CT-wMel-2
make align2 SRR=CT-wMel-3

```
## Nevermind, I don't need to align before using mapper2.pl (it will align anyway)
## Skip this
So, CT-1_R1.fastq.gz is corrupted. From now on I will only use R2 from this sample for the analyses 
Ran the pear makefile for merging R1 and R2. In the case of CT-1, I kept the R2 since R1 was corrupted. I changed the name to R2 for more smooth analyses.

I have to install miRDeep2 manually from the github site

make col SRR=CTA2

########################################################Use this everytime I wanna use the miRDee2 scripts 

export PATH=$PATH:~/scratch/tools/mirdeep2/bin

This wont be possible in the Makefile. So lets do it manually 

CT-1                   CTA
CT-2                   CTB
CT-3                   CT3
CT-wAlbB-1             WAA
CT-wAlbB-2             WAB
CT-wAlbB-3             WAC
CT-wMel-1              MEA
CT-wMel-2              MEB
CT-wMel-3              MEC

############Processing fastq into .fa 

seqkit fq2fa CT-1.assembled.fastq -o CT-1.fa
seqkit fq2fa CT-2.assembled.fastq -o CT-2.fa
seqkit fq2fa CT-3.assembled.fastq -o CT-3.fa
seqkit fq2fa CT-wAlbB-1.assembled.fastq -o CT-wAlbB-1.fa
seqkit fq2fa CT-wAlbB-2.assembled.fastq -o CT-wAlbB-2.fa
seqkit fq2fa CT-wAlbB-3.assembled.fastq -o CT-wAlbB-3.fa
seqkit fq2fa CT-wMel-1.assembled.fastq -o CT-wMel-1.fa
seqkit fq2fa CT-wMel-2.assembled.fastq -o CT-wMel-2.fa
seqkit fq2fa CT-wMel-3.assembled.fastq -o CT-wMel-3.fa



It has to be used in the merged_reads directory 

collapse_reads_md.pl CT-2.fa CTB > CT-2.merged.fa

collapse_reads_md.pl CT-1.fa CTA > CT-1.merged.fa
collapse_reads_md.pl CT-2.fa CTB > CT-2.merged.fa
collapse_reads_md.pl CT-3.fa CT3 > CT-3.merged.fa
collapse_reads_md.pl CT-wAlbB-1.fa WAA > CT-wAlbB-1.merged.fa
collapse_reads_md.pl CT-wAlbB-2.fa WAB > CT-wAlbB-2.merged.fa
collapse_reads_md.pl CT-wAlbB-3.fa WAC > CT-wAlbB-3.merged.fa
collapse_reads_md.pl CT-wMel-1.fa MEA > CT-wMel-1.merged.fa
collapse_reads_md.pl CT-wMel-2.fa MEB > CT-wMel-2.merged.fa
collapse_reads_md.pl CT-wMel-3.fa MEC > CT-wMel-3.merged.fa

## Until here

### First build the index with bowtie (in the refs directory)

```
bowtie-build Culex_tarsalis.fa Culex_tarsalis
``` 

## Remember to install the mirdeep2
For this, I need to create an environment called mirdeep2

```
conda create -n mirdeep2
conda activate mirdeep2
mamba install mirdeep2
mamba update mirdeep2
```
## Then map. Do not use the makefile. Run this command in the trim2 directory
#### Mapper doesnt accept reads smaller than 17bp. Make sure to clean them.

```
# Alternatively, I will only run the mirdeep2 pipeline once (for discovery of miRNA), so I also need to map to a merged file

cat *.fastq > all_samples.fastq

mapper.pl all_samples.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s all_collapsed.fa -t ../arf/all_samples.arf



mapper.pl CT-1_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-1_collapsed.fa -t ../arf/CT-1.arf
mapper.pl CT-2_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-2_collapsed.fa -t ../arf/CT-2.arf
mapper.pl CT-3_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-3_collapsed.fa -t ../arf/CT-3.arf
mapper.pl CT-wAlbB-1_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wAlbB-1_collapsed.fa -t ../arf/CT-wAlbB-1.arf
mapper.pl CT-wAlbB-2_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wAlbB-2_collapsed.fa -t ../arf/CT-wAlbB-2.arf
mapper.pl CT-wAlbB-3_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wAlbB-3_collapsed.fa -t ../arf/CT-wAlbB-3.arf
mapper.pl CT-wMel-1_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wMel-1_collapsed.fa -t ../arf/CT-wMel-1.arf
mapper.pl CT-wMel-2_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wMel-2_collapsed.fa -t ../arf/CT-wMel-2.arf
mapper.pl CT-wMel-3_trimmed.fastq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wMel-3_collapsed.fa -t ../arf/CT-wMel-3.arf

```

### Download ref hairpins and miRNA from miRbase 

```
# In refs directory
wget https://mirbase.org/download/mature.fa
wget https://mirbase.org/download/hairpin.fa
#Filter only the available mosquito information
seqkit grep -r -n -p '^aga-' -p '^aae-' -p '^cqu-' mature.fa > mosquito_mature.fa
seqkit grep -r -n -p '^aga-' -p '^aae-' -p '^cqu-' hairpin.fa > mosquito_hairpin.fa

```
Also.... I need to remove spaces from my reference genome.fa file...... and re do the bowtie index.... and mapper... :(  !!!!               )
```
# In virome directory
awk '/^>/ {print $1; next} {print}' refs/refs_culex_tarsalis/Culex_tarsalis.fa > refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa

# Check results
grep '^>' refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa | head

# Build index
bowtie-build refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa refs/refs_culex_tarsalis/Culex_tarsalis_clean

# Run mapper.pl

mapper.pl CT-1_trimmed_trimmed.fq -e -h -i -j -m -l 18 -r 10 -n -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-1_collapsed.fa -t ../arf/CT-1.arf


mapper.pl CT-1_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-1_collapsed.fa -t ../arf/CT-1.arf


mapper.pl CT-2_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-2_collapsed.fa -t ../arf/CT-2.arf
mapper.pl CT-3_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-3_collapsed.fa -t ../arf/CT-3.arf
mapper.pl CT-wAlbB-1_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wAlbB-1_collapsed.fa -t ../arf/CT-wAlbB-1.arf
mapper.pl CT-wAlbB-2_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wAlbB-2_collapsed.fa -t ../arf/CT-wAlbB-2.arf
mapper.pl CT-wAlbB-3_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wAlbB-3_collapsed.fa -t ../arf/CT-wAlbB-3.arf
mapper.pl CT-wMel-1_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wMel-1_collapsed.fa -t ../arf/CT-wMel-1.arf
mapper.pl CT-wMel-2_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wMel-2_collapsed.fa -t ../arf/CT-wMel-2.arf
mapper.pl CT-wMel-3_trimmed_trimmed.fq -e -h -j -m -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s CT-wMel-3_collapsed.fa -t ../arf/CT-wMel-3.arf

```

```
# Clean the reference files, they cant have white spaces
sed 's/^\(>[^ ]*\).*/\1/' ../refs/mosquito_hairpin.fa > ../refs/mosquito_hairpin_clean.fa
sed 's/^\(>[^ ]*\).*/\1/' ../refs/mosquito_mature.fa > ../refs/mosquito_mature_clean.fa
```

### Now we can run the miRDeep.pl 

```
#Use this one if running it a single time in a merged (pooled) file
miRDeep2.pl all_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/all_samples.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -z all_samples -a 5 -c


miRDeep2.pl all_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-1.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-1 -a 5


miRDeep2.pl CT-1_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-1.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-1
miRDeep2.pl CT-2_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-2.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-2
miRDeep2.pl CT-3_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-3.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-3
miRDeep2.pl CT-wAlbB-1_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-wAlbB-1.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-wAlbB-1
miRDeep2.pl CT-wAlbB-2_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-wAlbB-2.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-wAlbB-2
miRDeep2.pl CT-wAlbB-3_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-wAlbB-3.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-wAlbB-3
miRDeep2.pl CT-wMel-1_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-wMel-1.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-wMel-1
miRDeep2.pl CT-wMel-2_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-wMel-2.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-wMel-2
miRDeep2.pl CT-wMel-3_collapsed.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa ../arf/CT-wMel-3.arf ../refs/mosquito_mature_clean.fa none ../refs/mosquito_hairpin_clean.fa -t cta -z CT-wMel-3

```

miRDeep2.pl ../merged_reads/CT-2.merged.fa Culex_tarsalis_clean.fa ../arf/CT-2.arf ../refs/mature_cqu.fa ../refs/mature.fa ../refs/hairpin_cqu.fa -t cta > ../mirna/CT-2_mirdeep2.log 2>&1


I have to clean the fasta files. only one word in the header is allowed.!!!!

sed 's/^\(>[^ ]*\).*/\1/' ../refs/hairpin_cqu.fa > ../refs/hairpin_cqu_clean.fa
sed 's/^\(>[^ ]*\).*/\1/' ../refs/hairpin.fa > ../refs/hairpin_clean.fa

### I encounter an efficiency problem, so now I have to go back to the trimming step and keep only sequences 18-30nt long
Lets go back for a moment and change accordingly
```
#Modify files product of original trimming
zcat trim/CT-1_trimmed.fastq.gz | awk 'NR%4==1{h=$0} NR%4==2{s=$0} NR%4==3{p=$0} NR%4==0{q=$0; if(length(s)>=18 && length(s)<=30) print h"\n"s"\n"p"\n"q}' | gzip > trim/CT-1_trimmed2.fastq.gz




```
I need to modify the cutadapt script.... Lets make it as trim2. The older script will be kept just as record and eventually deleted when the new pipeline works

cutadapt -j 8 -q 20 -e 0.1 --trimmed-only -a AGATCGGAAGAGC -m 18 -M 30 -o trim2/$(SRR)_trimmed.fastq.gz reads/$(SRR).fastq.gz


# New approach, map everything at the same time using the built flags in mirdeep2


# Run mapper.pl and mirdeep2.pl in all the samples at the same time (recomemded by the author (?))

mapper.pl config.txt -d -e -h -i -j -m -l 18 -r 10 -n -p ../refs/refs_culex_tarsalis/Culex_tarsalis_clean -s reads.fa -t reads_vs_genome.arf

### This is how the config.tct file looks like



CT-1_trimmed.fastq ct1
CT-3_trimmed.fastq ct2
CT-2_trimmed.fastq ct3
CT-wMel-1_trimmed.fastq wm1
CT-wMel-2_trimmed.fastq wm2
CT-wMel-3_trimmed.fastq wm3
CT-wAlbB-1_trimmed.fastq wa1
CT-wAlbB-2_trimmed.fastq wa2
CT-wAlbB-3_trimmed.fastq wa3

## mirdeep2 script

miRDeep2.pl reads.fa ../refs/refs_culex_tarsalis/Culex_tarsalis_clean.fa reads_vs_genome.arf none ../refs/mosquito_mature_clean.fa none -z all_libraries -a 5






















# Clean mature miRNAs
sed 's/^\(>[^ ]*\).*/\1/' ../refs/mature_cqu.fa > ../refs/mature_cqu_clean.fa
sed 's/^\(>[^ ]*\).*/\1/' ../refs/mature.fa > ../refs/mature_clean.fa

Use this for extracting the data you need 

seqkit grep -r -p "cqu" ../refs/hairpin_clean.fa -o ../refs/hairpin_cqu_clean.fa

miRDeep2.pl ../merged_reads/CT-2.merged.fa Culex_tarsalis_clean.fa ../arf/CT-2.arf ../refs/mature_cqu_clean.fa ../refs/hairpin_cqu_clean.fa -t cta > ../mirna/CT-2_mirdeep2.log 2>&1

miRDeep2.pl ../merged_reads/CT-2.merged.fa ../refs/Culex_tarsalis_clean.fa ../arf/CT-2.arf none ../refs/mature_cqu_clean.fa ../refs/hairpin_cqu_clean.fa -t cta > ../mirna/CT-2_mirdeep2.log 2>&1


miRDeep2.pl ../merged_reads/CT-1.merged.fa ../refs/Culex_tarsalis_clean.fa ../arf/CT-1.arf none none none -t cta > ../mirna/CT-1_mirdeep2.log 2>&1


hairpin_clean.fa

grep -A1 "^>cqu" hairpin_clean.fa > hairpin_cqu_clean.fa

seqkit seq -m 17 -g -v CT-2.merged.fa > CT-2.merged.filtered.fa

miRDeep2.pl ../merged_reads/CT-2.merged.filtered.fa ../refs/Culex_tarsalis_clean.fa ../arf/CT-2.arf none ../refs/mature_cqu_clean.fa ../refs/hairpin_cqu_clean.fa -t cta > ../mirna/CT-2_mirdeep2.log 2>&1






Important: I ran the mirdeep2 pipeline in the pooled fastq files for the purpose of miRNA discovery. I ran one without randfold (-c ; mirna_results_16_03_2026_t_14_21_14all_samples) and one with it (run_16_03_2026_t_16_00_34all_samples).  