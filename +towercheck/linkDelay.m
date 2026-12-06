function delayM = linkDelay(txPos, rxPos, extraDelayM, channel, scene, txHeight, rxHeight)
% Path length in meters. Sionna supplies the flight, then any inserted delay is added.
% scene is used only when channel is "sionna". Heights are meters above the ground.
if nargin < 4
    channel = "matlab";
end
if nargin < 5
    scene = "empty";
end
if nargin < 6
    txHeight = 0;
end
if nargin < 7
    rxHeight = 0;
end
channel = towercheck.parseChannel(channel);
scene = towercheck.parseScene(scene);
txHeight = towercheck.parseHeight(txHeight);
rxHeight = towercheck.parseHeight(rxHeight);
if channel == "sionna"
    link = towercheck.sionnaPaths(txPos, rxPos, scene, txHeight, rxHeight);
    if isempty(link.paths)
        error("towercheck:sionna", "%s", link.reason);
    end
    delayM = link.distanceM + extraDelayM;
else
    delayM = towercheck.slantRange(txPos, rxPos, txHeight, rxHeight) + extraDelayM;
end
end
