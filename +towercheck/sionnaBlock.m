function reason = sionnaBlock(scene, txPos, txHeight, rxPos, rxHeight)
% Empty when this Sionna link has at least one arrival.
% Otherwise the reason names the missing paths and any radio outside the scene box.
link = towercheck.sionnaPaths(txPos, rxPos, scene, txHeight, rxHeight);
if ~isempty(link.paths)
    reason = "";
    return
end
reason = string(link.reason);
extra = towercheck.outsideScene(scene, txPos, txHeight, "Transmitter");
phone = towercheck.outsideScene(scene, rxPos, rxHeight, "Phone");
if strlength(extra) > 0
    reason = reason + " " + extra;
end
if strlength(phone) > 0
    reason = reason + " " + phone;
end
end
