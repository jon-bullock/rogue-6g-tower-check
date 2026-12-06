function P = resolvePlaces(T)
% Turn the location table into east-north lists and a height for each row.
% A row marked UE is a phone. Trial 3 also uses "UE off the line" and "UE on the line".
% A plain UE row is added to both of those Trial 3 lists.
if isstruct(T)
    P = T;
    return
end
% The table already has the open-field sites, or the sites saved for this scene.
T = towercheck.applyFixedRogues(T, true);
role = string(T.Role);
east = double(T.East);
north = double(T.North);
up = double(T.Height);
if any(~isfinite(east) | ~isfinite(north))
    error("towercheck:places", "Each location needs a finite east and north.");
end
if any(~isfinite(up) | up < 0)
    error("towercheck:places", "Each height must be zero or greater.");
end
[P.observers, P.observersH] = pick(role, "Observer", east, north, up);
[P.legit, P.legitH] = pick(role, "Legitimate", east, north, up);
[P.rogueOff, P.rogueOffH] = pick(role, "Rogue off the line", east, north, up);
[P.rogueOn, P.rogueOnH] = pick(role, "Rogue on the line", east, north, up);
[P.rogueCloser, P.rogueCloserH] = pick(role, "Closer rogue", east, north, up);
[plain, plainH] = pick(role, "UE", east, north, up);
[off, offH] = pick(role, "UE off the line", east, north, up);
[on, onH] = pick(role, "UE on the line", east, north, up);
P.phones = [plain; off; on];
P.phonesH = [plainH; offH; onH];
if isempty(off) && isempty(on)
    P.phonesOff = plain;
    P.phonesOffH = plainH;
    P.phonesOn = plain;
    P.phonesOnH = plainH;
else
    P.phonesOff = [off; plain];
    P.phonesOffH = [offH; plainH];
    P.phonesOn = [on; plain];
    P.phonesOnH = [onH; plainH];
end
end

function [xy, h] = pick(role, name, east, north, up)
keep = role == name;
xy = [east(keep), north(keep)];
h = up(keep);
end
