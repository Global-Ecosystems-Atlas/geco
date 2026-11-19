
<!-- README.md is generated from README.Rmd. Please edit that file -->

# geco: An R package for visualising global ecosystems <img src="man/figures/geco-hex.png" align="right" width = 120 />

<!-- badges: start -->
<!-- badges: end -->

`geco` is the R colour package for Global ECOsystems mapping from the
Global Ecosystems Atlas project. It provides easy access to the numeric
ID values (pixel values) and colours assigned to classes in the [Global
Ecosystem Typology](https://global-ecosystems.org/) by the [Global
Ecosystems Atlas](https://globalecosystemsatlas.org/) initiative. Using
the same ID values and colours across maps makes maps produced by
different groups easier to interpret and compare.

The typology has three levels: ecosystem functional groups (EFGs, level
3), biomes (level 2) and realms (level 1). `geco` supports all three.
The information comes from the Global Ecosystems Atlas [metadata
repository](https://github.com/Global-Ecosystems-Atlas/metadata) on
GitHub, and a snapshot of it is bundled with the package.

See `vignette("geco")` for a full tutorial, including how to use pixel
values and how to do the same for EFGs and realms.

`geco` is under development and we would appreciate feedback and
notification of errors. Please [open an
issue](https://github.com/Global-Ecosystems-Atlas/geco/issues).

## Installation

You can install the development version of `geco` from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("Global-Ecosystems-Atlas/geco")
```

## Functions

Each level of the typology has the same set of functions, where
`{level}` is `efg`, `biome` or `realm`:

| Function | Returns |
|----|----|
| `geco_{level}_data()` | A data frame of names, codes, pixel values and colours |
| `geco_{level}()` | A named vector of hex colour codes. Use `view = TRUE` to plot the colours, `include_special = FALSE` to drop `NODATA` and `NOTREF`, and `biome` or `realm` to subset |
| `scale_colour_{level}()`, `scale_fill_{level}()` | ggplot2 colour and fill scales (`scale_color_{level}()` also works) |

Other functions:

| Function | Returns |
|----|----|
| `geco_lookup()` | A table with the EFG, biome and realm of every EFG, with pixel values and codes |
| `geco_translate()` | A vector translated between pixel values, codes, names and hex colours, to the same or a coarser level |
| `geco_versions()` | The versions of the metadata that are bundled. Also provides access to the latest version but this requires internet |
| `geco_coltab()` | A colour table (value, red, green, blue, alpha) for raster software |
| `geco_blue()`, `geco_purple()`, `geco_green()`, `geco_orange()`, `geco_ramp()` | Continuous colour ramps where the end colours are associated with EFGs |
| `scale_colour_geco_c()`, `scale_fill_geco_c()` | ggplot2 scales using the continuous colour ramps |
| `geco_discrete()` | A discrete palette of up to 10 colours associated with EFGs that stay distinguishable under colour vision deficiency |
| `scale_colour_geco_d()`, `scale_fill_geco_d()` | ggplot2 scales using the discrete palette |

## Examples

``` r
library(geco)
```

### Look up tables

To access the pixel values, names, codes and colours, use
`geco_{level}_data()`, where `{level}` is `efg`, `biome` or `realm`. The
output is a dataframe with one row per class, and columns for the pixel
value, code, name and hex colour code. The `NODATA` and `NOTREF` classes
are included.

``` r
geco_realm_data() |> head(n = 4)
#>                        realm realm_code              realm_name realm_hex_code
#> 1                    No data     NODATA                 No data        #FFFFFF
#> 2              T Terrestrial          T             Terrestrial        #3F8E33
#> 3             S Subterranean          S            Subterranean        #CE8E34
#> 4 SF Subterranean-Freshwater         SF Subterranean-Freshwater        #D55B41
#>   realm_rgb_code realm_pixel_value
#> 1    255,255,255                 0
#> 2      63,142,51                 1
#> 3     206,142,52                 2
#> 4      213,91,65                 3
```

`geco_lookup()` gives the biome and realm of every EFG, with the pixel
values, codes and names for each level.

``` r
geco_lookup() |> head(n = 4)
#>                                                  efg efg_code
#> 1                                            No data   NODATA
#> 2      T1.1 Tropical/Subtropical lowland rainforests     T1.1
#> 3 T1.2 Tropical/Subtropical dry forests and thickets     T1.2
#> 4      T1.3 Tropical/Subtropical montane rainforests     T1.3
#>                                        efg_name efg_pixel_value
#> 1                                       No data               0
#> 2      Tropical/Subtropical lowland rainforests               1
#> 3 Tropical/Subtropical dry forests and thickets               2
#> 4      Tropical/Subtropical montane rainforests               3
#>                             biome biome_code                   biome_name
#> 1                         No data     NODATA                      No data
#> 2 T1 Tropical-subtropical forests         T1 Tropical-subtropical forests
#> 3 T1 Tropical-subtropical forests         T1 Tropical-subtropical forests
#> 4 T1 Tropical-subtropical forests         T1 Tropical-subtropical forests
#>   biome_pixel_value         realm realm_code  realm_name realm_pixel_value
#> 1                 0       No data     NODATA     No data                 0
#> 2                 1 T Terrestrial          T Terrestrial                 1
#> 3                 1 T Terrestrial          T Terrestrial                 1
#> 4                 1 T Terrestrial          T Terrestrial                 1
#>   standalone_efg
#> 1          False
#> 2          False
#> 3          False
#> 4          False
```

The data include two special classes: `NODATA` (no data, pixel value 0)
and `NOTREF` (not referable to the typology, pixel value 255).

`geco_translate()` translates a vector from one column of these tables
to another, for example from EFG pixel values to biome codes:

``` r
geco_translate(c(1, 4, 120), from = "efg_pixel_value", to = "biome_code")
#> [1] "T1" "T1" "M1"

library(dplyr)
data.frame(
  efg_code = c("T1.1", "T7.4", "M1.2")
) |>
  mutate(efg_pixel_value = geco_translate(efg_code, from = "efg_code", to = "efg_pixel_value"),
         efg_name = geco_translate(efg_code, from = "efg_code", to = "efg_name"),
         realm_name = geco_translate(efg_code, from = "efg_code", to = "realm_name"))
#>   efg_code efg_pixel_value                                 efg_name  realm_name
#> 1     T1.1               1 Tropical/Subtropical lowland rainforests Terrestrial
#> 2     T7.4              49          Urban and industrial ecosystems Terrestrial
#> 3     M1.2             121                             Kelp forests      Marine
```

### Colours

The colour palettes are named vectors of hex codes. By default the
vector is named with the long class name, but the codes or pixel values
can be used instead:

``` r
geco_biome() |> head(n = 4)
#>                                   No data 
#>                                 "#FFFFFF" 
#>           T1 Tropical-subtropical forests 
#>                                 "#008452" 
#> T2 Temperate-boreal forests and woodlands 
#>                                 "#007767" 
#>       T3 Shrublands and shrubby woodlands 
#>                                 "#00686F"

geco_biome("biome_code") |> head(n = 4)
#>    NODATA        T1        T2        T3 
#> "#FFFFFF" "#008452" "#007767" "#00686F"
```

You can use this named vector directly in ggplot2 with
`scale_colour_manual()` or `scale_fill_manual()`.

``` r
library(ggplot2)

data.frame(
  biome_code = c("T1", "T4", "T5", "M1", "F1"),
  x = 1:5,
  y = 1:5
) |> ggplot(aes(x, y, colour = biome_code)) +
  geom_point(size = 5) +
  scale_colour_manual(values = geco_biome("biome_code")) + 
  theme_bw()
```

<img src="man/figures/README-ggplot0-1.png" width="100%" />

To get the colours of only one biome or one realm, you can subset the
EFG colours by biome or realm, and the biome colours by realm. Visualise
the colours with `view = TRUE`. Here, `invisible()` is used to stop the
named vector of hex codes being printed.

``` r
geco_efg("efg_code", biome = "T1", view = TRUE) |> invisible()
```

<img src="man/figures/README-subset-1.png" width="100%" />

The full lists of colours for each level of the typology are provided at
the end of this document.

### Ggplot integration

The palettes can be used directly in ggplot2 with the
`scale_colour_{level}()` functions. By deafult, the naming column is the
long name, but you can use `naming_column` to change it to the code or
pixel value. The `scale_fill_{level}()` functions do the same for fills.

``` r
library(ggplot2)

dat <- data.frame(
  biome_code = c("T1", "T4", "T5", "M1", "F1"),
  x = 1:5,
  y = 1:5
)

ggplot(dat, aes(x, y, colour = biome_code)) +
  geom_point(size = 5) +
  scale_colour_biome(naming_column = "biome_code") + 
  theme_bw()
```

<img src="man/figures/README-ggplot-1.png" width="100%" />

### Raster colour tables

`geco_coltab()` returns the colours in the form raster software uses to
colour a map of pixel values. It is a plain data frame, so `geco` does
not depend on any raster package.

``` r
head(geco_coltab("efg"), n = 3)
#>   value red green blue alpha
#> 1     0 255   255  255   255
#> 2     1  50   160  107   255
#> 3     2  82   188  133   255
```

### General colour palettes (continuous and discrete)

There are also a series of other colour palettes available for
continuous and discrete variables which are not EFGs, biomes, or realms.
All these palettes use colours associated with EFGs, so they provide
consistency in the visualisations.

`geco_blue()`, `geco_purple()`, `geco_green()` and `geco_orange()`
return a ramp of `n` colours between the colours of two EFGs, with
`reverse = TRUE` to flip it. Use them for continuous variables in
ggplot2 with `scale_fill_geco_c()` and `scale_colour_geco_c`.

<img src="man/figures/palette-ramps.png" alt="Four colour ramps of nine steps: blue, purple, green and orange" width="70%" />

``` r
geco_purple(5)
#> [1] "#5653A6" "#7E76BC" "#A49BD2" "#CAC2E8" "#F1EBFF"
geco_ramp("purple", 3, reverse = TRUE)
#> [1] "#F1EBFF" "#A49BD2" "#5653A6"

ggplot(faithfuld, aes(waiting, eruptions, fill = density)) +
  geom_raster() +
  scale_fill_geco_c("purple") + 
  theme_bw()
```

<img src="man/figures/README-ramps-1.png" width="100%" />

`geco_discrete()` returns up to 10 EFG colours chosen to stay
distinguishable under simulated colour vision deficiency. The palettes
are nested, so `geco_discrete(4)` is the first four colours of
`geco_discrete(10)`. Use them for discrete variables in ggplot2 with
`scale_fill_geco_d()` and `scale_colour_geco_d()`.

<img src="man/figures/palette-discrete.png" alt="Ten discrete colours chosen to stay distinguishable under colour vision deficiency, labelled with their EFG codes" width="80%" />

``` r
geco_discrete(4)
#> [1] "#5E4300" "#C0B5FF" "#F2D918" "#008767"

ggplot(mpg, aes(class, fill = class)) +
  geom_bar() +
  scale_fill_geco_d() + 
  theme_bw()
```

<img src="man/figures/README-discrete-1.png" width="100%" />

## Versions and internet access

`geco` includes a snapshot of each released version of the Atlas
metadata files, so it works offline and gives the same results for a
given version of the package. By default the newest bundled version is
used. To see which versions are bundled:

``` r
geco_versions()
#> [1] "v1_0_0"
```

To download the most recent files from the metadata repository instead,
for example if a newer version has been released since you installed
`geco`, use `version = "latest"` (needs internet):

``` r
geco_efg_data(version = "latest")
```

## Documentation

- **Package tutorial:** Run `vignette("geco")` for a walkthrough of
  lookup tables, colour palettes, ggplot2 scales, raster colour tables,
  and version pinning.
- **Function reference:** Run `help(package = "geco")` (or `?geco_efg`,
  `?geco_lookup`, etc.) in R to view help pages for individual
  functions.
- **Metadata specifications and source files:** The pixel value and
  colour palette definitions, CSV files, and metadata documentation are
  maintained in the Global Ecosystems Atlas [metadata
  repository](https://github.com/Global-Ecosystems-Atlas/metadata).
- **Project and typology background:** See the [Global Ecosystems
  Atlas](https://globalecosystemsatlas.org/) website and the [IUCN
  Global Ecosystem Typology](https://global-ecosystems.org/) for broader
  project documentation and typology descriptions.

## Changelog

Changes between versions of `geco` are recorded in [NEWS.md](NEWS.md)
(also accessible in R via `news(package = "geco")`). Changes to the
underlying pixel values and colour palettes are tracked in the [metadata
repository](https://github.com/Global-Ecosystems-Atlas/metadata).

## Issue tracking

Please report bugs, request features, or share feedback by opening an
issue in [GitHub
Issues](https://github.com/Global-Ecosystems-Atlas/geco/issues). For
issues related to the underlying pixel values or colour definitions
themselves, please open an issue in the [metadata
repository](https://github.com/Global-Ecosystems-Atlas/metadata/issues).

## Licence and citation

- **Code:** The R package code in this repository is released under [CC0
  1.0 Universal (CC0 1.0) Public Domain
  Dedication](https://creativecommons.org/publicdomain/zero/1.0/).
- **Data:** The bundled and fetched data—including the colour palettes,
  pixel values, and lookup tables—are sourced from the Global Ecosystems
  Atlas [metadata
  repository](https://github.com/Global-Ecosystems-Atlas/metadata) and
  are licensed under a [Creative Commons Attribution 4.0 International
  (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/) licence.
- **Citation:** To cite `geco` in publications, run `citation("geco")`
  in R. When reusing the colour palettes, pixel values, or lookup
  tables, please attribute the [Global Ecosystems
  Atlas](https://globalecosystemsatlas.org/).

## Contact

For questions about `geco`, please contact Dr Alys Young at
<alys.young@jcu.edu.au>.

## Acknowledgements

This work is part of the [Global Ecosystems
Atlas](https://globalecosystemsatlas.org/) initiative and uses code and
data produced by the [Global Ecology
Lab](https://www.globalecologylab.org/) at James Cook University.

A huge thank-you to the talented [Eleanor
Stern](https://github.com/erstern) for the hex logo.

## Full list of colours

The full lists of colours for each level of the typology are shown here.

<img src="man/figures/palette-efg.png" alt="Colours of the 110 ecosystem functional groups and the two special classes, with hex codes" width="100%" />

<img src="man/figures/palette-biome.png" alt="Colours of the 27 biomes and the two special classes, with hex codes" width="100%" />

<img src="man/figures/palette-realm.png" alt="Colours of the 12 realms and the two special classes, with hex codes" width="100%" />
