# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.14.1] - 2027-01-01

### Fixes

* Fix regressions in visual state indicators in `PAINT`
* Offer default save paths in `MAP` and `TILE`

## [0.14.0] - 2026-12-19

### New Features

* `CLEAN` program to optimize pictures
* Repainter can delete elements inside or outside a rectangle
* Editors offer more choices upon exiting

### Fixes

* Paint editor color prompts work while in XOR mode

## [0.13.0] - 2026-09-27

### New Features

* DHRLIB entry points for stashing aux/C00..aux/E00 in HGR screen holes
    - This has to do with allowing stashed fonts to coexist with the RAM disk
    - game library only

## [0.12.0] - 2026-08-23

### New Features

* Better `CONFIG` program
* Editors support multiple fonts

### Fixes

* Fix a bug in the tile editor

## [0.11.2] - 2026-07-26

### Fixes

* fix regression due to the last fix

## [0.11.1] - 2026-07-19

### Fixes

* fix issue with movement of denizen at end of records

## [0.11.0] - 2026-07-12

### New Features

* DHRLIB entry points for denizen movement (game library only)
* DHRLIB optimizations

### Breaking Changes

* denizen interface has changed
* submap header has changed

## [0.10.2] - 2026-06-27

### Fixes

* Header generation works better
* Standardize more docstrings

## [0.10.1] - 2026-06-21

### Fixes

* Fix bug that could spoil aux-state after `&and` or `&or`
* Standardize more docstrings

### New Features

* Build creates a header file for the game library

## [0.10.0] - 2026-05-31

### Fixes

* Output redirection to DHGR works better in immediate mode
* Painter no longer errors out on edge positioned trapezoids
* Build refinements

### New Features

* `&input` ampersand (game library only)

## [0.9.0] - 2026-04-12

### New Features

* `&pul > 0` pulls a byte without saving the value (game library only)

### Breaking Changes

* `&get` syntax changed (game library only)

## [0.8.0] - 2026-03-29

### New Features

* faster text (game library only)
* `&get` ampersand (game library only)

## [0.7.1] - 2026-02-22

### Fixes

* Update library images that were not updated in release 0.7.0
* Build script updates all library images

## [0.7.0] - 2026-02-16

### Fixes

* Exclude some unnecessary code from MAPLIB

### New Features

* Add `&psh16` and `&map(addr)`
* Text and tiles respond to `NORMAL` and `INVERSE`
* Text might render a little faster

### Breaking Changes

* `&mode` no longer affects text or tiles

## [0.6.0] - 2025-12-14

### New Features

* Map operations can be factored for better integration into compression schemes
* Redirected output is safe to invoke from either main or aux text pages
* Script to build game versions of libraries assembled at $800
* `&clear` defaults to current cursor and window margins
* `_bound` controls whether CMOS checker is included (omitting saves space)

### New Behaviors

* Submap views are always copied to the input buffer before display
* Ampersands restore the caller's actual PAGE2 state rather than assuming MAIN

## [0.5.0] - 2025-11-09

### Fixes

* Correct documentation concerning pages 12 and 13 of auxiliary memory

### New Features

* Provide hooks for extension libraries
* Add `&den` operation to locate denizen record
* Mapper can display auxiliary records
* Mapper can set denizen's auxiliary field

## [0.4.0] - 2025-10-26

### Fixes

* Tiler can discard changes even if there was a dither
* Tiler warns that preview scan is not reversible

### New Features

* Map denizens are supported
* Character output can be hooked to DHGR screen

### Removed Features

* Printing to the DHGR screen in immediate mode

### Breaking Changes

* `&PRINT` is replaced with `&PR#` and regular `PRINT`
* Extended glyphs in `CHR$` are referenced starting from 5

## [0.3.0] - 2025-05-04

### New Features

* Hard drive installer
* Repainter brought into parity with other editors
* Option to discard changes to a tile
* Configuration of default tiles

## [0.2.0] - 2025-03-30

### Fixes

* Fix an issue with north/south ghost cells

### New Features

* Mapper handles multi-level maps

## [0.1.1] - 2025-03-23

### Fixes

* Allow user to ESC from dithering a tile
* Tile incompatibilities are better handled
* Painter restores prefix upon exit

## [0.1.0] - 2025-03-15

### Fixes

* Fix possible error when exiting mapper
* Update system requirements in WOZ metadata
* Fix issues with large tiles

### New Features

* Tiler interface is improved
* Configuration of default paths
* Map and tile optimizations

### Breaking Changes

* Tile format has changed
    - v0.0.0 tiles can be converted using scripts/dev/upgradeTiles.py

## [0.0.0] - 2025-02-01

Initial release