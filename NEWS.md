# geco 0.1.0

## Breaking changes

* Data are now bundled with the package. By default the newest bundled version is used, so the data functions work offline and give the same result for a given version of geco. Use `version = "latest"` to download the most recent files from GitHub, which was previously the default.
* The `url` argument of the data functions is replaced by `version` and `base_url`. Palette and pixel value files are now separate in the metadata repository, so one `url` can no longer cover both.
* The ecosystem functions are renamed to use `efg`: `geco_ecosystem_data()` is now `geco_efg_data()`, `geco_ecosystem()` is now `geco_efg()`, and `scale_colour_ecosystem()` is now `scale_colour_efg()`.
* Column names are lower case and follow the metadata files, for example `efg_hex_code` and `efg_pixel_value` instead of `HexCode` and `PixelValue`. `naming_column` accepts `"efg"`, `"efg_name"`, `"efg_code"` and `"efg_pixel_value"` instead of `"EFG"`, `"EFG_Name"`, `"EFG_Code"` and `"PixelValue"`.
* The palettes and tables now include the `NODATA` (no data, pixel value 0) and `NOTREF` (not referable, pixel value 255) classes, which replace the `NA` code.
* The Global Ecosystems Atlas brand colour functions (`geco_brand()`) are removed from the package.

## New features

* `geco_versions()` lists the versions of the metadata files bundled with the package.
* `geco_biome()`, `geco_realm()`, `scale_colour_biome()` and `scale_colour_realm()` give the biome and realm colour palettes as named vectors and ggplot2 colour scales, matching the functions for EFGs.
* The `version` argument of the data, palette and scale functions selects a version folder of the metadata repository, such as `"v1_0_0"`.
* Added a "Getting started" vignette.

## Minor improvements and fixes

* `geco_efg(view = TRUE)` now draws the plot. Previously it built the plot but did not print it.
* Errors now use cli and give specific messages, for example when a `naming_column` or `version` is invalid or a file cannot be read.
* The package no longer depends on RCurl. It now imports cli and rlang.
