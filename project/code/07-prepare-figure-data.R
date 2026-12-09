# Run with Rscript project/code/07-prepare-figure-data.R [metadata.tsv] [exclude-samples.txt]

args <- commandArgs(trailingOnly = TRUE)
repo <- Sys.getenv("POLAR_BEAR_REPO", unset = path.expand("~/Dailey-546"))
data_dir <- file.path(repo, "project", "data")
inputs <- file.path(data_dir, "processed", "figure-inputs")
out <- file.path(data_dir, "processed", "figure-data")
metadata_path <- if (length(args)) args[1] else file.path(data_dir, "metadata.tsv")
read_tsv <- function(path, ...) {
  read.delim(path, check.names = FALSE, quote = "", comment.char = "", ...)
}

# Ignore the BIOM "Constructed from biom file" line, then keep ASV IDs as row names.
counts <- as.matrix(read_tsv(file.path(inputs, "asv-counts.tsv"), skip = 1, row.names = 1))
taxonomy <- read_tsv(file.path(inputs, "taxonomy", "taxonomy.tsv"))
metadata <- read_tsv(metadata_path, colClasses = "character")
names(metadata)[1] <- "sample_id"
metadata <- metadata[!startsWith(metadata$sample_id, "#q2:"), , drop = FALSE]

required <- c("sample_id", "Extraction_Bear_ID", "Anatomical_site", "Population")
if (!all(required %in% names(metadata))) {
  stop("Metadata needs these columns: ", paste(required[-1], collapse = ", "))
}
if (anyDuplicated(metadata$sample_id) || anyDuplicated(taxonomy[["Feature ID"]]) ||
    anyDuplicated(colnames(counts))) stop("Duplicate sample or taxonomy IDs.")
if (!is.numeric(counts) || anyNA(counts) || any(counts < 0 | counts != floor(counts))) {
  stop("The ASV table must contain nonnegative integer counts.")
}
if (!all(colnames(counts) %in% metadata$sample_id)) {
  stop("Missing metadata for ASV-table samples: ",
       paste(setdiff(colnames(counts), metadata$sample_id), collapse = ", "))
}
lineage <- taxonomy$Taxon[match(rownames(counts), taxonomy[["Feature ID"]])]
if (length(lineage) != nrow(counts) || anyNA(lineage)) {
  stop("Missing taxonomy. Check that Step 02 and Step 06 used the same ASV run.")
}

# Keep bacterial ASVs, including unresolved genera, and remove organelle assignments.
keep_asv <- grepl("^(d__|k__)?Bacteria(\\s*;|$)", trimws(lineage), ignore.case = TRUE) &
  !grepl("mitochondri|chloroplast", lineage, ignore.case = TRUE)
if (!any(keep_asv)) stop("No bacterial ASVs found. Check the domain labels in the taxonomy TSV.")
bacteria <- counts[keep_asv, , drop = FALSE]

# Audit the whole metadata inventory, including controls and samples absent from the ASV table.
audit <- metadata
audit$site <- tools::toTitleCase(tolower(trimws(audit$Anatomical_site)))
audit$population <- tools::toTitleCase(tolower(trimws(audit$Population)))
audit$bear_id <- trimws(audit$Extraction_Bear_ID)
audit$retained_reads <- unname(colSums(bacteria)[audit$sample_id])
depth <- 3000L
excluded <- if (length(args) >= 2) trimws(readLines(args[2])) else character()
if (!all(excluded %in% audit$sample_id)) stop("Unrecognized sample ID in the exclusions file.")

audit$reason <- "Included"
audit$reason[!(audit$site %in% c("Vaginal", "Vulvar") &
                 audit$population %in% c("Zoo", "Wild"))] <- "Outside figure scope or control"
audit$reason[audit$reason == "Included" & is.na(audit$retained_reads)] <- "Absent from ASV table"
audit$reason[audit$reason == "Included" & audit$retained_reads < depth] <- "Below 3000 bacterial reads"
audit$reason[audit$reason == "Included" & audit$sample_id %in% excluded] <- "User-specified exclusion"

dir.create(out, recursive = TRUE, showWarnings = FALSE)
write.csv(audit, file.path(out, "sample-audit.csv"), row.names = FALSE)
selected <- audit[audit$reason == "Included", , drop = FALSE]
if (!nrow(selected)) stop("No eligible vaginal or vulvar samples.")
if (anyNA(selected$bear_id) || any(!nzchar(selected$bear_id))) stop("Missing bear IDs.")
key <- paste(selected$population, selected$bear_id, selected$site, sep = "/")
duplicate <- duplicated(key) | duplicated(key, fromLast = TRUE)
if (any(duplicate)) {
  stop("Multiple eligible samples for a bear/site. Review sample-audit.csv and pass ",
       "a documented exclusions file to select one sample per bear/site. Sample IDs: ",
       paste(selected$sample_id[duplicate], collapse = ", "))
}
selected <- selected[order(selected$sample_id), , drop = FALSE]
bacteria <- bacteria[order(rownames(bacteria)), selected$sample_id, drop = FALSE]

# Average Shannon (bits) over 50 independent draws of 3,000 reads without replacement.
# Sample integer read positions so we do not have to expand the ASV count vector.
set.seed(546)
selected$shannon <- apply(bacteria, 2, function(count) {
  count <- count[count > 0]
  boundaries <- c(0, cumsum(count))
  mean(replicate(50, {
    reads <- sample.int(sum(count), depth)
    frequency <- tabulate(findInterval(reads - 1, boundaries))
    p <- frequency[frequency > 0] / depth
    -sum(p * log2(p))
  }))
})
selected$shannon_depth <- depth

# Bray-Curtis on normalized, unrarefied profiles equals half the Manhattan distance.
# Calculate a separate PCoA for each site using the positive eigenvalue axes.
ord <- lapply(c("Vaginal", "Vulvar"), function(site) {
  subset <- selected[selected$site == site, , drop = FALSE]
  if (nrow(subset) < 3 || length(unique(subset$population)) < 2) {
    stop("Need at least three samples and both populations for ", site, " PCoA.")
  }
  profile <- sweep(bacteria[, subset$sample_id, drop = FALSE], 2, subset$retained_reads, "/")
  distance <- dist(t(profile), method = "manhattan") / 2
  fit <- suppressWarnings(cmdscale(distance, k = 2, eig = TRUE))
  if (ncol(fit$points) < 2) stop("Fewer than two positive PCoA axes for ", site, ".")
  positive <- fit$eig[fit$eig > 0]
  variance <- 100 * positive[1:2] / sum(positive)
  data.frame(subset[c("sample_id", "site", "population")],
             pcoa1 = fit$points[, 1], pcoa2 = fit$points[, 2],
             axis1_pct = variance[1], axis2_pct = variance[2], row.names = NULL)
})
write.csv(selected, file.path(out, "shannon.csv"), row.names = FALSE)
write.csv(do.call(rbind, ord), file.path(out, "bray-pcoa.csv"), row.names = FALSE)
print(with(selected, table(site, population)))
