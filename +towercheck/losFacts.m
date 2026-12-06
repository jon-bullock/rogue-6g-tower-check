function facts = losFacts(paths, towerPos, towerH, phonePos, phoneH, c, fs, gate)
% A valid direct path is a Sionna ray with no interaction, within one sample of
% the straight line, and pointing along that same horizontal direction.
% facts.los is 1 when such a ray is present. facts.directM is its length.
% facts.closestDirectGapM is the closest direct ray's length error, in meters.
[slant, lineEast, lineNorth] = towercheck.sightLine(towerPos, towerH, phonePos, phoneH);
facts.slantM = slant;
facts.los = 0;
facts.directM = NaN;
facts.closestDirectGapM = NaN;
facts.nRays = 0;
facts.nDirect = 0;
if isempty(paths)
    return
end
facts.nRays = numel(paths);
sampleM = c / fs;
best = Inf;
for k = 1:numel(paths)
    kind = "arrival";
    if isfield(paths, "kind")
        kind = strtrim(string(paths(k).kind));
    end
    if kind ~= "direct"
        continue
    end
    facts.nDirect = facts.nDirect + 1;
    delayM = double(paths(k).tau) * c;
    gapM = abs(delayM - slant);
    if ~isfinite(facts.closestDirectGapM) || gapM < facts.closestDirectGapM
        facts.closestDirectGapM = gapM;
    end
    [rayEast, rayNorth] = rayDirection(paths(k).sin_bearing, paths(k).north_bearing);
    aim = hypot(towercheck.phaseGap(rayEast, lineEast), towercheck.phaseGap(rayNorth, lineNorth));
    if gapM <= sampleM && aim <= gate && gapM < best
        best = gapM;
        facts.los = 1;
        facts.directM = delayM;
    end
end
end

function [east, north] = rayDirection(eastPart, northPart)
% Horizontal direction of one arrival. A ray from overhead has no horizontal part.
horizontal = hypot(double(eastPart), double(northPart));
if horizontal < 1e-6
    east = 0;
    north = 0;
    return
end
east = double(eastPart) / horizontal;
north = double(northPart) / horizontal;
end
