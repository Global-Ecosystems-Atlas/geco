
<!-- README.md is generated from README.Rmd. Please edit that file -->

# geco: An R colour package for mapping global ecosystems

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
| `geco_{level}()` | A named vector of hex colour codes. Use `view = TRUE` to plot the colours |
| `scale_colour_{level}()` | A ggplot2 colour scale |
| `geco_lookup()` | A table with the EFG, biome and realm of every EFG, with pixel values and codes |

## Pixel values and look up tables

To access the pixel values, names, codes and colours of the realms:

``` r
library(geco)

geco_realm_data()
#>                                realm realm_code                    realm_name
#> 1                            No data     NODATA                       No data
#> 2                      T Terrestrial          T                   Terrestrial
#> 3                     S Subterranean          S                  Subterranean
#> 4         SF Subterranean-Freshwater         SF       Subterranean-Freshwater
#> 5             SM Subterranean-Marine         SM           Subterranean-Marine
#> 6          TF Terrestrial-Freshwater         TF        Terrestrial-Freshwater
#> 7                       F Freshwater          F                    Freshwater
#> 8               FM Freshwater-Marine         FM             Freshwater-Marine
#> 9                           M Marine          M                        Marine
#> 10             MT Marine-Terrestrial         MT            Marine-Terrestrial
#> 11 MFT Marine-Freshwater-Terrestrial        MFT Marine-Freshwater-Terrestrial
#> 12                     Not referable     NOTREF                 Not referable
#>    realm_hex_code realm_rgb_code realm_pixel_value
#> 1         #FFFFFF    255,255,255                 0
#> 2         #3F8E33      63,142,51                 1
#> 3         #CE8E34     206,142,52                 2
#> 4         #D55B41      213,91,65                 3
#> 5         #ABAA37     171,170,55                 4
#> 6         #2F675C      47,103,92                 5
#> 7         #4EACB0     78,172,176                 6
#> 8         #853E90     133,62,144                 7
#> 9         #2860C4      40,96,196                 8
#> 10        #484992      72,73,146                 9
#> 11        #BF3250      191,50,80                10
#> 12        #FFFFFF    255,255,255               255
```

To convert between levels, `geco_lookup()` gives the biome and realm of
every EFG, with the pixel values, codes and names for each level:

``` r
lookup <- geco_lookup()

head(lookup)
#>                                                            efg efg_code
#> 1                                                      No data   NODATA
#> 2                T1.1 Tropical/Subtropical lowland rainforests     T1.1
#> 3           T1.2 Tropical/Subtropical dry forests and thickets     T1.2
#> 4                T1.3 Tropical/Subtropical montane rainforests     T1.3
#> 5                                  T1.4 Tropical heath forests     T1.4
#> 6 T2.1 Boreal and temperate high montane forests and woodlands     T2.1
#>                                                  efg_name efg_pixel_value
#> 1                                                 No data               0
#> 2                Tropical/Subtropical lowland rainforests               1
#> 3           Tropical/Subtropical dry forests and thickets               2
#> 4                Tropical/Subtropical montane rainforests               3
#> 5                                  Tropical heath forests               4
#> 6 Boreal and temperate high montane forests and woodlands               7
#>                                       biome biome_code
#> 1                                   No data     NODATA
#> 2           T1 Tropical-subtropical forests         T1
#> 3           T1 Tropical-subtropical forests         T1
#> 4           T1 Tropical-subtropical forests         T1
#> 5           T1 Tropical-subtropical forests         T1
#> 6 T2 Temperate-boreal forests and woodlands         T2
#>                               biome_name biome_pixel_value         realm
#> 1                                No data                 0       No data
#> 2           Tropical-subtropical forests                 1 T Terrestrial
#> 3           Tropical-subtropical forests                 1 T Terrestrial
#> 4           Tropical-subtropical forests                 1 T Terrestrial
#> 5           Tropical-subtropical forests                 1 T Terrestrial
#> 6 Temperate-boreal forests and woodlands                 2 T Terrestrial
#>   realm_code  realm_name realm_pixel_value standalone_efg
#> 1     NODATA     No data                 0          False
#> 2          T Terrestrial                 1          False
#> 3          T Terrestrial                 1          False
#> 4          T Terrestrial                 1          False
#> 5          T Terrestrial                 1          False
#> 6          T Terrestrial                 1          False
```

The data include two special classes: `NODATA` (no data, pixel value 0)
and `NOTREF` (not referable to the typology, pixel value 255).

## Colours

The colour palettes are named vectors of hex codes. By default the
vector is named with the long class name, but the codes or pixel values
can be used instead:

``` r
head(geco_biome())
#>                                   No data 
#>                                 "#FFFFFF" 
#>           T1 Tropical-subtropical forests 
#>                                 "#008452" 
#> T2 Temperate-boreal forests and woodlands 
#>                                 "#007767" 
#>       T3 Shrublands and shrubby woodlands 
#>                                 "#00686F" 
#>                T4 Savannas and grasslands 
#>                                 "#FFC01C" 
#>               T5 Deserts and semi-deserts 
#>                                 "#DFB664"

head(geco_biome("biome_code"))
#>    NODATA        T1        T2        T3        T4        T5 
#> "#FFFFFF" "#008452" "#007767" "#00686F" "#FFC01C" "#DFB664"
```

To see the colours, use `view = TRUE`:

``` r
invisible(geco_biome(view = TRUE))
```

<img src="man/figures/README-palette-view-1.png" width="100%" />

The palettes can be used directly in ggplot2 with the
`scale_colour_{level}()` functions:

``` r
library(ggplot2)
#> Warning: package 'ggplot2' was built under R version 4.4.3

dat <- data.frame(
  biome_code = c("T1", "T4", "T5", "M1", "F1"),
  x = 1:5,
  y = 1:5
)

ggplot(dat, aes(x, y, colour = biome_code)) +
  geom_point(size = 5) +
  scale_colour_biome(naming_column = "biome_code")
```

<img src="man/figures/README-ggplot-1.png" width="100%" />

See `vignette("geco")` for a full tutorial, including how to use pixel
values and how to do the same for EFGs and realms.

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

## Data source and licence

The pixel values and colour palettes are from the Global Ecosystems
Atlas [metadata
repository](https://github.com/Global-Ecosystems-Atlas/metadata), which
is licensed under a [Creative Commons Attribution 4.0 International
License](http://creativecommons.org/licenses/by/4.0/). Please attribute
the Global Ecosystems Atlas when you use them.
