function [rx1, rx2, rx3, rx4, sigPower] = propagateWake(tx, fs, txPos, rxPos, c, lambda, dAnt, extraDelayM, wakeSamples, channel, scene, txHeight, rxHeight)
% The tower has already been transmitting. The recording starts at wakeSamples.
% Two periods are kept so a PSS near the end still has its SSS after it.
% All four antennas share that recording start.
if nargin < 10
    channel = "matlab";
end
if nargin < 11
    scene = "empty";
end
if nargin < 12
    txHeight = 0;
end
if nargin < 13
    rxHeight = 0;
end
channel = towercheck.parseChannel(channel);
if channel == "sionna"
    link = towercheck.sionnaPaths(txPos, rxPos, scene, txHeight, rxHeight);
    if isempty(link.paths)
        error("towercheck:sionna", "%s", link.reason);
    end
    [rx1, rx2, rx3, rx4, sigPower] = towercheck.applyPaths(tx, fs, link.paths, c, lambda, dAnt, extraDelayM, wakeSamples);
    return
end
delayM = towercheck.linkDelay(txPos, rxPos, extraDelayM, channel, scene, txHeight, rxHeight);
flight = round(delayM / c * fs);
gain = 1 / max(norm(txPos - rxPos), 1);
[east, north] = towercheck.horizontalSines(txPos, rxPos);
n = numel(tx);
k = (0:(2 * n - 1)).';
src = mod(wakeSamples - flight + k, n) + 1;
rx1 = gain * tx(src);
stepE = exp(1j * 2 * pi * dAnt * east / lambda);
stepN = exp(1j * 2 * pi * dAnt * north / lambda);
rx2 = rx1 * stepE;
rx3 = rx1 * stepN;
rx4 = rx1 * stepE * stepN;
sigPower = gain^2;
end
