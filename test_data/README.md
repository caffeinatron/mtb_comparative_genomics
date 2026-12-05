# Test data

Raw reads are not stored in this repository. To test the pipeline, download a small set of public *M. tuberculosis* Illumina paired-end runs.

1. Choose 2 to 3 public run accessions (SRR/ERR numbers) from the NCBI SRA and list them in `accessions.txt`. Use public data only.
2. Install the tools:
   ```bash
   conda install -c bioconda sra-tools seqtk pigz
   ```
3. Download and convert (example for one accession):
   ```bash
   mkdir -p data/reads
   fasterq-dump <ACCESSION> --split-files -O data/reads -e 4
   ```
   This creates `<ACCESSION>_1.fastq` and `<ACCESSION>_2.fastq`.
4. Rename to the pipeline format and compress:
   ```bash
   mv data/reads/<ACCESSION>_1.fastq data/reads/<ACCESSION>_R1.fastq
   mv data/reads/<ACCESSION>_2.fastq data/reads/<ACCESSION>_R2.fastq
   pigz data/reads/<ACCESSION>_R*.fastq
   ```
5. Optional: subsample for a quick test. Use the same seed for both files so pairs stay matched:
   ```bash
   seqtk sample -s100 data/reads/<ACCESSION>_R1.fastq.gz 500000 | pigz > data/reads/<ACCESSION>_sub_R1.fastq.gz
   seqtk sample -s100 data/reads/<ACCESSION>_R2.fastq.gz 500000 | pigz > data/reads/<ACCESSION>_sub_R2.fastq.gz
   ```
   Subsampled reads give low coverage, so use them to check that the workflow runs, not to interpret results.
6. Add the sample IDs (for example `<ACCESSION>` or `<ACCESSION>_sub`) to `config/samples.tsv`, then run:
   ```bash
   bash workflow/run_all.sh config/samples.tsv
   ```
