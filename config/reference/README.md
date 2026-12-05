# Reference genomes

Genome files are not stored in this repository. Download them with the commands below and save them in this folder with the exact file names shown. Paths are set in `config/params.conf`.

## 1. *M. tuberculosis* H37Rv (reference for mapping and variant calling)

- Assembly: GCF_000195955.2 (RefSeq)
- Sequence accession: [CONFIRM, e.g. NC_000962.3]

```bash
conda activate mtb-main
datasets download genome accession GCF_000195955.2 --include genome,gbff --filename H37Rv.zip
unzip H37Rv.zip -d H37Rv_download
cp H37Rv_download/ncbi_dataset/data/GCF_000195955.2/*.fna config/reference/H37Rv.fasta
cp H37Rv_download/ncbi_dataset/data/GCF_000195955.2/genomic.gbff config/reference/H37Rv.gbff
```

- `H37Rv.fasta`: sequence, used by TB-Profiler-independent steps and Snippy
- `H37Rv.gbff`: annotated GenBank file, used by breseq

## 2. *M. canettii* (outgroup used to root the phylogeny)

- Strain: [ADD STRAIN NAME]
- Accession: [ADD ACCESSION]

```bash
conda activate mtb-main
datasets download genome accession <ACCESSION> --include genome --filename Mcanettii.zip
unzip Mcanettii.zip -d Mcanettii_download
cp Mcanettii_download/ncbi_dataset/data/<ACCESSION>/*.fna config/reference/Mcanettii.fasta
```

If you downloaded the file manually from the NCBI website, save it as `config/reference/Mcanettii.fasta`.

## Check the files

```bash
grep -c ">" config/reference/H37Rv.fasta       # expect 1 sequence
head -n 1 config/reference/H37Rv.fasta          # header should show the H37Rv accession
grep -c "^LOCUS" config/reference/H37Rv.gbff    # expect 1 record
```

To run without an outgroup, set `OUTGROUP_FASTA=""` in `config/params.conf`.
