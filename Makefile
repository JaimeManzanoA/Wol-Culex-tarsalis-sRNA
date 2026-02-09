# Makefile for QC process

# Variables
SRR = KWNR_S148_L002_R1_001
ACC = Culex_tarsalis
REF = refs/$(ACC).fa
REF1 = refs/refs_culex_tarsalis/$(ACC).fa
GFF = refs/$(ACC).gff
GTF = refs/$(ACC).gtf
R1 = trim/$(SRR)_trimmed.fastq.gz
R2 = trim2/$(SRR)_trimmed.fastq.gz
BAM = bam/$(SRR).bam
BAM2 = bam2/$(SRR).bam
NA1 = NA_Cu/$(SRR)_unmapped.fq.gz
NA2 = NA_ba/$(SRR)_unmapped.fq.gz
CONT200 = contigs200.fa
VIR = viruses
CON = viruses/phylo/MA/$(VIR)
MOD = model
TYPE = CT

#######Name of the samples for contig assembly


V1 = KWNR_S148_unmapped_trimmed.fq.gz
V2 = P10_S8_unmapped_trimmed.fq.gz
V3 = P11_S13_unmapped_trimmed.fq.gz
V4 = P12_S9_unmapped_trimmed.fq.gz
V5 = P13_S14_unmapped_trimmed.fq.gz
V6 = P14_S10_unmapped_trimmed.fq.gz
V7 = P15_S15_unmapped_trimmed.fq.gz
V8 = P16_S16_unmapped_trimmed.fq.gz
V9 = P17_S17_unmapped_trimmed.fq.gz
V10 = P1_S45_unmapped_trimmed.fq.gz
V11 = P2_S46_unmapped_trimmed.fq.gz
V12 = P3_S47_unmapped_trimmed.fq.gz
V13 = P4_S4_unmapped_trimmed.fq.gz
V14 = P5_S11_unmapped_trimmed.fq.gz
V15 = P6_S5_unmapped_trimmed.fq.gz
V16 = P7_S6_unmapped_trimmed.fq.gz
V17 = P8_S7_unmapped_trimmed.fq.gz
V18 = P9_S12_unmapped_trimmed.fq.gz



#For the run of the reads that did not align to the reference genome


# number of reads
N = 100000

# Targets and rules
all: folders genome index trim align 
init: folders index 
run: trim align report 


#make all the folders
folders: 
	mkdir -p refs
	mkdir -p trim
	mkdir -p trim2
	mkdir -p reads
	mkdir -p bam
	mkdir -p bam2
	mkdir -p vcf
	mkdir -p merged
	mkdir -p fastqc
	mkdir -p qc_trim
	mkdir -p qc_trim2
	mkdir -p NA_Cu
	mkdir -p NA_Cu2
	mkdir -p NA_ba
	mkdir -p contigs
	mkdir -p contigs_trial
	mkdir -p renamed_contigs
	mkdir -p velvet_output
	mkdir -p sam50
	mkdir -p sam200
	mkdir -p combined_output
	mkdir -p extended_contigs
	mkdir -p stats
	mkdir -p profiles
	mkdir -p final_contigs

#quality check of reads with fastqc
fastqc: folders
	fastqc -o fastqc/ reads/$(SRR).fastq.gz

#report of the quality check from all samples
report: fastqc
	multiqc fastqc/ -o fastqc/

###NOTE
#trimming and qc with trim_galore. Trims for general use. Removed reads with less than 15 bp. I need to map the reads
#to the reference genome of Culex tarsalis. After that, I will do a de novo assembly, only with the reads that did 
#not align to the reference genome. But before that step, I need to trim them to 20 bp and max 30 bp.
trim: folders	
	cutadapt -j 8 --minimum-length=15 -e 0.1 --trimmed-only -a AGATCGGAAGAGC -o trim/$(SRR)_trimmed.fastq.gz reads/$(SRR).fastq.gz

#OLD version!!!   :     trim_galore -o trim/ -j 8 --gzip --length 15 reads/$(SRR).fastq.gz



#these are gonna be the ones for alignment to contigs. I should o this in the UMMAPED reads.
trim2: folders	
	zcat NA_ba/$(SRR)_unmapped.fq.gz | awk '{if(NR%4==1) id=$$0; else if(NR%4==2) {seq=$$0; l=length($$0)} else if(NR%4==3) plus=$$0; else if(NR%4==0) {q=$$0; if(l>=15 && l<=30) {print id; print seq; print plus; print q}}}' > trim2/$(SRR).fq
	gzip trim2/$(SRR).fq
#trim_galore -o trim2/ -j 4 --gzip --length 20 --max_length 30 NA_Cu/$(SRR)_unmapped.fq.gz

#qc of the trimmed reads
qc_trim: folders
	fastqc -o qc_trim/ $(R1)
#	fastqc -o qc_trim2/ $(R2)

