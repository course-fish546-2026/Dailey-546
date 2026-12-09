# Run with Rscript project/code/08-plot-reproductive-microbiome.R
repo <- Sys.getenv("POLAR_BEAR_REPO", unset = path.expand("~/Dailey-546"))
out <- file.path(repo, "project", "data", "processed", "figure-data")
shannon <- read.csv(file.path(out, "shannon.csv"))
pcoa <- read.csv(file.path(out, "bray-pcoa.csv"))
sites <- c("Vaginal", "Vulvar")
populations <- c("Zoo", "Wild")
colors <- c(Zoo = "#AA481B", Wild = "#176E79")
symbols <- c(Zoo = 16, Wild = 17)
shannon_limits <- extendrange(shannon$shannon, f = 0.09)

draw_figure <- function() {
  par(mfrow = c(2, 2), mar = c(4.1, 4.5, 2.5, 1.2), oma = c(4.2, 0, 4.5, 0),
      bty = "l", las = 1, family = "sans")
  set.seed(546)
  for (site in sites) {
    d <- shannon[shannon$site == site, ]
    groups <- match(d$population, populations)
    plot(jitter(groups, amount = 0.12), d$shannon, xlim = c(0.55, 2.45),
         ylim = shannon_limits, xaxt = "n", xlab = "", ylab = "Shannon diversity (bits)",
         main = site, col = colors[d$population], pch = symbols[d$population])
    n <- table(factor(d$population, levels = populations))
    axis(1, at = 1:2, labels = paste0(populations, " (n = ", n, ")"))
    medians <- tapply(d$shannon, groups, median)
    segments(1:2 - 0.18, medians, 1:2 + 0.18, medians, lwd = 2, col = "#232323")
    if (site == sites[1]) mtext("A", side = 3, adj = 0, font = 2)
  }
  for (site in sites) {
    d <- pcoa[pcoa$site == site, ]
    plot(d$pcoa1, d$pcoa2, asp = 1, main = site,
         xlab = sprintf("PCoA 1 (%.1f%%)", d$axis1_pct[1]),
         ylab = sprintf("PCoA 2 (%.1f%%)", d$axis2_pct[1]),
         col = colors[d$population], pch = symbols[d$population], cex = 1.15)
    abline(h = 0, v = 0, col = "#B7B7B7", lty = 3)
    points(d$pcoa1, d$pcoa2, col = colors[d$population], pch = symbols[d$population], cex = 1.15)
    if (site == sites[1]) mtext("B", side = 3, adj = 0, font = 2)
  }
  mtext("Reproductive microbiome of female polar bears", side = 3, outer = TRUE,
        line = 2.1, font = 2, cex = 1.35)
  mtext("Shannon diversity and Bray-Curtis community composition by site", side = 3,
        outer = TRUE, line = 0.75, cex = 0.9)
  mtext("Circles = Zoo   |   Triangles = Wild   |   Bars = group medians",
        side = 1, outer = TRUE, line = 0.8, cex = 0.85)
}

png(file.path(out, "reproductive-microbiome.png"), width = 9, height = 7,
    units = "in", res = 300, bg = "white")
draw_figure()
invisible(dev.off())

writeLines(paste(
  "Bacterial communities in vaginal and vulvar samples from zoo-housed and wild female polar bears.",
  "(A) Shannon diversity in bits, averaged over 50 draws of 3,000 bacterial reads per sample.",
  "Points represent one sample per bear per site; horizontal bars mark medians.",
  "(B) Site-specific Bray-Curtis PCoA of unrarefied bacterial ASV relative abundances.",
  "Axis percentages use the sum of positive eigenvalues.",
  "Sample counts are shown by population in panel A."
), file.path(out, "figure-caption.txt"))
