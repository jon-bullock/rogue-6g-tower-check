function T = applyFixedRogues(T, keepSites)
% Keep one rogue on the line and one closer rogue.
% Open-field coordinates stay at [0, 500] and [0, -200].
% keepSites leaves the east and north already on those rows.
% Height is always the value already on the row, including a height typed in the table.
if nargin < 2 || isempty(keepSites)
    keepSites = false;
end
T = towercheck.normalizePlaces(T);
role = string(T.Role);
onShow = showOf(T, role, "Rogue on the line");
closerShow = showOf(T, role, "Closer rogue");
onH = keptHeight(T, role, "Rogue on the line");
closerH = keptHeight(T, role, "Closer rogue");
if keepSites
    onEast = keptNumber(T, role, "Rogue on the line", "East", 0);
    onNorth = keptNumber(T, role, "Rogue on the line", "North", 500);
    closerEast = keptNumber(T, role, "Closer rogue", "East", 0);
    closerNorth = keptNumber(T, role, "Closer rogue", "North", -200);
else
    onEast = 0;
    onNorth = 500;
    closerEast = 0;
    closerNorth = -200;
end
T(towercheck.isFixedRogue(role), :) = [];
role = string(T.Role);
off = find(role == "Rogue off the line");
obs = find(role == "Observer");
if ~isempty(off)
    at = off(end);
elseif ~isempty(obs)
    at = obs(end);
else
    at = 0;
end
fixed = towercheck.fixedRogueSites();
fixed.Show = [onShow; closerShow];
fixed.Height = [onH; closerH];
fixed.East = [onEast; closerEast];
fixed.North = [onNorth; closerNorth];
fixed = towercheck.normalizePlaces(fixed);
if at <= 0
    T = [fixed; T];
elseif at >= height(T)
    T = [T; fixed];
else
    T = [T(1:at, :); fixed; T(at+1:end, :)];
end
T.Label = towercheck.placeLabels(T);
T = movevars(T, "Label", "Before", 1);
end

function flag = showOf(T, role, name)
% A missing fixed rogue comes back checked. An existing row keeps its Show box.
rows = find(role == name);
if isempty(rows)
    flag = true;
else
    flag = logical(T.Show(rows(1)));
end
end

function meters = keptNumber(T, role, name, field, fallback)
rows = find(role == name);
if isempty(rows)
    meters = fallback;
else
    meters = double(T.(field)(rows(1)));
end
end

function meters = keptHeight(T, role, name)
% A missing fixed rogue comes back at height 0. An existing row keeps its height.
rows = find(role == name);
if isempty(rows)
    meters = 0;
else
    meters = double(T.Height(rows(1)));
end
end