#report of the quality check from trimmed reads of all samples
report_trim: qc_trim
	multiqc qc_trim/ -o qc_trim/
#	multiqc qc_trim2/ -o qc_trim2/

# build the index for the reference genome
###Remove the 1 from REF after finishing with the culex genome. If need to index culex genome, then use REF1
index:
	@echo "# bowtie2-build index for the reference genome $(REF)"
	bowtie2-build $(REF) $(REF)
	@echo "# Build index for the reference genome $(REF)"
	samtools faidx $(REF)

# align the reads to the reference genome, the ones in # are for creating the BAM file. Modify as needed. -p 8 means 8 cores
#align:
#	bowtie2 -t -p 8 -q --mm -N 0 -x $(REF) -U $(R1) | \
 #   samtools view -bS - > $(BAM)
#	samtools view -b -f 4 $(BAM) | bedtools bamtofastq -i - -fq - | gzip -c > $(NA1)

align:
	bowtie2 -t -p 8 -q --mm -N 0 -x $(REF1) -U $(R1) | samtools view -bS - > $(BAM)
	samtools view -b -f 4 $(BAM) > bam/$(SRR)_unmapped.bam
	samtools fastq bam/$(SRR)_unmapped.bam > NA_Cu/$(SRR)_unmapped.fq
	gzip NA_Cu/$(SRR)_unmapped.fq

#rm bam/$(SRR)_unmapped.bam

################################Must delete later, it is just for testing the library sizes.
align2:
	bowtie2 -t -p 8 -q --mm -N 0 -x $(REF1) -U $(R1) | samtools view -bS - > $(BAM)
	samtools view -b -f 4 $(BAM) > bam/$(SRR)_unmapped.bam
	bedtools bamtofastq -i bam/$(SRR)_unmapped.bam -fq NA_Cu2/$(SRR)_unmapped.fq
	gzip NA_Cu2/$(SRR)_unmapped.fq

#rm bam/$(SRR)_unmapped.bam
######Need to change this in the align script, but for now I keep it separate. The important is that this one works.!!   It is changed now!! :D
create:
	samtools fastq bam/$(SRR)_unmapped.bam > NA_Cu2/$(SRR)_unmapped.fq
	gzip NA_Cu2/$(SRR)_unmapped.fq
#####################Use kraken to map reads to bacteria genome. Better to follow the instructions in the Readme file
bacteria_download:
	kraken2-build --download-taxonomy --db kraken/bact_database
	kraken2-build --download-library bacteria --db kraken/bact_database

Kraken2_build:
	kraken2-build --build --db refs/bact_database --threads 13 --kmer-len 17 --minimizer-len 12 --minimizer-spaces 3

Kraken2:
	kraken2 --db refs/bact_database --threads 8 --unclassified-out NA_ba/$(SRR)_unmapped.fq --report NA_ba/$(SRR)_report.txt --gzip-compressed $(NA1)
	gzip NA_ba/$(SRR)_unmapped.fq


#I will do a de novo assembly with all my reads (paired, V1R2 and etc) 

#Correct the code to run the assembly, using trinity V#R# as input
#For individual sample assembly
#	Trinity --seqType fq \
        --single $(R2) \
        --output $(SRR) \
        --max_memory 360G \
        --CPU 45 --trimmomatic --KMER_SIZE 15 --min_kmer_cov 2 --min_contig_length 50
#####virome environment
velvet:
	zcat NA_ba/$(SRR)_unmapped.fq.gz | awk '{if(NR%4==1) id=$$0; else if(NR%4==2) {seq=$$0; l=length($$0)} else if(NR%4==3) plus=$$0; else if(NR%4==0) {q=$$0; if(l>=20 && l<=30) {print id; print seq; print plus; print q}}}' > NA_ba/$(SRR)_filtered_reads.fq
	mkdir -p velvet_output/$(SRR)
	velveth velvet_output/$(SRR) 15 -fastq -short NA_ba/$(SRR)_filtered_reads.fq
	velvetg velvet_output/$(SRR) -min_contig_lgth 200

###Run metaspades in the NA_ba folder, then merge the contigs of metaspades and velvet. To finally filter out redundant contigs wit CD-HIT
###P9, P11 and P13 only ran with -k 15
#######Can only run spades  in the NA_ba directory
spades:
	mkdir -p ../metaspades_output/${SRR}
	spades.py -s $(SRR)_filtered_reads.fq \
	-o ../metaspades_output/${SRR} \
	-t 45 \
	--only-assembler \
	-m 64 \
	--phred-offset 33 \
	-k 15,17 \


######This is extra for filtering the reads 
filtering:
	zcat NA_ba/$(SRR)_unmapped.fq.gz | awk '{if(NR%4==1) id=$$0; else if(NR%4==2) {seq=$$0; l=length($$0)} else if(NR%4==3) plus=$$0; else if(NR%4==0) {q=$$0; if(l>=20 && l<=30) {print id; print seq; print plus; print q}}}' > NA_ba/$(SRR)_filtered_reads.fq



