function [rx1, rx2, rx3, rx4] = receiveSnapshot(tx, fs, txPos, rxPos, snrDb, c, lambda, dAnt, extraDelayM, channel, scene, txHeight, rxHeight)
% One noisy observation on the four-antenna square. Each antenna has its own noise draw.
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
[a1, a2, a3, a4, sigPower] = towercheck.propagate(tx, fs, txPos, rxPos, c, lambda, dAnt, extraDelayM, channel, scene, txHeight, rxHeight);
rx1 = towercheck.addNoise(a1, sigPower, snrDb);
rx2 = towercheck.addNoise(a2, sigPower, snrDb);
rx3 = towercheck.addNoise(a3, sigPower, snrDb);
rx4 = towercheck.addNoise(a4, sigPower, snrDb);
end
