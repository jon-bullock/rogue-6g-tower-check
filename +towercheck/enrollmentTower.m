function [pos, height] = enrollmentTower(places)
% The legitimate row enrollment transmits from.
% No table keeps the saved tower at [0, 0] and height 0.
C = towercheck.constants();
pos = C.legitPos;
height = 0;
if nargin < 1 || isempty(places) || isnumeric(places)
    return
end
T = towercheck.normalizePlaces(places);
keep = find(string(T.Role) == "Legitimate", 1);
if isempty(keep)
    return
end
pos = [double(T.East(keep)), double(T.North(keep))];
height = double(T.Height(keep));
if ~all(isfinite(pos)) || ~isfinite(height) || height < 0
    error("towercheck:places", "The legitimate tower needs a finite east, north, and height.");
end
end