#	spades.py --meta \
	-o ../metaspades_output/${SRR} 

###USe cdhit environment
combine_contigs:
	cat velvet_output/${SRR}/contigs.fa metaspades_output/${SRR}/contigs.fasta > combined_output/${SRR}_merged_contigs.fasta
	cd-hit-est -i combined_output/${SRR}_merged_contigs.fasta -o combined_output/${SRR}_contigs.fasta -c 0.95 -n 10

#####Using bioinfo environment
split:
	seqtk seq -L 200 combined_output/${SRR}_contigs.fasta > contigs/${SRR}_200.fasta
#awk '/^>/ {if (length(seq) >= 50 && length(seq) < 200) {print header "\n" seq} header = $$0; seq = ""} !/^>/ {seq = seq $$0} END {if (length(seq) >= 50 && length(seq) < 200) {print header "\n" seq}}' velvet_output/$(SRR)/contigs.fa > velvet_output/$(SRR)/contigs50.fa
#awk '/^>/ {if (length(seq) >= 200) {print header "\n" seq} header = $$0; seq = ""} !/^>/ {seq = seq $$0} END {if (length(seq) >= 200) {print header "\n" seq}}' velvet_output/$(SRR)/contigs.fa > velvet_output/$(SRR)/contigs200.fa



#######For next step I need the initial reads that were between 15 and 30 bp. 
#########For this one use the file blasted50.txt, or blasted200.txt for the parallel command
##########Finish the debugging of the code before use


#######Need to add the allowance of 1 missmatch, and allow all possible matches.
########## This will crete the bowtie build for the renamed_contigs files
profile200:
	bowtie2-build renamed_contigs/$(SRR)_renamed.fasta renamed_contigs/$(SRR)_renamed.fasta
	bowtie2 -x renamed_contigs/$(SRR)_renamed.fasta -U NA_ba/$(SRR)_unmapped.fq.gz -S sam200/$(SRR).sam

########split sam files

split_sam200:
	mkdir -p sam200/$(SRR)
	samtools view -H sam200/$(SRR).sam header.sam  # Extract header to a separate file
	samtools view -F 4 sam200/$(SRR).sam | awk -v OFS="\t" '{print $$0 > "sam200/$(SRR)/" $$3 ".sam"}'

###Important to define this
SAM_FILE=sam200/$(SRR).sam
BAM_FILE=bam200/$(SRR).bam

######get the bam files from original sam files, focusing only in the 21bp reads for plotting the coverages
split_bam:
	mkdir -p bam200
	mkdir -p coverage200/$(SRR)
	mkdir -p coverage200/$(SRR)/contigs
	samtools view -bS $(SAM_FILE)> $(BAM_FILE)
	samtools sort $(BAM_FILE) -o $(BAM_FILE)
	samtools index $(BAM_FILE)



########Only use this in the stats folder
stats200:
	mkdir -p sam200
	mkdir -p sam200/$(SRR)
	perl plotGeralDistributionPerBaseByReads.pl -sam ../sam200/$(SRR)/$(CONT200) -s 15 -e 30 -p sam200/$(SRR)/$(CONT200) --plot [--keep]

####################Map samples to file of curated contigs!!!
#bowtie2-build non_redundant_contigs.fasta non_redundant_contigs.fasta
##########Coocurrence was used for ultimately producing the heatmaps
coocurrence:
	mkdir -p co_sam
	mkdir -p co_sam/co_bam
	bowtie2 -N 1 -x non_redundant_contigs.fasta -U NA_ba/$(SRR)_unmapped.fq.gz -S co_sam/$(SRR).sam
	samtools view -bS co_sam/$(SRR).sam > co_sam/co_bam/$(SRR).bam
	samtools sort co_sam/co_bam/$(SRR).bam -o co_sam/co_bam/$(SRR).bam
	samtools index co_sam/co_bam/$(SRR).bam

coocurrence_final:
	mkdir -p co_sam2
	mkdir -p co_sam2/co_bam
	bowtie2 -N 1 -x refs/reference_viruses.fa -U NA_ba/$(SRR)_unmapped.fq.gz -S co_sam2/$(SRR).sam
	samtools view -bS co_sam2/$(SRR).sam > co_sam2/co_bam/$(SRR).bam
	samtools sort co_sam2/co_bam/$(SRR).bam -o co_sam2/co_bam/$(SRR).bam
	samtools index co_sam2/co_bam/$(SRR).bam

###########################################
###########################################
####Contig extension

cluster_all: cluster_1 cluster_2 cluster_3 cluster_4 cluster_5

