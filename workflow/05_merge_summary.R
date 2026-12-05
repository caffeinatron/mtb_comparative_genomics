# Step 5: combine TB-Profiler and breseq results into one per-isolate table
# Usage: Rscript workflow/05_merge_summary.R results
# Output: results/summary.tsv

suppressMessages({library(jsonlite); library(dplyr)})
args <- commandArgs(trailingOnly = TRUE)
outdir <- if (length(args) >= 1) args[1] else "results"
`%||%` <- function(a, b) if (is.null(a) || length(a) == 0) b else a

# TB-Profiler: lineage, resistance type, resistance variants
tb_files <- list.files(file.path(outdir, "tbprofiler"), pattern = "results\\.json$",
                       recursive = TRUE, full.names = TRUE)
tb <- bind_rows(lapply(tb_files, function(f) {
  j <- fromJSON(f, simplifyVector = FALSE)
  dr <- vapply(j$dr_variants %||% list(), function(v)
    paste0(v$gene, ":", v$change), character(1))
  data.frame(sample = j$id %||% sub("\\.results\\.json$", "", basename(f)),
             main_lineage = j$main_lineage %||% NA_character_,
             sub_lineage = j$sub_lineage %||% NA_character_,
             drug_resistance_type = j$drtype %||% NA_character_,
             resistance_variants = if (length(dr)) paste(dr, collapse = "; ") else "",
             stringsAsFactors = FALSE)
}))

# breseq: counts of predicted mutations by type from output.gd
gd_files <- list.files(file.path(outdir, "breseq"), pattern = "^output\\.gd$",
                       recursive = TRUE, full.names = TRUE)
types <- c("SNP", "SUB", "DEL", "INS", "MOB", "AMP", "CON", "INV")
bs <- bind_rows(lapply(gd_files, function(f) {
  lines <- readLines(f)
  lines <- lines[nzchar(lines) & !grepl("^#", lines)]
  t <- sub("\t.*", "", lines)
  counts <- sapply(types, function(x) sum(t == x))
  data.frame(sample = basename(dirname(dirname(f))), t(counts),
             stringsAsFactors = FALSE)
}))

summary_tbl <- full_join(tb, bs, by = "sample")
write.table(summary_tbl, file.path(outdir, "summary.tsv"),
            sep = "\t", quote = FALSE, row.names = FALSE)
cat("Wrote", file.path(outdir, "summary.tsv"), "\n")
