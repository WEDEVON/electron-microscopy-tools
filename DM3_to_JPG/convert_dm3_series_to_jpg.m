    prompt = {'How many files?'};
    num_title ='Input';
    num_lines =1;
    num_window =inputdlg(prompt,num_title,num_lines);
    num_windows = str2num(num_window{:});

for i = 1:num_windows
    name = sprintf('%01d', i);
    filename = [name, '.dm3'];

    if ~isfile(filename)
        warning(['The file ', filename, ' does not exist.']);
        continue;
    end

    [data, sx, units] = read_dm_file(filename);

    % Rotate the data 90 degrees clockwise
    rotatedData = rot90(data, -1);
    
    % Mirror the rotated image
    mirroredData = fliplr(rotatedData);
    
    % Convert data to grayscale in range [0, 1]
    normalizedData = mat2gray(mirroredData);
    
    % Enhance the contrast of the image
    adjustedData = imadjust(normalizedData);
    
    % Denoise the image
    denoisedData = wiener2(adjustedData, [5 5]);
    
    % Apply sharpening
    sharpenedData = imsharpen(denoisedData);
    
    % Convert the enhanced image to uint8 format for saving
    grayscaleData = uint8(255 * sharpenedData);

    
    % Save the image with the scale bar
    imwrite(grayscaleData, [name, '.jpg']);

    
%     % Compute FFT after zero-padding
%     paddedData = padarray(data, [size(data,1), size(data,2)], 'post');
%     fftResult = fftshift(fft2(paddedData));
%     
%     fftMagnitude = abs(fftResult);
%     fftLog = mat2gray(log(fftMagnitude + 1));
%     fftEnhanced = imadjust(fftLog, stretchlim(fftLog), []);
%     imshow(fftEnhanced);
%     
%     % Convert the FFT image to uint8 format for saving
%     fftGrayscale = uint8(255 * fftEnhanced);
%     
%     resizedImage = imresize(fftGrayscale, [4096 4096]);
% 
% 
%     % Now, you can save or process the resized image as needed
%     imwrite(resizedImage, [name, ' FFT.jpg']);
    

    close all;

end