cluster_1:
	mkdir -p ../extended_contigs/cluster_1
	spades.py \
		-s CT-1_filtered_reads.fq \
		-s CT-2_filtered_reads.fq \
		-s CT-3_filtered_reads.fq \
		-s CT-wAlbB-1_filtered_reads.fq \
		-s CT-wAlbB-2_filtered_reads.fq \
		-s CT-wAlbB-3_filtered_reads.fq \
		-s CT-wMel-1_filtered_reads.fq \
		-s CT-wMel-2_filtered_reads.fq \
		-s CT-wMel-3_filtered_reads.fq \
		-o ../extended_contigs/cluster_1 \
		-t 4 \
		--only-assembler \
		-m 32 \
		--phred-offset 33 \
		-k 15,17 \
		--careful \
		--trusted-contigs cluster_1.fasta

cluster_2:
	mkdir -p ../extended_contigs/cluster_2
	spades.py \
		-s CT-1_filtered_reads.fq \
		-s CT-2_filtered_reads.fq \
		-s CT-3_filtered_reads.fq \
		-s CT-wAlbB-1_filtered_reads.fq \
		-s CT-wAlbB-2_filtered_reads.fq \
		-s CT-wAlbB-3_filtered_reads.fq \
		-s CT-wMel-1_filtered_reads.fq \
		-s CT-wMel-2_filtered_reads.fq \
		-s CT-wMel-3_filtered_reads.fq \
		-o ../extended_contigs/cluster_2 \
		-t 4 \
		--only-assembler \
		-m 32 \
		--phred-offset 33 \
		-k 15,17 \
		--careful \
		--trusted-contigs cluster_2.fasta

cluster_3:
	mkdir -p ../extended_contigs/cluster_3
	spades.py \
		-s CT-1_filtered_reads.fq \
		-s CT-2_filtered_reads.fq \
		-s CT-3_filtered_reads.fq \
		-s CT-wAlbB-1_filtered_reads.fq \
		-s CT-wAlbB-2_filtered_reads.fq \
		-s CT-wAlbB-3_filtered_reads.fq \
		-s CT-wMel-2_filtered_reads.fq \
		-s CT-wMel-3_filtered_reads.fq \
		-o ../extended_contigs/cluster_3 \
		-t 4 \
		--only-assembler \
		-m 32 \
		--phred-offset 33 \
		-k 15,17 \
		--careful \
		--trusted-contigs cluster_3.fasta

cluster_4:
	mkdir -p ../extended_contigs/cluster_4
	spades.py \
		-s CT-1_filtered_reads.fq \
		-s CT-2_filtered_reads.fq \
		-s CT-3_filtered_reads.fq \
		-s CT-wAlbB-1_filtered_reads.fq \
		-s CT-wAlbB-2_filtered_reads.fq \
		-s CT-wAlbB-3_filtered_reads.fq \
		-s CT-wMel-1_filtered_reads.fq \
		-s CT-wMel-2_filtered_reads.fq \
		-s CT-wMel-3_filtered_reads.fq \
		-o ../extended_contigs/cluster_4 \
		-t 4 \
		--only-assembler \
		-m 32 \
		--phred-offset 33 \
		-k 15,17 \
		--careful \
		--trusted-contigs cluster_4.fasta

cluster_5:
	mkdir -p ../extended_contigs/cluster_5
	spades.py \
		-s CT-1_filtered_reads.fq \
		-s CT-2_filtered_reads.fq \
		-s CT-3_filtered_reads.fq \
		-s CT-wAlbB-1_filtered_reads.fq \
		-s CT-wAlbB-2_filtered_reads.fq \
		-s CT-wAlbB-3_filtered_reads.fq \
		-s CT-wMel-1_filtered_reads.fq \
		-s CT-wMel-2_filtered_reads.fq \
		-s CT-wMel-3_filtered_reads.fq \
		-o ../extended_contigs/cluster_5 \
		-t 4 \
		--only-assembler \
		-m 32 \
		--phred-offset 33 \
		-k 15,17 \
		--careful \
		--trusted-contigs cluster_5.fasta


#########################Phylogenetic tree building

model_fit:
	modeltest-ng -i $(CON).fasta -d nt -p 8

tree:
	iqtree -s $(CON).fasta -m $(MOD) -b 1000 -nt AUTO

#########################alignment to virus genome (final)
align_viruses:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/CT-1_unmapped.fq.gz NA_ba/CT-2_unmapped.fq.gz NA_ba/CT-3_unmapped.fq.gz NA_ba/CT-wMel-1_unmapped.fq.gz NA_ba/CT-wMel-2_unmapped.fq.gz NA_ba/CT-wMel-3_unmapped.fq.gz NA_ba/CT-wAlbB-1_unmapped.fq.gz NA_ba/CT-wAlbB-2_unmapped.fq.gz NA_ba/CT-wAlbB-3_unmapped.fq.gz -S viruses/$(ACC).sam

