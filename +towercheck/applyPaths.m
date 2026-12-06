function [rx1, rx2, rx3, rx4, sigPower] = applyPaths(tx, fs, paths, c, lambda, dAnt, extraDelayM, wakeSamples)
% Add one delayed copy per Sionna path onto the four-antenna square.
% Antenna 1 sits at the phone. Antenna 2 is half a wavelength east.
% Antenna 3 is half a wavelength north. Antenna 4 is the far corner.
% An empty wakeSamples builds the fixed frame. A number builds the circular recording.
if nargin < 8
    wakeSamples = [];
end
tx = tx(:);
nTx = numel(tx);
extraSamples = round(extraDelayM / c * fs);
nPath = numel(paths);
delaySamples = zeros(nPath, 1);
gain = zeros(nPath, 1);
east = zeros(nPath, 1);
north = zeros(nPath, 1);
for k = 1:nPath
    delaySamples(k) = round(paths(k).tau * fs) + extraSamples;
    gain(k) = paths(k).real + 1j * paths(k).imag;
    east(k) = paths(k).sin_bearing;
    if ~isfield(paths, "north_bearing")
        error("towercheck:paths", "A Sionna path is missing the north component.");
    end
    north(k) = paths(k).north_bearing;
end
if isempty(wakeSamples)
    delaySamples = max(0, delaySamples);
    if nPath == 0
        rx1 = zeros(nTx, 1);
    else
        len = max(delaySamples) + nTx + 64;
        rx1 = zeros(len, 1);
    end
    rx2 = zeros(size(rx1));
    rx3 = zeros(size(rx1));
    rx4 = zeros(size(rx1));
    for k = 1:nPath
        span = (delaySamples(k) + 1):(delaySamples(k) + nTx);
        wave = gain(k) * tx;
        [p2, p3, p4] = phaseSteps(wave, east(k), north(k), lambda, dAnt);
        rx1(span) = rx1(span) + wave;
        rx2(span) = rx2(span) + p2;
        rx3(span) = rx3(span) + p3;
        rx4(span) = rx4(span) + p4;
    end
    sigPower = sum(abs(rx1).^2) / max(nTx, 1);
else
    k = (0:(2 * nTx - 1)).';
    rx1 = zeros(2 * nTx, 1);
    rx2 = zeros(2 * nTx, 1);
    rx3 = zeros(2 * nTx, 1);
    rx4 = zeros(2 * nTx, 1);
    for p = 1:nPath
        src = mod(wakeSamples - delaySamples(p) + k, nTx) + 1;
        wave = gain(p) * tx(src);
        [p2, p3, p4] = phaseSteps(wave, east(p), north(p), lambda, dAnt);
        rx1 = rx1 + wave;
        rx2 = rx2 + p2;
        rx3 = rx3 + p3;
        rx4 = rx4 + p4;
    end
    sigPower = mean(abs(rx1).^2);
end
end

function [p2, p3, p4] = phaseSteps(wave, east, north, lambda, dAnt)
% Phase of one path on the east antenna, the north antenna, and the far corner.
stepE = exp(1j * 2 * pi * dAnt * east / lambda);
stepN = exp(1j * 2 * pi * dAnt * north / lambda);
p2 = wave * stepE;
p3 = wave * stepN;
p4 = wave * stepE * stepN;
end
