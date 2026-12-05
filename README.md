# Mtb Comparative Genomics Pipeline

Analysis of Illumina whole-genome sequencing data from *Mycobacterium tuberculosis* clinical isolates: lineage and drug-resistance prediction, genome-wide mutation calling, and a SNP-based phylogeny.

![Workflow]
<img width="1280" height="720" alt="ComparativeGenomicsPipeline" src="https://github.com/user-attachments/assets/18da6577-ce01-4d64-b7fe-4e65f3288d0c" />


## Overview

| Step | Tool (version) | Output |
|---|---|---|
| Quality control | FastQC, MultiQC | Per-sample and merged QC reports |
| Adapter trimming | Trimmomatic (Galaxy wrapper 0.38.1) | Trimmed paired-end reads |
| Lineage and resistance | TB-Profiler 4.4.1 | Lineage, spoligotype, resistance-associated mutations |
| Mutation calling | breseq 0.38.1 (Bowtie2), polymorphism mode | Genome-wide mutations vs H37Rv |
| Phylogeny | CSI Phylogeny 1.4 (web server) or Snippy + FastTree (local) | SNP tree (Newick), rooted on *M. canettii* |
| Visualisation | iTOL v6 | Annotated tree |

The original analysis used the Galaxy platform (usegalaxy.org) for QC and trimming and the CSI Phylogeny web server. This repository gives command-line equivalents so the whole workflow runs on Linux or macOS (or Windows through WSL2).

## Installation

```bash
git clone https://github.com/<your-username>/mtb-comparative-genomics.git
cd mtb-comparative-genomics
conda env create -f environment_main.yml
conda env create -f environment_phylo.yml
```

Two environments are used because the phylogeny tools can conflict with the others. If the solver fails, create each tool in its own environment.

## Reference genomes

- *M. tuberculosis* H37Rv: [CONFIRM ACCESSION, e.g. NC_000962.3]
- Outgroup, *M. canettii*: [ADD STRAIN AND ACCESSION]

```bash
conda activate mtb-main
datasets download genome accession GCF_000195955.2 --include genome,gbff --filename H37Rv.zip
```
Unzip and save as `config/reference/H37Rv.fasta` and `config/reference/H37Rv.gbff`. See `config/reference/README.md`.

## Usage

1. Put paired-end reads in `data/reads/` (named `<sample>_R1.fastq.gz`, `<sample>_R2.fastq.gz`).
2. List the sample IDs in `config/samples.tsv`.
3. Check settings in `config/params.conf`.
4. Run:

```bash
bash workflow/run_all.sh config/samples.tsv
```

Review the MultiQC report (`results/qc/multiqc/`) before interpreting results. In the original dataset, mean Phred score across read files was 36.73.

## Phylogeny parameters

| Parameter | Value |
|---|---|
| Minimum depth at SNP positions | 10 |
| Relative depth at SNP positions | 10 |
| Minimum distance between SNPs (prune) | 10 |
| Minimum SNP quality | 30 |
| Minimum read mapping quality | 25 |
| Minimum Z-score | 1.96 |

These are the CSI Phylogeny 1.4 settings. The local Snippy workflow maps most of them (depth, SNP quality, mapping quality, approximate relative depth), but it has no direct equivalent for pruning or the Z-score filter, so trees may differ slightly. To reproduce the published result exactly, use the CSI Phylogeny web server with the reference, reads and *M. canettii* outgroup, then root and annotate the tree in iTOL.

## Output

```
results/
  qc/            FastQC and MultiQC reports
  trimmed/       trimmed reads
  tbprofiler/    per-sample lineage and resistance reports
  breseq/        per-sample mutation tables and HTML reports
  phylogeny/     core SNP alignment and tree (Newick)
  summary.tsv    one row per isolate: lineage, resistance, mutation counts
```

## Limitations

- Short-read mapping is unreliable in repetitive regions (for example PE/PPE genes); interpret mutations there with caution.
- TB-Profiler predicts resistance from known mutations; compare with phenotypic susceptibility data where available.
- breseq marginal predictions need manual review in the HTML report.

## Data

No sequencing reads or clinical isolate data are included. Test data are public accessions only (see `test_data/`).

## Tool references

- Bolger AM, et al. Trimmomatic. *Bioinformatics* 2014;30:2114-2120.
- Langmead B, Salzberg SL. Bowtie 2. *Nat Methods* 2012;9:357-359.
- Deatherage DE, Barrick JE. breseq. *Methods Mol Biol* 2014;1151:165-188.
- Phelan JE, et al. TB-Profiler. *Genome Med* 2019;11:41.
- Kaas RS, et al. CSI Phylogeny. *PLoS One* 2014;9:e104984.
- Letunic I, Bork P. iTOL. *Nucleic Acids Res* (cite the version you used).
- Ewels P, et al. MultiQC. *Bioinformatics* 2016;32:3047-3048.
- Seemann T. Snippy. https://github.com/tseemann/snippy

## License

MIT

## Author

Jahnavi, [jahnavibommidi@gmail.com]
