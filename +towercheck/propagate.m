function [rx1, rx2, rx3, rx4, sigPower] = propagate(tx, fs, txPos, rxPos, c, lambda, dAnt, extraDelayM, channel, scene, txHeight, rxHeight)
% Delay the wave by the path length, then place it on the four-antenna square.
% "sionna" adds the direct path, wall bounces, and the corner bend.
% Heights are meters above the ground.
if nargin < 9
    channel = "matlab";
end
if nargin < 10
    scene = "empty";
end
if nargin < 11
    txHeight = 0;
end
if nargin < 12
    rxHeight = 0;
end
channel = towercheck.parseChannel(channel);
if channel == "sionna"
    link = towercheck.sionnaPaths(txPos, rxPos, scene, txHeight, rxHeight);
    if isempty(link.paths)
        error("towercheck:sionna", "%s", link.reason);
    end
    [rx1, rx2, rx3, rx4, sigPower] = towercheck.applyPaths(tx, fs, link.paths, c, lambda, dAnt, extraDelayM);
    return
end
delayM = towercheck.linkDelay(txPos, rxPos, extraDelayM, channel, scene, txHeight, rxHeight);
delaySamples = max(0, round(delayM / c * fs));
gain = 1 / max(norm(txPos - rxPos), 1);
[east, north] = towercheck.horizontalSines(txPos, rxPos);
clean = [zeros(delaySamples, 1); gain * tx(:); zeros(64, 1)];
rx1 = clean;
[rx2, rx3, rx4] = cornerCopies(clean, east, north, lambda, dAnt);
sigPower = gain^2;
end

function [rx2, rx3, rx4] = cornerCopies(rx1, east, north, lambda, dAnt)
stepE = exp(1j * 2 * pi * dAnt * east / lambda);
stepN = exp(1j * 2 * pi * dAnt * north / lambda);
rx2 = rx1 * stepE;
rx3 = rx1 * stepN;
rx4 = rx1 * stepE * stepN;
end
