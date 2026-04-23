
<!-- README.md is generated from README.Rmd. Please edit that file -->

# geco

<!-- badges: start -->
<!-- badges: end -->

Geco is the R colour package for Global ECOsystems mapping. The goal of
geco is to provide easy access to the numeric values assigned to classes
in the Global Ecosystem Typology and to colour palettes used in the
Global Ecosystems Atlas. This package draws on information stored in the
Global Ecosystem Typology [metadata
repository](https://github.com/Global-Ecosystems-Atlas/metadata) hosted
on github.

Geco is currently under-development and we would appreciate feedback and
notification of errors.

## Installation

You can install the development version of geco from
[GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("Global-Ecosystems-Atlas/geco")
```

## Access pixel values and look up tables

Geco provide seamless access to the numeric values assigned to classes
in the Global Ecosystem Typology and tables to convert between ecosystem
functional groups (EFGs, level 3), biomes (level 2), and realms (level
1). For example, to access the realm pixel values:

``` r
# Load the package
library(geco)

# Access the realm pixel values
geco_realm_data()
#>                                Realm Realm_Code                    Realm_Name
#> 1                            No Data       <NA>                       No Data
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
#>    PixelValue HexCode         RGB
#> 1           0 #FFFFFF 255,255,255
#> 2           1 #3F8E33   63,142,51
#> 3           2 #CE8E34  206,142,52
#> 4           3 #D55B41   213,91,65
#> 5           4 #ABAA37  171,170,55
#> 6           5 #2F675C   47,103,92
#> 7           6 #4EACB0  78,172,176
#> 8           7 #853E90  133,62,144
#> 9           8 #2860C4   40,96,196
#> 10          9 #484992   72,73,146
#> 11         10 #BF3250   191,50,80
```

To access the table with the full list of EFGs and their corresponding
biomes and realms, and the pixel values, codes, and names for each of
these levels:

``` r
geco_lookup_df <- geco_lookup()

head(geco_lookup_df)
#>                                                            efg efg_code
#> 1                                                      No Data     <NA>
#> 2                T1.1 Tropical/Subtropical lowland rainforests     T1.1
#> 3           T1.2 Tropical/Subtropical dry forests and thickets     T1.2
#> 4                T1.3 Tropical/Subtropical montane rainforests     T1.3
#> 5                                  T1.4 Tropical heath forests     T1.4
#> 6 T2.1 Boreal and temperate high montane forests and woodlands     T2.1
#>                                                  efg_name efg_pixel_value
#> 1                                                 No Data               0
#> 2                Tropical/Subtropical lowland rainforests               1
#> 3           Tropical/Subtropical dry forests and thickets               2
#> 4                Tropical/Subtropical montane rainforests               3
#> 5                                  Tropical heath forests               4
#> 6 Boreal and temperate high montane forests and woodlands               7
#>                                       biome biome_code
#> 1                                   No Data       <NA>
#> 2           T1 Tropical-subtropical forests         T1
#> 3           T1 Tropical-subtropical forests         T1
#> 4           T1 Tropical-subtropical forests         T1
#> 5           T1 Tropical-subtropical forests         T1
#> 6 T2 Temperate-boreal forests and woodlands         T2
#>                               biome_name biome_pixel_value         realm
#> 1                                No Data                 0       No Data
#> 2           Tropical-subtropical forests                 1 T Terrestrial
#> 3           Tropical-subtropical forests                 1 T Terrestrial
#> 4           Tropical-subtropical forests                 1 T Terrestrial
#> 5           Tropical-subtropical forests                 1 T Terrestrial
#> 6 Temperate-boreal forests and woodlands                 2 T Terrestrial
#>   realm_code  realm_name realm_pixel_value
#> 1       <NA>     No Data                 0
#> 2          T Terrestrial                 1
#> 3          T Terrestrial                 1
#> 4          T Terrestrial                 1
#> 5          T Terrestrial                 1
#> 6          T Terrestrial                 1
```

## Colours

You can also access the colour palettes developed by the Global
Ecosystems Atlas. Palettes for the biomes and realms are not currently
supported but will be soon. To access the colour palette for ecosystems:

    #>                                                      No Data 
    #>                                                    "#FFFFFF" 
    #>                T1.1 Tropical/Subtropical lowland rainforests 
    #>                                                    "#32A06B" 
    #>           T1.2 Tropical/Subtropical dry forests and thickets 
    #>                                                    "#52BC85" 
    #>                T1.3 Tropical/Subtropical montane rainforests 
    #>                                                    "#6FD9A1" 
    #>                                  T1.4 Tropical heath forests 
    #>                                                    "#8DF7BD" 
    #> T2.1 Boreal and temperate high montane forests and woodlands 
    #>                                                    "#006051" 
    #>                             T2.2 Deciduous temperate forests 
    #>                                                    "#329483" 
    #>                      T2.3 Oceanic cool temperate rainforests 
    #>                                                    "#54B2A0" 
    #>                       T2.4 Warm temperate laurophyll forests 
    #>                                                    "#73D1BE" 
    #>                           T2.5 Temperate pyric humid forests 
    #>                                                    "#92F0DD" 
    #>       T2.6 Temperate pyric sclerophyll forests and woodlands 
    #>                                                    "#BBF0E5" 
    #>                      T3.1 Seasonally dry tropical shrublands 
    #>                                                    "#34878E" 
    #>           T3.2 Seasonally dry temperate heath and shrublands 
    #>                                                    "#57A7AE" 
    #>                               T3.3 Cool temperate heathlands 
    #>                                                    "#78C8CF" 
    #>            T3.4 Young rocky pavements, lava flows and screes 
    #>                                                    "#9AEAF1" 
    #>                                        T4.1 Trophic savannas 
    #>                                                    "#FFD21C" 
    #>                                  T4.2 Pyric tussock savannas 
    #>                                                    "#FFA134" 
    #>                                        T4.3 Hummock savannas 
    #>                                                    "#FF9110" 
    #>                                     T4.4 Temperate woodlands 
    #>                                                    "#FF6B00" 
    #>                           T4.5 Temperate subhumid grasslands 
    #>                                                    "#D36E00" 
    #>                                      T5.1 Semi-desert steppe 
    #>                                                    "#FFD279" 
    #>            T5.2 Succulent or Thorny deserts and semi-deserts 
    #>                                                    "#EEC471" 
    #>                T5.3 Sclerophyll hot deserts and semi-deserts 
    #>                                                    "#B38E3E" 
    #>                           T5.4 Cool deserts and semi-deserts 
    #>                                                    "#886716" 
    #>                                      T5.5 Hyper-arid deserts 
    #>                                                    "#5E4300" 
    #>           T6.1 Ice sheets, glaciers and perennial snowfields 
    #>                                                    "#DBDBDB" 
    #>    T6.2 Polar/alpine cliffs, screes, outcrops and lava flows 
    #>                                                    "#C7C7C7" 
    #>                                T6.3 Polar tundra and deserts 
    #>                                                    "#B8B8B8" 
    #>              T6.4 Temperate alpine grasslands and shrublands 
    #>                                                    "#A8A8A8" 
    #>               T6.5 Tropical alpine grasslands and herbfields 
    #>                                                    "#949494" 
    #>                                        T7.1 Annual croplands 
    #>                                                    "#FF14A1" 
    #>                                T7.2 Sown pastures and fields 
    #>                                                    "#CA0079" 
    #>                                             T7.3 Plantations 
    #>                                                    "#AA005F" 
    #>                         T7.4 Urban and industrial ecosystems 
    #>                                                    "#8B0047" 
    #>            T7.5 Derived semi-natural pastures and old fields 
    #>                                                    "#6C0030" 
    #>                                           S1.1 Aerobic caves 
    #>                                                    "#C0AC14" 
    #>                                      S1.2 Endolithic systems 
    #>                                                    "#F2D918" 
    #>                        S2.1 Anthropogenic subterranean voids 
    #>                                                    "#9DBF3D" 
    #>                          SF1.1 Underground streams and pools 
    #>                                                    "#D49686" 
    #>                                 SF1.2 Groundwater ecosystems 
    #>                                                    "#FFB5A1" 
    #>                    SF2.1 Water pipes and subterranean canals 
    #>                                                    "#FB9DC4" 
    #>                          SF2.2 Flooded mines and other voids 
    #>                                                    "#C67E8C" 
    #>                                       SM1.1 Anchialine caves 
    #>                                                    "#569B49" 
    #>                                       SM1.2 Anchialine pools 
    #>                                                    "#008767" 
    #>                                              SM1.3 Sea caves 
    #>                                                    "#006E79" 
    #>              TF1.1 Tropical flooded forests and peat forests 
    #>                                                    "#73B898" 
    #>                TF1.2 Subtropical/temperate forested wetlands 
    #>                                                    "#8EE3BB" 
    #>                                      TF1.3 Permanent marshes 
    #>                                                    "#9FFFD3" 
    #>                            TF1.4 Seasonal floodplain marshes 
    #>                                                    "#93D699" 
    #>                              TF1.5 Episodic arid floodplains 
    #>                                                    "#AFD6B3" 
    #>                TF1.6 Boreal, temperate and montane peat bogs 
    #>                                                    "#C1F195" 
    #>                              TF1.7 Boreal and temperate fens 
    #>                                                    "#DFF1CF" 
    #>                                F1.1 Permanent upland streams 
    #>                                                    "#C4FFBE" 
    #>                                F1.2 Permanent lowland rivers 
    #>                                                    "#ABF5A3" 
    #>                          F1.3 Freeze-thaw rivers and streams 
    #>                                                    "#7EE5AA" 
    #>                                 F1.4 Seasonal upland streams 
    #>                                                    "#51D4B1" 
    #>                                 F1.5 Seasonal lowland rivers 
    #>                                                    "#47BA9B" 
    #>                                    F1.6 Episodic arid rivers 
    #>                                                    "#3A9C82" 
    #>                                    F1.7 Large lowland rivers 
    #>                                                    "#2D7763" 
    #>                        F2.1 Large permanent freshwater lakes 
    #>                                                    "#D6FBFF" 
    #>                        F2.2 Small permanent freshwater lakes 
    #>                                                    "#B8F8FF" 
    #>                               F2.3 Seasonal freshwater lakes 
    #>                                                    "#85F3FF" 
    #>                            F2.4 Freeze-thaw freshwater lakes 
    #>                                                    "#42ECFF" 
    #>                              F2.5 Ephemeral freshwater lakes 
    #>                                                    "#1CD8ED" 
    #>                           F2.6 Permanent salt and soda lakes 
    #>                                                    "#19BED1" 
    #>                                    F2.7 Ephemeral salt lakes 
    #>                                                    "#009DB1" 
    #>                              F2.8 Artesian springs and oases 
    #>                                                    "#007A8A" 
    #>                           F2.9 Geothermal pools and wetlands 
    #>                                                    "#005C6B" 
    #>                                       F2.10 Subglacial lakes 
    #>                                                    "#004252" 
    #>                                        F3.1 Large reservoirs 
    #>                                                    "#C4FFBE" 
    #>                         F3.2 Constructed lacustrine wetlands 
    #>                                                    "#ABF5A3" 
    #>                                            F3.3 Rice paddies 
    #>                                                    "#90DAA0" 
    #>                                    F3.4 Freshwater aquafarms 
    #>                                                    "#51D4B1" 
    #>                              F3.5 Canals, ditches and drains 
    #>                                                    "#47BA9B" 
    #>                               FM1.1 Deepwater coastal inlets 
    #>                                                    "#D43A99" 
    #>           FM1.2 Permanently open riverine estuaries and bays 
    #>                                                    "#F960BA" 
    #>       FM1.3 Intermittently closed and open lakes and lagoons 
    #>                                                    "#FF83DC" 
    #>                                        M1.1 Seagrass meadows 
    #>                                                    "#F1EBFF" 
    #>                                            M1.2 Kelp forests 
    #>                                                    "#E9E0FF" 
    #>                                      M1.3 Photic coral reefs 
    #>                                                    "#E0D3FF" 
    #>                                M1.4 Shellfish beds and reefs 
    #>                                                    "#C0B5FF" 
    #>                     M1.5 Photo-limited marine animal forests 
    #>                                                    "#A197FE" 
    #>                                    M1.6 Subtidal rocky reefs 
    #>                                                    "#897CFE" 
    #>                                      M1.7 Subtidal sand beds 
    #>                                                    "#6F66EE" 
    #>                                     M1.8 Subtidal mud plains 
    #>                                                    "#5E56D1" 
    #>                                         M1.9 Upwelling zones 
    #>                                                    "#5653A6" 
    #>                                   M1.10 Rhodolith/Maërl beds 
    #>                                                    "#3C3973" 
    #>                                 M2.1 Epipelagic ocean waters 
    #>                                                    "#CEA8FE" 
    #>                                 M2.2 Mesopelagic ocean water 
    #>                                                    "#B781FA" 
    #>                               M2.3 Bathypelagic ocean waters 
    #>                                                    "#A474E0" 
    #>                              M2.4 Abyssopelagic ocean waters 
    #>                                                    "#9569CC" 
    #>                                                 M2.5 Sea ice 
    #>                                                    "#704F99" 
    #>                           M3.1 Continental and island slopes 
    #>                                                    "#1B7693" 
    #>                                       M3.2 Submarine canyons 
    #>                                                    "#2192B5" 
    #>                                          M3.3 Abyssal plains 
    #>                                                    "#27AED8" 
    #>                          M3.4 Seamounts, ridges and plateaus 
    #>                                                    "#52BEE0" 
    #>                                 M3.5 Deepwater biogenic beds 
    #>                                                    "#9CDAED" 
    #>                              M3.6 Hadal trenches and troughs 
    #>                                                    "#A8EAFF" 
    #>                   M3.7 Chemosynthetic-based-ecosystems (CBE) 
    #>                                                    "#DBF7FF" 
    #>                         M4.1 Submerged artificial structures 
    #>                                                    "#994A8E" 
    #>                                        M4.2 Marine aquafarms 
    #>                                                    "#7B2E72" 
    #>                                       MT1.1 Rocky shorelines 
    #>                                                    "#8782D2" 
    #>                                       MT1.2 Muddy shorelines 
    #>                                                    "#A49EF0" 
    #>                                       MT1.3 Sandy shorelines 
    #>                                                    "#C2BAFF" 
    #>                              MT1.4 Boulder and cobble shores 
    #>                                                    "#E0D7FF" 
    #>                      MT2.1 Coastal shrublands and grasslands 
    #>                                                    "#726BDA" 
    #>                    MT2.2 Large seabird and pinniped colonies 
    #>                                                    "#5651A6" 
    #>                                  MT3.1 Artificial shorelines 
    #>                                                    "#CEC9FF" 
    #>                                  MFT1.1 Coastal river deltas 
    #>                                                    "#AC676D" 
    #>                     MFT1.2 Intertidal forests and shrublands 
    #>                                                    "#89474E" 
    #>                      MFT1.3 Coastal saltmarshes and reedbeds 
    #>                                                    "#672931" 
    #>                                                   NA No Data 
    #>                                                    "#FFFFFF"
