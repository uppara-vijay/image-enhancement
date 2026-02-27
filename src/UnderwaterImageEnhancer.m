classdef UnderwaterImageEnhancer
    properties
        OriginalImage
        PreprocessedImage
        LocalEnhancedImage
        FinalEnhancedImage
    end
    
    methods
        function obj = UnderwaterImageEnhancer(imagePath)
            % Load the image
            obj.OriginalImage = imread(imagePath);
            figure, imshow(obj.OriginalImage), title('Original Underwater Image');
        end
        
        function obj = preprocess(obj)
            % Convert image to HSV color space for better color correction
            hsvImg = rgb2hsv(obj.OriginalImage);
            % White balance correction using histogram normalization
            hsvImg(:,:,3) = histeq(hsvImg(:,:,3));
            obj.PreprocessedImage = hsv2rgb(hsvImg);
            
            % Display preprocessed image
            figure, imshow(obj.PreprocessedImage), title('Preprocessed Image (White Balanced)');
        end
        
        function obj = localEnhancement(obj)
            % Convert image to grayscale to extract intensity information
            grayImg = rgb2gray(obj.PreprocessedImage);
            
            % Apply Adaptive Histogram Equalization locally
            enhancedGray = adapthisteq(grayImg, 'ClipLimit', 0.02);
            
            % Merge enhanced intensity back to color channels
            obj.LocalEnhancedImage = obj.PreprocessedImage;
            obj.LocalEnhancedImage(:,:,1) = obj.PreprocessedImage(:,:,1) .* (enhancedGray ./ grayImg);
            obj.LocalEnhancedImage(:,:,2) = obj.PreprocessedImage(:,:,2) .* (enhancedGray ./ grayImg);
            obj.LocalEnhancedImage(:,:,3) = obj.PreprocessedImage(:,:,3) .* (enhancedGray ./ grayImg);
            
            % Display local enhancement results
            figure, imshow(obj.LocalEnhancedImage), title('Locally Enhanced Image');
        end
        
        function obj = finalEnhancement(obj)
            % Apply bilateral filtering to reduce noise while preserving edges
            obj.FinalEnhancedImage = imbilatfilt(obj.LocalEnhancedImage);
            
            % Display final enhancement result
            figure, imshow(obj.FinalEnhancedImage), title('Final Enhanced Image');
        end
    
        function saveResult(obj, outputPath)
            % Save final image
            imwrite(obj.FinalEnhancedImage, outputPath);
            disp(['Enhanced image saved to: ', outputPath]);
        end
    end
end

