
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L || length(args) > 3L) {
  stop("Supply a QIIME 2 observed_features or shannon CSV, an output PNG path, and optionally a cutoff.")
}
metric_file <- tolower(basename(args[1]))
metric_label <- if (grepl("^shannon([ ._(]|$)", metric_file)) {
  "Shannon diversity"
} else {
  "Observed ASVs"
}
cutoff <- if (length(args) == 3L) suppressWarnings(as.numeric(args[3])) else NA_real_
if (length(args) == 3L && (!is.finite(cutoff) || cutoff <= 0 || cutoff != floor(cutoff))) {
  stop("The cutoff must be a positive whole number of reads.")
}

data <- read.csv(args[1], check.names = FALSE, na.strings = c("", "NA", "NaN"))
pattern <- "^depth-([0-9]+)_iter-[0-9]+$"
columns <- grep(pattern, names(data))
if (!length(columns) || !nrow(data)) {
  stop("Expected a QIIME 2 rarefaction CSV with samples and depth-*_iter-* columns.")
}
if (!all(vapply(data[columns], function(x) is.numeric(x) || all(is.na(x)), logical(1)))) {
  stop("Rarefaction columns must contain numeric values or missing entries.")
}

iterations <- as.integer(sub(pattern, "\\1", names(data)[columns]))
depths <- sort(unique(iterations))
richness <- vapply(depths, function(depth) {
  rowMeans(data[columns[iterations == depth]], na.rm = TRUE)
}, numeric(nrow(data)))
dim(richness) <- c(nrow(data), length(depths))
if (!any(is.finite(richness))) stop("The CSV has no finite diversity values.")
retained <- colSums(is.finite(richness))

dir.create(dirname(args[2]), recursive = TRUE, showWarnings = FALSE)
png(args[2], width = 7, height = 6, units = "in", res = 300)
par(mfrow = c(2, 1), mar = c(3.2, 4.6, 2.1, 1), oma = c(1.6, 0, 0, 0))
matplot(depths, t(richness), type = "o", pch = 16, cex = 0.35, lty = 1,
        col = adjustcolor("#176E79", alpha.f = 0.3), xlab = "",
        ylab = metric_label, main = "Alpha rarefaction")
if (is.finite(cutoff)) abline(v = cutoff, col = "#AA481B", lty = 2, lwd = 2)

plot(depths, retained, type = "o", pch = 16, cex = 0.45, col = "#176E79",
     ylim = c(0, nrow(data)), xlab = "", ylab = "Samples retained")
if (is.finite(cutoff)) abline(v = cutoff, col = "#AA481B", lty = 2, lwd = 2)
mtext("Reads subsampled per sample", side = 1, outer = TRUE)
invisible(dev.off())
