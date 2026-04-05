% Interactive particle diameter measurement for TEM images.
global sliderValue;
sliderValue = 0.5;

[filename, pathname] = uigetfile({'*.tif;*.tiff', 'TIFF images (*.tif, *.tiff)'}, 'Select a TIFF image');
if isequal(filename, 0)
    disp('No file selected. Operation cancelled.');
    return;
end

img = imread(fullfile(pathname, filename));
if size(img, 3) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end

hFig = figure('Name', 'Loaded TIFF Image', 'NumberTitle', 'off');
drawnow;
hFig.WindowState = 'maximized';
imshow(img_gray, []);

scaleBarSize = inputdlg('Enter the scale bar size (for example: 100 um):', 'Scale Bar Size', 1, {'100'});
if isempty(scaleBarSize)
    disp('No scale value provided. Operation cancelled.');
    return;
end

scaleBarSize = str2double(scaleBarSize{1});
if isnan(scaleBarSize) || scaleBarSize <= 0
    error('Scale bar size must be a positive numeric value.');
end

title('Select the two endpoints of the scale bar');
[x, ~] = ginput(2);
pixelDist = abs(x(2) - x(1));
if pixelDist <= 0
    error('The selected scale bar length must be greater than zero.');
end

unitsPerPixel = scaleBarSize / pixelDist;

title('Select a point. Everything below that row will be cropped.');
[~, y_crop] = ginput(1);
y_crop = max(1, min(size(img_gray, 1), round(y_crop)));
img_gray = img_gray(1:y_crop, :);

imshow(img_gray, []);

img_gray = im2double(img_gray);

hFig = figure('Name', 'Threshold Selection', 'NumberTitle', 'off');
uicontrol('Style', 'slider', 'Min', 0, 'Max', 1, 'Value', sliderValue, ...
    'Units', 'normalized', 'Position', [0.1 0.01 0.8 0.05], ...
    'Callback', @(src, ~) updateImage(img_gray, src.Value));

imshow(img_gray, []);
title('Adjust the slider, then close this window to continue');
uiwait(hFig);

threshold = sliderValue;
bw = img_gray > threshold;
bw = bwareaopen(bw, 100);

cc = bwconncomp(bw);
stats = regionprops(cc, 'EquivDiameter');
diameters = [stats.EquivDiameter] * unitsPerPixel;

diameters_str = sprintf('%.2f\n', diameters);
disp('Copy the values below into Excel if needed:');
disp(diameters_str);

function updateImage(img, val)
    global sliderValue;
    bw = img > val;
    imshow(bw, []);
    sliderValue = val;
end
