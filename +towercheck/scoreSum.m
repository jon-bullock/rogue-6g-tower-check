function R = scoreSum(S, R, name, tx, legitPos, roguePos, uePos, scale, wake, channel, scene, towerHeight, phoneHeight, rogueHeight)
% Add both arrivals, then one noise floor, then score that sum.
% wake is "fixed" or "random". channel is "matlab" or "sionna".
% Both arrivals share one recording start, one channel, and one scene.
% towerHeight is the legitimate site. rogueHeight defaults to that same height.
% The phone uses phoneHeight. The path prediction uses the legitimate height.
if nargin < 9
    wake = "fixed";
end
if nargin < 10
    channel = "matlab";
end
if nargin < 11
    scene = "empty";
end
if nargin < 12
    towerHeight = 0;
end
if nargin < 13
    phoneHeight = 0;
end
if nargin < 14 || isempty(rogueHeight)
    rogueHeight = towerHeight;
end
wake = towercheck.parseWake(wake);
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
towerHeight = towercheck.parseHeight(towerHeight);
phoneHeight = towercheck.parseHeight(phoneHeight);
rogueHeight = towercheck.parseHeight(rogueHeight);
if channel == "sionna"
    legitReason = towercheck.sionnaBlock(scene, legitPos, towerHeight, uePos, phoneHeight);
    rogueReason = towercheck.sionnaBlock(scene, roguePos, rogueHeight, uePos, phoneHeight);
    parts = strings(0, 1);
    if strlength(legitReason) > 0
        parts(end + 1) = "Legitimate site: " + legitReason;
    end
    if strlength(rogueReason) > 0
        parts(end + 1) = "Rogue: " + rogueReason;
    end
    if ~isempty(parts)
        R = towercheck.skipScore(R, name, strjoin(parts, " "));
        return
    end
end
if wake == "fixed"
    [a1, a2, a3, a4, pLegit] = towercheck.propagate(tx, S.fs, legitPos, uePos, S.c, S.lambda, S.dAnt, 0, channel, scene, towerHeight, phoneHeight);
    [b1, b2, b3, b4, pRogue] = towercheck.propagate(tx, S.fs, roguePos, uePos, S.c, S.lambda, S.dAnt, 0, channel, scene, rogueHeight, phoneHeight);
else
    wakeSamples = randi([0, numel(tx) - 1]);
    [a1, a2, a3, a4, pLegit] = towercheck.propagateWake(tx, S.fs, legitPos, uePos, S.c, S.lambda, S.dAnt, 0, wakeSamples, channel, scene, towerHeight, phoneHeight);
    [b1, b2, b3, b4, pRogue] = towercheck.propagateWake(tx, S.fs, roguePos, uePos, S.c, S.lambda, S.dAnt, 0, wakeSamples, channel, scene, rogueHeight, phoneHeight);
end
b1 = scale * b1;
b2 = scale * b2;
b3 = scale * b3;
b4 = scale * b4;
pRogue = scale^2 * pRogue;
floorPower = max(pLegit, pRogue);
s1 = towercheck.addNoise(towercheck.addWaveforms(a1, b1), floorPower, S.snrDb);
s2 = towercheck.addNoise(towercheck.addWaveforms(a2, b2), floorPower, S.snrDb);
s3 = towercheck.addNoise(towercheck.addWaveforms(a3, b3), floorPower, S.snrDb);
s4 = towercheck.addNoise(towercheck.addWaveforms(a4, b4), floorPower, S.snrDb);
if wake == "fixed"
    R = towercheck.scoreMeasured(S, R, name, s1, s2, s3, s4, uePos, [], [], towerHeight, phoneHeight, legitPos);
else
    R = towercheck.scoreMeasured(S, R, name, s1, s2, s3, s4, uePos, wakeSamples, numel(tx), towerHeight, phoneHeight, legitPos);
end
end
