# Mtb Comparative Genomics Pipeline

A workflow for analysing Illumina whole-genome sequencing data from *Mycobacterium tuberculosis* isolates. From raw reads, it produces lineage and drug-resistance predictions, a SNP-based phylogeny, and genome-wide mutation calls.

![Workflow](docs/workflow.jpg)

## What it does

| Branch | Tool | Output |
|---|---|---|
| Quality control | Trimmomatic [VERSION], FastQC [VERSION] | Trimmed reads, QC reports |
| Lineage and resistance | TB-Profiler 4.4.1 | Lineage assignment, drug-resistance predictions |
| Mutation calling | breseq 0.38.1 (Bowtie2 mapping) | Genome-wide mutations relative to the reference |
| Phylogeny | CSI Phylogeny 1.4 | SNP matrix, phylogenetic tree |

## Requirements

- Linux (tested on [DISTRIBUTION, VERSION])
- [conda](https://docs.conda.io/) or mamba
- [X] GB RAM and [Y] CPU cores recommended for a 10-isolate run

## Installation

```bash
git clone https://github.com/<your-username>/mtb-comparative-genomics.git
cd mtb-comparative-genomics
conda env create -f environment.yml
conda activate mtb-genomics
```

## Input

- Paired-end Illumina reads (`<sample>_R1.fastq.gz`, `<sample>_R2.fastq.gz`)
- A sample sheet at `config/samples.tsv` (one sample ID per line)
- Reference genome: *M. tuberculosis* H37Rv ([ACCESSION]), placed in `config/reference/`

## Usage

Run the steps in order, or use the wrapper:

```bash
bash workflow/run_all.sh config/samples.tsv
```

| Step | Script | What it does |
|---|---|---|
| 1 | `01_qc_trim.sh` | Trimming and FastQC |
| 2 | `02_tbprofiler.sh` | Lineage and drug-resistance calls |
| 3 | `03_breseq.sh` | Read mapping, variant calling, variant filtering |
| 4 | `04_snp_phylogeny.sh` | SNP calling, filtering, tree reconstruction |
| 5 | `05_merge_summary.R` | Combines results into one per-isolate table |

### QC pass criteria

Samples proceed only if they meet the following:

- Mean read quality after trimming: Q[ ] or higher
- Minimum read length after trimming: [ ] bp
- Mean genome coverage: [ ]x or higher

### Phylogeny settings

- SNP filtering: minimum depth [ ], minimum distance between SNPs [ ] bp, [excluded regions, e.g. PE/PPE genes]
- Tree method: [e.g. maximum likelihood, model, support values]
- CSI Phylogeny was run [locally / via the DTU web server]

## Output

```
results/
  qc/            QC reports
  tbprofiler/    per-sample lineage and resistance reports
  breseq/        per-sample mutation tables and HTML reports
  phylogeny/     SNP matrix and tree (Newick)
  summary.tsv    one row per isolate: lineage, resistance, key mutations
```

An example run on public data is in `results_example/`.

## Test data

`test_data/` contains subsampled public reads. Accessions are listed in `test_data/accessions.txt`. No unpublished or lab-derived data is included in this repository.

## Limitations

- Short-read mapping is unreliable in repetitive regions (for example PE/PPE genes), so mutations there should be interpreted with caution.
- TB-Profiler predicts resistance from known mutations. Predictions should be checked against phenotypic drug-susceptibility data where available.
- breseq marginal predictions need manual review in its HTML output.

## Citation and tools

Please cite the underlying tools if you use this workflow:

- Bolger AM, et al. Trimmomatic: a flexible trimmer for Illumina sequence data. *Bioinformatics* 2014;30:2114-2120.
- Langmead B, Salzberg SL. Fast gapped-read alignment with Bowtie 2. *Nat Methods* 2012;9:357-359.
- Deatherage DE, Barrick JE. Identification of mutations in laboratory-evolved microbes from next-generation sequencing data using breseq. *Methods Mol Biol* 2014;1151:165-188.
- Phelan JE, et al. Integrating informatics tools and portable sequencing technology for rapid detection of resistance to anti-tuberculous drugs. *Genome Med* 2019;11:41.
- Kaas RS, et al. Solving the problem of comparing whole bacterial genomes across different sequencing platforms. *PLoS One* 2014;9:e104984.

## License

MIT. See `LICENSE`.

## Author

Jahnavi, [your email or LinkedIn]
