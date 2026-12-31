# Changelog

Release notes:

## Changelog from version 0.2.24 to version 0.2.25

### Changed

-

### Added

- `sun_angle`, which mimics the `sunAngle` in the R `oce` package.
- `moon_angle`, which mimics the `moonAngle` in the R `oce` package.
- `tz_offset`, which finds number of hours between a local time and UTC.



## Changelog from version 0.2.23 to version 0.2.24

### Changed

-

### Added

- astronomical functions, e.g. `sun_coordinates(t)`, `equatorial2local()` and
  `moon_position()`, plus some support functions. These are not documented well
  yet.

## Changelog from version 0.2.22 to version 0.2.23

### Changed

-

### Added

- `get_tidedata()` returns information about tidal constituents. This is useful
  generally, and it is a (small) step towards the possible addition of tidal
  analysis, comparable to `tidem()` in the `oce` R package.




## Changelog from version 0.2.21 to version 0.2.22

### Changed

- improve several functions related to section data, to handle wider formats
  and to allow for insertion of TEOS10 variables.

### Added

- `get_tide_gauge_file()` no longer returns the ID, which is of limited utility

- `get_tide_gauge_file()` gains a new argument, `use_cache`, to prevent unneeded downloads

- `read_rsk()` to read RBR "Ruskin" files.

- `downcast_sbe()` to find indices of a pressure vector that correspond to the
  downcast.



## Changelog from version 0.2.20 to version 0.2.21

### Changed

- Several `plot_*()` functions gain a `size` keyword argument (but not the
  corresponding mutating functions).

### Added

-



## Changelog from version 0.2.19 to version 0.2.20

### Changed

- `get_tide_gauge_file` can now download NOAA data as well as CHS data.

### Added

- `noaa_tide_gauge_url` returns a URL for NOAA tide-gauge data.


## Changelog from version 0.2.18 to version 0.2.19

### Changed

- `read_ctd_cnv` understands some more names for variables
- `read_ctd_cnv` sets up a metadata dictionary so that elements can be
-  retrieved with either the name in the data file, or the name in the returned
  `Ctd` value.
- `read_adp_rdi` now also reads temperature, salinity and pressure.

### Added

-



## Changelog from version 0.2.17 to version 0.2.18

### Changed

- All plotting functions (and documentation) has been moved from `Plots` to
  `Makie`, to increase usability for some important Oceanographic tasks,
  such as adding depth contours to a heatmap of ocean properties. Partly
  this is to provide new features, but another prime goal is to make
  the functions simpler to understand, by moving some parameters
  to a `kwargs` position.

- `plot_TS()` handles contouring levels better, with `:none` now replacing the
  value `0` and with `:auto` replacing the value `[]`.  This addresses issue
  106 on the development website. Note that the default actions remain
  unchanged.

### Added

- `differentiate_dem()` to form spatial derivatives of digital-elevation-model
  data.



## Changelog from version 0.2.16 to version 0.2.17

### Changed

- none

- BREAKING none

### Added

- `prune_glider_profiles()`



## Changelog from version 0.2.15 to version 0.2.16

### Changed

- none

- BREAKING none

### Added

- `magnetic_field()`



## Changelog from version 0.2.14 to version 0.2.15

### Changed

- `plot_amsr()` gains `fontsize` argument
- `summarize()` handles erroneous `_qc` values (i.e. neither Char nor Integer)

- BREAKING none

### Added

- none



## Changelog from version 0.2.13 to version 0.2.14

Release notes:

### Changed

- `get_amsr()` and `plot_amsr()` now handle all 4 data types (`daily`, `3day`, `weekly` and `monthly`)

- BREAKING none

### Added

 



## Changelog from version 0.2.11 to version 0.2.12

Release notes:

### Changed

- `get_file()` gains a new argument named `file`.

- `interpolate_barnes()` finds default `xr` and `yr` based not the number of
  values, but rather the number of distinct values. Also, the return value now
  holds `xr`, `yr`, `gamma` and `iterations`, so that a user can start with the
  default and then make adjustments.

- BREAKING improve freezing-curve drawing syntax. In `plot_TS()`, rename
  `draw_freezing` argument as `plot_freezing`. Rename `draw_freezing_curve!()`
  as `plot_freezing_curve!()`, and remove its `xlim` and `ylim` arguments.

### Added

- `OceanAnalysis.get_tide_gauge_file`
- `OceanAnalysis.get_tide_gauge_index`
- `OceanAnalysis.get_tide_gauge_metadata`



## Changelog from version 0.2.10 to version 0.2.11

Release notes:

### Changed

- `plot_ts()` can handle `color_by=""`.
- `plot_profile()` can handle `color_by=""`.

- BREAKING none yet

### Added

-



## Changelog from version 0.2.9 to version 0.2.10

Release notes:

### Changed

- `as_ctd()` accepts vector values of `longitude` and `latitude`.

- `plot_TS()` can colorize points, given new `color_by` argument.

- `plot_profile()` can colorize points, given new `color_by` argument.

- BREAKING none yet

### Added

- `decode_color_by()`.



## Changelog from version 0.2.7 to version 0.2.8

Release notes:

### Changed

- `plot_amsr` improvements, with new `draw_contours` argument.

- BREAKING none yet

### Added

- Add `add_freezing_curve!`.
- Add `get_erddap_index`.


## Changelog from version 0.2.6 to version 0.2.7

Release notes:

### Changed

- none yet

- BREAKING none yet

### Added

- `plot_TS_isopycnals` and `plot_TS_spiciness`, to add density and spiciness
contours to an existing TS plot. These are now used by `plot_TS`, but it can be
convenient for users to add contours for themselves.
- `ILD_KRH`, to calculate surface isothermal layer depth (ILD) using the Kara
et al. (2000) method.
- `MLD_KRH`, to calculate surface mixed layer depth (MLD) using the Kara
et al. (2000) method.

