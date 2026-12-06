function [slant, east, north] = sightLine(towerPos, towerHeight, uePos, phoneHeight)
% Straight-line slant range and the horizontal direction from the phone to the known tower.
[east, north] = towercheck.horizontalSines(towerPos, uePos);
slant = towercheck.slantRange(towerPos, uePos, towerHeight, phoneHeight);
end