align_Bunya_like:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P10_S8_L002_R1_001_unmapped.fq.gz,NA_ba/P11_S13_L002_R1_001_unmapped.fq.gz,NA_ba/P12_S9_L002_R1_001_unmapped.fq.gz,NA_ba/P13_S14_L002_R1_001_unmapped.fq.gz,NA_ba/P14_S10_L002_R1_001_unmapped.fq.gz,NA_ba/P15_S15_L002_R1_001_unmapped.fq.gz,NA_ba/P16_S16_L002_R1_001_unmapped.fq.gz,NA_ba/P17_S17_L002_R1_001_unmapped.fq.gz,NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P2_S46_L002_R1_001_unmapped.fq.gz,NA_ba/P3_S47_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz,NA_ba/P5_S11_L002_R1_001_unmapped.fq.gz,NA_ba/P6_S5_L002_R1_001_unmapped.fq.gz,NA_ba/P7_S6_L002_R1_001_unmapped.fq.gz,NA_ba/P8_S7_L002_R1_001_unmapped.fq.gz,NA_ba/P9_S12_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam

align_Bunyavirus_2:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P10_S8_L002_R1_001_unmapped.fq.gz,NA_ba/P11_S13_L002_R1_001_unmapped.fq.gz,NA_ba/P12_S9_L002_R1_001_unmapped.fq.gz,NA_ba/P13_S14_L002_R1_001_unmapped.fq.gz,NA_ba/P14_S10_L002_R1_001_unmapped.fq.gz,NA_ba/P15_S15_L002_R1_001_unmapped.fq.gz,NA_ba/P16_S16_L002_R1_001_unmapped.fq.gz,NA_ba/P17_S17_L002_R1_001_unmapped.fq.gz,NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P2_S46_L002_R1_001_unmapped.fq.gz,NA_ba/P3_S47_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz,NA_ba/P5_S11_L002_R1_001_unmapped.fq.gz,NA_ba/P6_S5_L002_R1_001_unmapped.fq.gz,NA_ba/P7_S6_L002_R1_001_unmapped.fq.gz,NA_ba/P8_S7_L002_R1_001_unmapped.fq.gz,NA_ba/P9_S12_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam


align_Iflavi_like_1:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam

align_Iflavi_like_4:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz,NA_ba/P15_S15_L002_R1_001_unmapped.fq.gz,NA_ba/P17_S17_L002_R1_001_unmapped.fq.gz,NA_ba/P2_S46_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam

align_Hubei:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz,NA_ba/P15_S15_L002_R1_001_unmapped.fq.gz,NA_ba/P17_S17_L002_R1_001_unmapped.fq.gz,NA_ba/P2_S46_L002_R1_001_unmapped.fq.gz,NA_ba/P3_S47_L002_R1_001_unmapped.fq.gz,NA_ba/P7_S6_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam

align_Partitivirus:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz,NA_ba/P11_S13_L002_R1_001_unmapped.fq.gz,NA_ba/P2_S46_L002_R1_001_unmapped.fq.gz,NA_ba/P3_S47_L002_R1_001_unmapped.fq.gz,NA_ba/P6_S5_L002_R1_001_unmapped.fq.gz,NA_ba/P8_S7_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam

align_Wuhan:
	mkdir -p viruses
	bowtie2 -N 1 -t -p 8 -q --mm -N 0 -x $(REF) -U NA_ba/P1_S45_L002_R1_001_unmapped.fq.gz,NA_ba/P4_S4_L002_R1_001_unmapped.fq.gz,NA_ba/P17_S17_L002_R1_001_unmapped.fq.gz,NA_ba/P2_S46_L002_R1_001_unmapped.fq.gz,NA_ba/P3_S47_L002_R1_001_unmapped.fq.gz,NA_ba/P6_S5_L002_R1_001_unmapped.fq.gz,NA_ba/P8_S7_L002_R1_001_unmapped.fq.gz,NA_ba/P7_S6_L002_R1_001_unmapped.fq.gz,NA_ba/P16_S16_L002_R1_001_unmapped.fq.gz,NA_ba/P14_S10_L002_R1_001_unmapped.fq.gz,NA_ba/P5_S11_L002_R1_001_unmapped.fq.gz -S viruses/$(ACC).sam

########Only use this in the stats folder
stats_virus:
	mkdir -p ../viruses/$(SRR)
	perl plotGeralDistributionPerBaseByReads.pl -sam ../viruses/$(SRR).sam -s 15 -e 30 -p ../viruses/$(SRR)/$(SRR) --plot [--keep]

#########Same code, but using it in the overal alignment files (all the libraries together against the reference genomes, then splited into
#individual sam files per viral genome

####Use this
stats_virus2:
	mkdir -p ../viruses/split/$(SRR)
	perl plotGeralDistributionPerBaseByReads.pl -sam ../viruses/split/$(SRR).sam -s 15 -e 30 -p ../viruses/split/$(SRR)/$(SRR) --plot [--keep]

stats_virus_type:
	mkdir -p ../viruses/split_$(TYPE)/$(SRR)
	perl plotGeralDistributionPerBaseByReads.pl -sam ../viruses/split_$(TYPE)/$(SRR).sam -s 15 -e 30 -p ../viruses/split_$(TYPE)/$(SRR)/$(SRR) --plot [--keep]


