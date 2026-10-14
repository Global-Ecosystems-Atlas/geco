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
* `scale_fill_efg()`, `scale_fill_biome()` and `scale_fill_realm()` add fill scales.
* `geco_coltab()` returns colour tables (value, red, green, blue, alpha) for raster packages, with no extra dependency.
* `geco_translate()` translates a vector between pixel values, codes, names and hex colours, and from finer to coarser levels.
* `geco_efg()`, `geco_biome()` and `geco_realm()` gain `include_special` to drop `NODATA` and `NOTREF`.
* `geco_efg()` gains `biome` and `realm`, and `geco_biome()` gains `realm`, to subset the palette and the `view` plot.
* `geco_blue()`, `geco_purple()`, `geco_green()` and `geco_orange()` (and `geco_ramp()`) return continuous colour ramps built from the colours of Atlas EFGs, with a `reverse` option.
* `scale_fill_geco_c()`, `scale_colour_geco_c()` and `scale_color_geco_c()` apply the colour ramps as continuous ggplot2 scales.
* `geco_discrete()` returns nested discrete palettes of EFG colours chosen to stay distinguishable under simulated colour vision deficiency, with `scale_fill_geco_d()`, `scale_colour_geco_d()` and `scale_color_geco_d()` for ggplot2.


## Minor improvements and fixes

* `geco_efg(view = TRUE)` now draws the plot. Previously it built the plot but did not print it.
* Errors now use cli and give specific messages, for example when a `naming_column` or `version` is invalid or a file cannot be read.
* The package no longer depends on RCurl. It now imports cli and rlang.
