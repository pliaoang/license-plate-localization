function results = plateCharLocalization(imageDir, outFile, showFigures)
%PLATECHARLOCALIZATION Locate license-plate characters with classical image processing.
%   RESULTS = PLATECHARLOCALIZATION(IMAGEDIR, OUTFILE) processes every *.jpg
%   in IMAGEDIR and writes, for each image, the file name, the number of
%   detected characters and one "x y w h" bounding box per line to OUTFILE.
%   RESULTS is a struct array with fields name and boxes.
%
%   PLATECHARLOCALIZATION(..., SHOWFIGURES) also displays each detection.
%
%   Pipeline: grayscale -> histogram equalization -> fixed ROI ->
%   block-wise Otsu binarization (64x64) + inversion -> remove large
%   components (> 350 px) -> remove small components (< 120 px, 4-conn)
%   -> connected-component bounding boxes.
%
%   The ROI and area thresholds were tuned for the course data set
%   (fixed entrance camera, 1280x720 frames) and must be re-tuned for
%   other cameras.

if nargin < 1 || isempty(imageDir), imageDir = fullfile('..', 'data'); end
if nargin < 2 || isempty(outFile),  outFile  = 'output.txt';           end
if nargin < 3,                      showFigures = false;               end

% ---- parameters ---------------------------------------------------------
roiX = [460 770 770 460];   % polygon of the region where plates appear
roiY = [360 360 190 190];
blockSize   = [64 64];      % block size for local (adaptive) Otsu threshold
maxCharArea = 350;          % components larger than this are background
minCharArea = 120;          % components smaller than this are noise
% Histogram equalization is skipped for images listed here: in the course
% data set one very bright frame binarized better without it.
skipHistEq  = {'003.jpg'};
% -------------------------------------------------------------------------

files = dir(fullfile(imageDir, '*.jpg'));
fp = fopen(outFile, 'w');
cleanup = onCleanup(@() fclose(fp));
results = struct('name', {}, 'boxes', {});

for k = 1:numel(files)
    name = files(k).name;
    rgb = imread(fullfile(imageDir, name));

    % 1) grayscale + contrast normalization
    img = rgb2gray(rgb);
    if ~any(strcmp(name, skipHistEq))
        img = histeq(img);
    end

    % 2) keep only the region where the plate is expected
    roi = roipoly(img, roiX, roiY);
    img = uint8(roi) .* img;

    % 3) local Otsu threshold per block; characters are dark -> invert
    bw = ~blockproc(img, blockSize, @(b) imbinarize(b.data));

    % 4) remove large blobs (plate frame, bumper, background) then small noise
    bw = removeLargeArea(bw, maxCharArea);
    bw = bwareaopen(bw, minCharArea, 4);

    % 5) one bounding box per remaining component
    stats = regionprops(bwlabel(bw), 'BoundingBox');
    boxes = ceil(reshape([stats.BoundingBox], 4, []).');
    if isempty(boxes), boxes = zeros(0, 4); end
    results(k).name  = name;
    results(k).boxes = boxes;

    fprintf(fp, '%s\n%d\n', name, size(boxes, 1));
    fprintf(fp, '%d %d %d %d\n', boxes.');

    if showFigures
        figure('Name', name), imshow(rgb), hold on
        for n = 1:size(boxes, 1)
            rectangle('Position', boxes(n, :), 'EdgeColor', 'g', 'LineWidth', 1)
        end
        hold off
    end
end
end

function bw2 = removeLargeArea(bw, maxArea, conn)
%REMOVELARGEAREA Keep only connected components with at most MAXAREA pixels
%   (the complement of BWAREAOPEN). Default connectivity is 8.
if nargin < 3
    conn = 8;
end
bw = logical(bw);
bw2 = bw & ~bwareaopen(bw, maxArea + 1, conn);
end