viruses_bam:
	mkdir -p viruses/bam
	samtools view -bS viruses/$(SRR).sam > viruses/bam/$(SRR).bam
	samtools sort viruses/bam/$(SRR).bam -o viruses/bam/$(SRR).bam
	samtools index viruses/bam/$(SRR).bam

###########################Same than before, but in the folder viruses/split
viruses_bam2:
	mkdir -p viruses/split/bam
	samtools view -bS viruses/split/$(SRR).sam > viruses/split/bam/$(SRR).bam
	samtools sort viruses/split/bam/$(SRR).bam -o viruses/split/bam/$(SRR).bam
	samtools index viruses/split/bam/$(SRR).bam

############New version of alignment. Just align everything to a file containing all the reference genomes. Allow 1 mismatch (-N 1)
#and provide all possible alignments

coocurrence_all:
	mkdir -p viruses
	bowtie2 -t -p 8 -q --mm -N 1 -k 10 -x $(REF) -U NA_ba/CT-1_unmapped.fq.gz NA_ba/CT-2_unmapped.fq.gz NA_ba/CT-3_unmapped.fq.gz NA_ba/CT-wMel-1_unmapped.fq.gz NA_ba/CT-wMel-2_unmapped.fq.gz NA_ba/CT-wMel-3_unmapped.fq.gz NA_ba/CT-wAlbB-1_unmapped.fq.gz NA_ba/CT-wAlbB-2_unmapped.fq.gz NA_ba/CT-wAlbB-3_unmapped.fq.gz -S viruses/all.sam
	samtools view -bS viruses/all.sam > viruses/all.bam
	samtools sort viruses/all.bam -o viruses/all.bam
	samtools index viruses/all.bam

coocurrence_type:
	mkdir -p viruses
	bowtie2 -t -p 8 -q --mm -N 1 -k 10 -x $(REF) -U NA_ba/$(TYPE)-1_unmapped.fq.gz NA_ba/$(TYPE)-2_unmapped.fq.gz NA_ba/$(TYPE)-3_unmapped.fq.gz -S viruses/$(TYPE).sam
	samtools view -bS viruses/$(TYPE).sam > viruses/$(TYPE).bam
	samtools sort viruses/$(TYPE).bam -o viruses/$(TYPE).bam
	samtools index viruses/$(TYPE).bam

bam_type:
	samtools view -h -F 256 -F 2048 viruses/$(TYPE).sam > viruses/$(TYPE)_filtered.sam
	samtools view -bS viruses/$(TYPE)_filtered.sam > viruses/$(TYPE)_filtered.bam
	samtools sort viruses/$(TYPE)_filtered.bam -o viruses/$(TYPE)_filtered.bam
	samtools index viruses/$(TYPE)_filtered.bam


#only works if excecuted in NA_ba folder. Also, metaspades only works with pared-end data. So I am using spades instead
#metaspades:
#	mkdir -p ../metaspades_output/${SRR}
#	spades.py --meta \
	-o ../metaspades_output/${SRR} \
	-s $(SRR)_unmapped.fq.gz \
	-t 8 \
	-m 32 \
	-k 15,17





#assembly:
#	Trinity --seqType fq \
        --single $(V1),$(V2),$(V3),$(V4),$(V5),$(V6),$(V7),$(V8),$(V9),$(V10),$(V11),$(V12),$(V13),$(V14),$(V15),$(V16),$(V17),$(V18) \
        --output /scratch/jmm9413/Virome2/contigs_trial/combined_trinity_out \
        --max_memory 360G \
        --CPU 45 --KMER_SIZE 15 --min_kmer_cov 2 --min_contig_length 50

#I will run the reads that did not align to the reference genome to see if I can find any viral sequences
#only works if excecuted in trim2 folder
#Kmer size found in a paper of plants
#contiga:
#	spades.py \
        -s KWNR_S148_unmapped_trimmed.fq.gz \
        -s P10_S8_unmapped_trimmed.fq.gz \
        -s P11_S13_unmapped_trimmed.fq.gz \
        -s P12_S9_unmapped_trimmed.fq.gz \
        -s P13_S14_unmapped_trimmed.fq.gz \
        -s P14_S10_unmapped_trimmed.fq.gz \
        -s P15_S15_unmapped_trimmed.fq.gz \
        -s P16_S16_unmapped_trimmed.fq.gz \
        -s P17_S17_unmapped_trimmed.fq.gz \
        -s P1_S45_unmapped_trimmed.fq.gz \
        -s P2_S46_unmapped_trimmed.fq.gz \
        -s P3_S47_unmapped_trimmed.fq.gz \
        -s P4_S4_unmapped_trimmed.fq.gz \
        -s P5_S11_unmapped_trimmed.fq.gz \
        -s P6_S5_unmapped_trimmed.fq.gz \
        -s P7_S6_unmapped_trimmed.fq.gz \
        -s P8_S7_unmapped_trimmed.fq.gz \
        -s P9_S12_unmapped_trimmed.fq.gz \
        -o /scratch/jmm9413/Virome2/contigs_trial/spades_output \
        -t 45 \
        --only-assembler \
        -m 360 \
        --phred-offset 33 \
        -k 15,17 \
        --careful
