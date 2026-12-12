% Recover a grayscale image with missing pixels using iterative SVD.
projectFolder = fileparts(mfilename('fullpath'));
inputFile = fullfile(projectFolder, 'data', 'untitled1.png');
outputFolder = fullfile(projectFolder, 'results');
threshold = 0.01;
ranks = [10, 60];
numIter = 20;

img = imread(inputFile);
if size(img, 3) == 3
    img = rgb2gray(img);
end
Y = im2double(img);
damagedMask = Y <= threshold;
knownMask = ~damagedMask;

if ~any(knownMask(:))
    error('The threshold masks every pixel. Choose a lower threshold.');
end
if any(ranks < 1 | ranks > min(size(Y)) | ranks ~= fix(ranks))
    error('Use integer ranks between 1 and the smaller image dimension.');
end
if numIter < 1 || numIter ~= fix(numIter)
    error('Use a positive integer number of iterations.');
end

singularValues = svd(Y);
energy = cumsum(singularValues.^2) / sum(singularValues.^2);

if ~exist(outputFolder, 'dir')
    mkdir(outputFolder);
end
fprintf('Masked pixels: %.2f%%\n', 100 * nnz(damagedMask) / numel(Y));

figure('Name', 'Recovery comparison', 'NumberTitle', 'off');
subplot(1, numel(ranks) + 2, 1);
imshow(Y, [0 1]);
title('Damaged input');
subplot(1, numel(ranks) + 2, 2);
imshow(damagedMask);
title('Missing-pixel mask');

history = zeros(numIter, numel(ranks));
rankLabels = cell(1, numel(ranks));
for i = 1:numel(ranks)
    k = ranks(i);
    [Xrec, relChange] = svd_image_recovery_gray(Y, knownMask, k, numIter);
    history(:, i) = relChange;
    rankLabels{i} = sprintf('Rank %d', k);
    subplot(1, numel(ranks) + 2, i + 2);
    imshow(Xrec, [0 1]);
    title(rankLabels{i});

    filename = sprintf('recovered-rank-%d.png', k);
    imwrite(Xrec, fullfile(outputFolder, filename));
    fprintf('Rank %d: input energy %.2f%%, final relative change %.6f\n', ...
        k, 100 * energy(k), history(end, i));
end

figure('Name', 'Singular values and cumulative energy', 'NumberTitle', 'off');
subplot(1, 2, 1);
plot(singularValues, 'LineWidth', 1.5);
grid on;
xlabel('Component number');
ylabel('Singular value');
title('Singular values');
subplot(1, 2, 2);
plot(energy, 'LineWidth', 1.5);
grid on;
xlabel('Number of components');
ylabel('Cumulative energy');
title('Cumulative energy');

figure('Name', 'Convergence of iterative SVD recovery', 'NumberTitle', 'off');
plot(1:numIter, history, 'LineWidth', 1.5);
grid on;
xlabel('Iteration');
ylabel('Relative change');
legend(rankLabels, 'Location', 'best');

function [X, relChange] = svd_image_recovery_gray(Y, knownMask, rankK, numIter)
    X = Y;
    meanValue = mean(Y(knownMask));
    X(~knownMask) = meanValue;

    relChange = zeros(numIter, 1);

    for iter = 1:numIter
        Xold = X;
        [U, S, V] = svd(X, 'econ');
        Xlow = U(:, 1:rankK) * S(1:rankK, 1:rankK) * V(:, 1:rankK)';
        X = Xlow;
        X(knownMask) = Y(knownMask);
        X(X < 0) = 0;
        X(X > 1) = 1;
        denominator = norm(Xold, 'fro');
        if denominator == 0
            denominator = 1;
        end

        relChange(iter) = norm(X - Xold, 'fro') / denominator;
    end
end
