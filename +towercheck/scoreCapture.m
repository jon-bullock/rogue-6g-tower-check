function R = scoreCapture(S, R, name, tx, txPos, uePos, extraDelayM, wake, channel, scene, towerHeight, phoneHeight, predHeight, predPos)
% Build one capture and score it with the autoencoder and the path.
% wake is "fixed" or "random". channel is "matlab" or "sionna".
% scene is used only when channel is "sionna".
% towerHeight is the transmitter. phoneHeight is the receiver. Both are meters.
% predHeight is the enrolled tower. It defaults to towerHeight.
if nargin < 8
    wake = "fixed";
end
if nargin < 9
    channel = "matlab";
end
if nargin < 10
    scene = "empty";
end
if nargin < 11
    towerHeight = 0;
end
if nargin < 12
    phoneHeight = 0;
end
if nargin < 13 || isempty(predHeight)
    predHeight = towerHeight;
end
if nargin < 14
    predPos = [];
end
wake = towercheck.parseWake(wake);
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
towerHeight = towercheck.parseHeight(towerHeight);
phoneHeight = towercheck.parseHeight(phoneHeight);
predHeight = towercheck.parseHeight(predHeight);
if channel == "sionna"
    reason = towercheck.sionnaBlock(scene, txPos, towerHeight, uePos, phoneHeight);
    if strlength(reason) > 0
        R = towercheck.skipScore(R, name, reason);
        return
    end
end
if isempty(predPos)
    predPos = txPos;
end
if wake == "fixed"
    [rx1, rx2, rx3, rx4] = towercheck.receiveSnapshot(tx, S.fs, txPos, uePos, S.snrDb, S.c, S.lambda, S.dAnt, extraDelayM, channel, scene, towerHeight, phoneHeight);
    R = towercheck.scoreMeasured(S, R, name, rx1, rx2, rx3, rx4, uePos, [], [], predHeight, phoneHeight, predPos);
else
    wakeSamples = randi([0, numel(tx) - 1]);
    [rx1, rx2, rx3, rx4] = towercheck.receiveWake(tx, S.fs, txPos, uePos, S.snrDb, S.c, S.lambda, S.dAnt, extraDelayM, wakeSamples, channel, scene, towerHeight, phoneHeight);
    R = towercheck.scoreMeasured(S, R, name, rx1, rx2, rx3, rx4, uePos, wakeSamples, numel(tx), predHeight, phoneHeight, predPos);
end
end