#For spades, k-mer size should be odd. I will use 15, 17 

#	spades.py \
        -s $(V1) $(V2) $(V3) $(V4) $(V5) $(V6) $(V7) $(V8) $(V9) $(V10) $(V11) $(V12) $(V13) $(V14) $(V15) $(V16) $(V17) $(V18) \
        -o /scratch/jmm9413/Virome2/contigs_trial/spades_output \
        -t 45 \
        --only-assembler \
        -m 360 \
        --phred-offset 33 \
        -k 15,16,17 \
        --careful


help:
	echo "make all: run all the steps"
	echo "make init: create all the folders and download the reference genome"
	echo "make run: download the reads and run the QC, alignment and report steps"
	echo "make clean: remove all the results"

# Clean up all results.
#clean:
#rm -rf trim refs reads bam vcf merged fastqc




#Did not work for this, but useful Trinity script
#Trinity --seqType fq \
        --single $(V1),$(V2),$(V3),$(V4),$(V5),$(V6),$(V7),$(V8),$(V9),$(V10),$(V11),$(V12),$(V13),$(V14),$(V15),$(V16),$(V17),$(V18) \
        --output /scratch/jmm9413/Virome2/contigs_trial/combined_trinity_out \
        --max_memory 360G \
        --CPU 45 --normalize_reads --KMER_SIZE 15 --min_kmer_cov 2 --min_contig_length 50


###################Only for hisat
# build the index for the reference genome
#index: $(REF)
#	@echo "# Build Hisat2 index for the reference genome $(REF)"
#	hisat2-build $(REF) $(REF)
#	@echo "# Build index for the reference genome $(REF)"
#	samtools faidx $(REF)

# align the reads to the reference genome, the ones in # are for creating the BAM file. Modify as needed.
#align: $(REF)	
#	hisat2 -p 8 -x $(REF) -1 $(R1) -2 $(R2) --un-conc-gz $(NA1)
#I will do a de novo assembly with all my reads (paired, V1R2 and etc) 

##########################################This one worked as expected. I should keep it for future reference
#contiga:
#Trinity --seqType fq \
        --single $(V1),$(V2),$(V3),$(V4),$(V5),$(V6),$(V7),$(V8),$(V9),$(V10),$(V11),$(V12),$(V13),$(V14),$(V15),$(V16),$(V17),$(V18) \
        --output /scratch/jmm9413/Virome2/contigs_trial/combined_trinity_out \
        --max_memory 360G \
        --CPU 45 --KMER_SIZE 15 --min_kmer_cov 2 --min_contig_length 50



#zcat NA_ba/KWNR_S148_L002_R1_001_unmapped.fq.gz | awk '{if(NR%4==1) id=$0; else if(NR%4==2) {seq=$0; l=length($0)} else if(NR%4==3) plus=$0; else if(NR%4==0) {q=$0; if(l>=20 && l<=30) {print id; print seq; print plus; print q}}}' > NA_ba/KWNR_S148_L002_R1_001_filtered_reads.fq



#######Important to change the "export BLASTDB=$BLASTDB:/scratch/jmm9413/Virome2/blastdb" at will. It is the folder with the virus refseq database.
#blast50:blastn -db ref_viruses_rep_genomes \
	 -query velvet_output/$(SRR)/contigs50.fa \
	 -outfmt "6 qseqid sseqid pident length mismatch gapopen qstart qend sstart send evalue bitscore staxids sscinames scomnames sblastnames" \
	 -out velvet_output/$(SRR)/contigs50_blastn.out


#profile50:
#	bowtie2-build velvet_output/$(SRR)/contigs50_blastn.out velvet_output/$(SRR)/contigs50_blastn.out
#	bowtie2 -x velvet_output/$(SRR)/contigs50_blastn.out -U NA_ba/$(SRR)_unmapped.fq.gz -S sam50/$(SRR).sam

#split_sam50:
#	mkdir -p sam50/$(SRR)
#	samtools view -H sam50/$(SRR).sam header.sam  # Extract header to a separate file
#	samtools view -F 4 sam50/$(SRR).sam | awk -v OFS="\t" '{print $$0 > "sam50/$(SRR)/" $$3 ".sam"}'




#stats200:	 
#	mkdir -p sam200
#	mkdir -p sam200/$(SRR)
#	perl plotGeralDistributionPerBaseByReads.pl -sam ../sam200/$(SRR)/$(CONT200) -s 15 -e 30 -p sam200/$(SRR)/$(CONT200) --plot [--keep]



