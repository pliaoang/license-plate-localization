# License Plate Character Localization with Classical Image Processing

> **Course:** Introduction to Image Processing (U3172), National Taipei University, Fall 2022  |  Team of 3 (my part: baseline algorithm)

A MATLAB pipeline that finds the individual characters of a license plate in frames from a fixed entrance camera and outputs one bounding box per character — using only classical operations (histogram equalization, local thresholding, connected components), no learning. The project received a score of 93.6.

![Pipeline](docs/figures/pipeline.png)

*Plate numbers are pixelated in this figure.*

## Overview

The input is a set of 1280×720 photos of cars stopping at a parking-lot entrance, all taken by the same camera. For every image the program must report how many characters it found and the `x y w h` box of each one. Because the camera is fixed, the plate always appears in roughly the same area, so the task becomes: isolate that area, turn the dark characters into clean blobs, and reject everything that is not character-sized.

## Method

1. **Grayscale + histogram equalization** — normalizes lighting between sunny and shaded frames.
2. **Fixed ROI** — a polygon around the area where plates appear; everything else is set to zero.
3. **Block-wise Otsu thresholding** — the ROI is split into 64×64 blocks and each block gets its own Otsu threshold (`blockproc` + `imbinarize`), which copes with shadows across the plate better than one global threshold. The result is inverted so the dark characters become foreground.
4. **Remove large blobs** — connected components larger than 350 px (plate frame, grille, bumper edges) are discarded with `removeLargeArea`, the complement of `bwareaopen`.
5. **Remove small noise** — components smaller than 120 px (4-connectivity) are discarded.
6. **Bounding boxes** — `regionprops` returns one box per remaining component.

Each image produces an entry in `output.txt`:

```
019.jpg
6
583 263 16 27
600 263 17 28
622 264 15 27
...
```

## Usage

Requires MATLAB with the Image Processing Toolbox.

```matlab
cd matlab
results = plateCharLocalization('path/to/images', 'output.txt');        % write boxes
plateCharLocalization('path/to/images', 'output.txt', true);           % also show detections
```

The course images are not included (they show real license plates). The ROI polygon and the area thresholds at the top of `plateCharLocalization.m` were tuned for that camera and need re-tuning for other footage.

## Project Structure

```
matlab/plateCharLocalization.m   full pipeline, writes output.txt
matlab/removeLargeArea.m         keeps only components up to a given area
docs/figures/pipeline.png        intermediate results from the project presentation
```
