% Interactive TEM rod and sphere counting workflow.
global sliderValue;
sliderValue = 0.5;

[filename, pathname] = uigetfile({'*.jpg;*.jpeg;*.png;*.tif;*.tiff', 'Supported images'}, 'Select an image');
if isequal(filename, 0)
    disp('No file selected. Operation cancelled.');
    return;
end

img = imread(fullfile(pathname, filename));

hFig = figure('Name', 'Loaded Image', 'NumberTitle', 'off');
drawnow;
hFig.WindowState = 'maximized';
imshow(img, []);

scaleBarSize = inputdlg('Enter the scale bar size (for example: 100 nm):', 'Scale Bar Size', 1, {'100'});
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
y_crop = max(1, min(size(img, 1), round(y_crop)));

if size(img, 3) == 3
    img_gray = rgb2gray(img);
else
    img_gray = img;
end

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
bw = img_gray < threshold;
bw = bwareaopen(bw, 100);

cc = bwconncomp(bw);
stats = regionprops(cc, 'MajorAxisLength', 'MinorAxisLength', 'Orientation', 'PixelList');

if isempty(stats)
    disp('No objects were detected with the selected threshold.');
    return;
end

aspectRatio = [stats.MajorAxisLength] ./ [stats.MinorAxisLength];
diameters = [stats.MinorAxisLength] * unitsPerPixel;
rodMask = aspectRatio > 1.2;

minDiameter = 20;
maxDiameter = 100;
sphereMask = aspectRatio <= 1.2 & diameters >= minDiameter & diameters <= maxDiameter;

rods = stats(rodMask);
rodLengths = [rods.MajorAxisLength] * unitsPerPixel;
rodWidths = [rods.MinorAxisLength] * unitsPerPixel;

spheres = stats(sphereMask);
sphereDiameters = diameters(sphereMask);

prompt = {'Enter max rod length (nm):', 'Enter min rod length (nm):', 'Enter max rod width (nm):', 'Enter min rod width (nm):'};
defaults = {'300', '50', '100', '20'};
answer = inputdlg(prompt, 'Rod Filter Parameters', 1, defaults);
if isempty(answer)
    disp('No filter parameters provided. Operation cancelled.');
    return;
end

maxLength = str2double(answer{1});
minLength = str2double(answer{2});
maxWidth = str2double(answer{3});
minWidth = str2double(answer{4});

finalRodMask = rodLengths >= minLength & rodLengths <= maxLength & ...
    rodWidths >= minWidth & rodWidths <= maxWidth;

filteredRods = rods(finalRodMask);
filteredRodLengths = rodLengths(finalRodMask);
filteredRodWidths = rodWidths(finalRodMask);

imshow(img_gray, []);
hold on;
for i = 1:numel(filteredRods)
    plot(filteredRods(i).PixelList(:, 1), filteredRods(i).PixelList(:, 2), 'r.', 'MarkerSize', 15);
    fprintf('Rod %d: Length = %.2f nm, Width = %.2f nm\n', i, filteredRodLengths(i), filteredRodWidths(i));
end

for j = 1:numel(spheres)
    plot(spheres(j).PixelList(:, 1), spheres(j).PixelList(:, 2), 'b.', 'MarkerSize', 15);
    fprintf('Sphere %d: Diameter = %.2f nm\n', j, sphereDiameters(j));
end
hold off;

fprintf('Number of rods: %d\n', numel(filteredRods));
fprintf('Number of spheres: %d\n', numel(spheres));

function updateImage(img, val)
    global sliderValue;
    bw = img < val;
    imshow(bw, []);
    sliderValue = val;
end
