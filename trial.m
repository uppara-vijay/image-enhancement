clc;
clear all;
close all;

% Select image file using file browser
fileName = uigetfile('*.*');

% Read and convert image to double precision for processing
RGB = imread(fileName);
RGB = im2double(RGB);

% Display the original image
figure; imshow(RGB);
title('Original Underwater Image');
pause(1);

% Create an object of the class UnderwaterImageEnhancer
enhancer = UnderwaterImageEnhancer(fileName);

% Preprocess the image for white balance correction
enhancer = enhancer.preprocess();

% Display preprocessed image
figure; imshow(enhancer.PreprocessedImage);
title('Preprocessed Image (White Balanced)');
pause(1);

% Perform local enhancement
enhancer = enhancer.localEnhancement();

% Display local enhancement results
figure; imshow(enhancer.LocalEnhancedImage);
title('Locally Enhanced Image');
pause(1);

% Perform final enhancement
enhancer = enhancer.finalEnhancement();

% Display final enhancement result
figure; imshow(enhancer.FinalEnhancedImage);
title('Colour feature enhanced Image');
pause(1);

% Define output adjustment parameters for contrast and gamma correction
contrastclip = 0.01; % [0 0.5] - Contrast clipping threshold
gammaadj = 1;       % [0 Inf] - Gamma adjustment (1 for no change)
alph = 0.5;         % [0 1] - Blending factor for CLAHE and contrast adjustment
lam = [620 540 450]; % Wavelengths in nanometers for RGB channels

% Compute blam values (attenuation coefficients)
blam = (-0.00113 * lam + 1.62517);

% B_lam is the top 0.1% of each channel
Blam = permute(quantile(RGB, 1 - 0.001, [1 2]), [1 3 2]);

% Calculate attenuation coefficient ratios
cgcr = (blam(2) * Blam(1)) / (blam(1) * Blam(2));
cbcr = (blam(3) * Blam(1)) / (blam(1) * Blam(3));

% Compute weights for color channels
wrgb = [1 cgcr cbcr] / (1 + cgcr + cbcr);

% Apply color weighting to construct new image
Rnew = imapplymatrix(wrgb, RGB);
RGBnew = RGB;
RGBnew(:, :, 1) = Rnew;

% Display weighted image
figure; imshow(RGBnew);
title('Color Weighted Image');
pause(1);

% Adjust contrast and gamma
inlim = stretchlim(RGBnew, contrastclip); % Get input limits for adjustment
RGBcont = imadjust(RGBnew, inlim, [0 1], gammaadj); % Adjust contrast and gamma

% Apply CLAHE (Contrast Limited Adaptive Histogram Equalization) to reduce haze
RGBahq = zeros(size(RGBnew));
for c = 1:3
    RGBahq(:, :, c) = adapthisteq(RGBnew(:, :, c), 'distribution', 'rayleigh');
end

% Blend contrast/gamma adjustment with CLAHE result
RGBnew = RGBcont * alph + RGBahq * (1 - alph);

% Display final adjusted image
figure; imshow(RGBnew);
title('Final Adjusted Underwater Image');

