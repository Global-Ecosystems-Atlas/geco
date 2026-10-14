# Build the snapshots of the Global Ecosystems Atlas metadata bundled with geco.
#
# Output: R/sysdata.rda, containing the internal object `geco_snapshots`, a list
# with one element per version (oldest first). Each element is a list of four
# tables: efg, biome, realm (palette joined to pixel values) and lookup.
#
# To add a version: append its folder name in the metadata repository to
# `versions` (keep the oldest first), then re-run this script. It needs an
# internet connection. Run it from the package root.
#
# usethis::use_data(internal = TRUE) replaces the whole of R/sysdata.rda, so if
# other internal data are ever added, save them in the same call.

devtools::load_all()

versions <- c("v1_0_0")
levels <- c("efg", "biome", "realm")

geco_snapshots <- lapply(
  rlang::set_names(versions),
  \(version) {
    tables <- lapply(
      rlang::set_names(levels),
      \(level) download_geco_level(level, version = version, base_url = geco_default_base_url)
    )
    tables$lookup <- download_geco_lookup(version = version, base_url = geco_default_base_url)
    tables
  }
)

usethis::use_data(geco_snapshots, internal = TRUE, overwrite = TRUE)
