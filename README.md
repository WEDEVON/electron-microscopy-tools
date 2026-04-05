# Electron Microscopy Analyze

## What this project does

This project contains MATLAB tools for routine electron microscopy image processing and measurement. The final kept scripts cover three tasks:

- converting DM3 microscopy files into enhanced JPG images
- measuring approximate particle diameters from TEM images
- separating and counting rod-like versus sphere-like particles from thresholded microscopy images

## Why I built it

I built these scripts to reduce repetitive manual work during microscopy analysis. Instead of exporting files manually or measuring features one by one, the scripts let me batch-convert raw microscope files, calibrate images with a scale bar, crop away labels, and interactively extract measurements.

## Technologies used

- MATLAB
- Image Processing Toolbox
- interactive figure controls (`ginput`, sliders, dialogs)
- DM3 file parsing for DigitalMicrograph exports

## Installation

1. Install MATLAB.
2. Make sure the Image Processing Toolbox is available.
3. Open this project folder in MATLAB.

## Input format

- `DM3_to_JPG` expects numbered `.dm3` files in the current working folder, such as `1.dm3`, `2.dm3`, and so on.
- `measure_particle_diameter.m` expects a TEM `.tif` or `.tiff` image selected interactively.
- `count_tem_rods_and_spheres.m` expects a microscopy image selected interactively and uses a visible scale bar for calibration.

## How to run

Convert numbered `.dm3` files into JPG images:

```matlab
cd('electron_microscopy_analyze/DM3_to_JPG')
convert_dm3_series_to_jpg
```

Measure particle diameters from a TEM image:

```matlab
cd('electron_microscopy_analyze/EM_counts')
measure_particle_diameter
```

Count rods and spheres from a TEM image:

```matlab
cd('electron_microscopy_analyze/EM_counts')
count_tem_rods_and_spheres
```

## Example result

- `convert_dm3_series_to_jpg.m` reads sequential `.dm3` files, enhances them, and exports `.jpg` images.
- `measure_particle_diameter.m` prints equivalent diameters that can be copied into Excel.
- `count_tem_rods_and_spheres.m` overlays detected rods in red and spheres in blue, then prints counts and measurements in the MATLAB console.

## Notes

- This repository is released under the MIT License. See `LICENSE`.
- The scripts are meant for interactive analysis, so several steps depend on manual point selection and threshold adjustment.

## Project structure

```text
electron_microscopy_analyze/
- DM3_to_JPG/
  - convert_dm3_series_to_jpg.m
  - read_dm_file.m
- EM_counts/
  - count_tem_rods_and_spheres.m
  - measure_particle_diameter.m
- LICENSE
- README.md
- requirements.txt
```