#split_bam21:
#	mkdir -p bam200
#	mkdir -p coverage200/$(SRR)
#	mkdir -p coverage200/$(SRR)/contigs
#	awk 'length($$10) == 21 || $$1 ~ /^@/' $(SAM_FILE) | samtools view -bS > $(BAM_FILE)
#	samtools sort $(BAM_FILE) -o $(BAM_FILE)
#	samtools index $(BAM_FILE)


###Add cluster_10 when needed (already ran it)
#cluster_all: cluster_1 cluster_2 cluster_3 cluster_4 cluster_5 cluster_6 cluster_7 cluster_8 cluster_9 cluster_11

#cluster_1:
#	mkdir -p ../extended_contigs/cluster_1
#	spades.py \
        -s P15_S15_L002_R1_001_filtered_reads.fq \
        -s P16_S16_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_1 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_1.fasta

#cluster_2:
#	mkdir -p ../extended_contigs/cluster_2
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P15_S15_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_2 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_2.fasta

#cluster_3:
#	mkdir -p ../extended_contigs/cluster_3
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_3 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_3.fasta

#cluster_4:
#	mkdir -p ../extended_contigs/cluster_4
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P5_S11_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -s P8_S7_L002_R1_001_filtered_reads.fq \
        -s P9_S12_L002_R1_001_filtered_reads.fq \
        -s P11_S13_L002_R1_001_filtered_reads.fq \
        -s P12_S9_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P15_S15_L002_R1_001_filtered_reads.fq \
        -s P16_S16_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_4 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_4.fasta

#cluster_5:
#	mkdir -p ../extended_contigs/cluster_5
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P16_S16_L002_R1_001_filtered_reads.fq \
        -s P15_S15_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P8_S7_L002_R1_001_filtered_reads.fq \
        -s P9_S12_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_5 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_5.fasta

#cluster_6:
#	mkdir -p ../extended_contigs/cluster_6
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P11_S13_L002_R1_001_filtered_reads.fq \
        -s P12_S9_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_6 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_6.fasta

#cluster_7:
#	mkdir -p ../extended_contigs/cluster_7
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P11_S13_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P8_S7_L002_R1_001_filtered_reads.fq \
        -s P9_S12_L002_R1_001_filtered_reads.fq \
        -s P10_S8_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_7 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_7.fasta

#cluster_8:
#	mkdir -p ../extended_contigs/cluster_8
#	spades.py \
        -s KWNR_S148_L002_R1_001_filtered_reads.fq \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P5_S11_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -s P8_S7_L002_R1_001_filtered_reads.fq \
        -s P9_S12_L002_R1_001_filtered_reads.fq \
		-s P10_S8_L002_R1_001_filtered_reads.fq \
        -s P11_S13_L002_R1_001_filtered_reads.fq \
        -s P12_S9_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P15_S15_L002_R1_001_filtered_reads.fq \
        -s P16_S16_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_8 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_8.fasta

#cluster_9:
#	mkdir -p ../extended_contigs/cluster_9
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P11_S13_L002_R1_001_filtered_reads.fq \
        -s P12_S9_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P8_S7_L002_R1_001_filtered_reads.fq \
        -s P9_S12_L002_R1_001_filtered_reads.fq \
        -s P10_S8_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_9 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_9.fasta


#cluster_10:
#	mkdir -p ../extended_contigs/cluster_10
#	spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_10 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_10.fasta

#cluster_11:
#	# mkdir -p ../extended_contigs/cluster_11
#spades.py \
        -s P1_S45_L002_R1_001_filtered_reads.fq \
        -s P2_S46_L002_R1_001_filtered_reads.fq \
        -s P3_S47_L002_R1_001_filtered_reads.fq \
        -s P4_S4_L002_R1_001_filtered_reads.fq \
        -s P5_S11_L002_R1_001_filtered_reads.fq \
        -s P6_S5_L002_R1_001_filtered_reads.fq \
        -s P7_S6_L002_R1_001_filtered_reads.fq \
        -s P8_S7_L002_R1_001_filtered_reads.fq \
        -s P9_S12_L002_R1_001_filtered_reads.fq \
		-s P10_S8_L002_R1_001_filtered_reads.fq \
        -s P11_S13_L002_R1_001_filtered_reads.fq \
        -s P12_S9_L002_R1_001_filtered_reads.fq \
        -s P13_S14_L002_R1_001_filtered_reads.fq \
        -s P14_S10_L002_R1_001_filtered_reads.fq \
        -s P15_S15_L002_R1_001_filtered_reads.fq \
        -s P16_S16_L002_R1_001_filtered_reads.fq \
        -s P17_S17_L002_R1_001_filtered_reads.fq \
        -o ../extended_contigs/cluster_11 \
        -t 4 \
        --only-assembler \
        -m 32 \
        --phred-offset 33 \
        -k 15,17 \
        --careful \
        --trusted-contigs cluster_11.fasta
