clc;
clear;
close all;

fprintf('PI MENSAE TESS SIGNAL PROCESSING\n');

%% 1. LOAD REAL TESS DATA

data = readtable('pi_mensae_sector1.csv');

time = data.Time;
flux = data.Flux;

valid = isfinite(time) & isfinite(flux) & flux > 0;

time = time(valid);
flux = flux(valid);

fprintf('Original valid samples: %d\n', length(flux));

%% 2. REMOVE KNOWN SPACECRAFT JITTER REGION

% NASA tutorial identifies this interval as noisy

good = (time < 1346) | (time > 1350);

time = time(good);
flux = flux(good);

fprintf('Samples after jitter removal: %d\n', length(flux));

%% 3. NORMALIZE RAW FLUX

flux = flux / median(flux);

%% 4. REMOVE SLOW BRIGHTNESS VARIATIONS

% Moving median window: 1001 samples

baseline = movmedian(flux, 1001);

% Flatten the light curve

flat_flux = flux ./ baseline;

%% 5. REMOVE EXTREME OUTLIERS

residual = flat_flux - 1;

noise = 1.4826 * median(abs(residual - median(residual)));

% Six-sigma outlier rejection

good = abs(residual) < 6 * noise;

time = time(good);
flat_flux = flat_flux(good);

fprintf('Samples after outlier removal: %d\n', length(flat_flux));

%% 6. CALCULATE DIGITAL THRESHOLD

% Expected transit depth is approximately 300 ppm.
% Start with a 150 ppm threshold.

threshold = 1 - 150e-6;

% 12-bit representation:
% 2048 = normalized brightness of 1
% 1 ppm = approximately 1 digital count

scale = 1e6;

samples = round(2048 + (flat_flux - 1) * scale);

samples = max(0, min(4095, samples));

digital_threshold = round(2048 + (threshold - 1) * scale);

digital_threshold = max(0, min(4095, digital_threshold));

%% 7. EXPORT MEMORY FILE

fid = fopen('tess_samples.mem', 'w');

if fid == -1
    error('Cannot create tess_samples.mem');
end

for k = 1:length(samples)
    fprintf(fid, '%03X\n', samples(k));
end

fclose(fid);

%% 8. PLOT DETRENDED LIGHT CURVE

figure;

plot(time, (flat_flux - 1) * 1e6, 'b.');
hold on;

plot([min(time), max(time)], ...
     [-150, -150], 'r--', 'LineWidth', 1.5);

xlabel('Time (BTJD)');
ylabel('Relative Brightness (ppm)');

title('Pi Mensae - Detrended TESS Light Curve');

legend('Detrended brightness', '150 ppm threshold');

grid on;

%% 9. PHASE FOLD THE LIGHT CURVE

period = 6.2679;
epoch = 1325.504;

phase = mod(time - epoch + period/2, period) - period/2;

figure;

plot(phase * 24, (flat_flux - 1) * 1e6, 'b.');
hold on;

xlabel('Time from Transit Centre (hours)');
ylabel('Relative Brightness (ppm)');

title('Pi Mensae c - Phase Folded Light Curve');

xlim([-6, 6]);
grid on;

%% 10. CHECK CONSECUTIVE LOW SAMPLES

low = samples < digital_threshold;

d = diff([0; low(:); 0]);

starts = find(d == 1);
ends = find(d == -1) - 1;

durations = ends - starts + 1;

if isempty(durations)
    longest_dip = 0;
    fprintf('No below-threshold regions found.\n');
else
    longest_dip = max(durations);
    fprintf('Number of dip regions: %d\n', length(durations));
    fprintf('Longest dip: %d samples\n', longest_dip);
end

%% 11. DISPLAY FINAL RESULTS

fprintf('\n--- PROCESSING RESULTS ---\n');

fprintf('Remaining samples: %d\n', length(samples));

fprintf('Robust noise estimate: %.3f ppm\n', noise * 1e6);

fprintf('Detection threshold: %.1f ppm below baseline\n', 150);

fprintf('Digital threshold: %d\n', digital_threshold);

fprintf('Longest dip: %d samples\n', longest_dip);

fprintf('Memory file: tess_samples.mem\n');

fprintf('\nPROCESSING COMPLETE\n');