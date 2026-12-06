function spec = viewerRadios(places, scope)
% Radios drawn in the 3D view.
% scope is "all", or any of "observers", "legitimate", "rogues", and "ues".
% A location table draws the rows whose Show box is checked. The name stays with that row.
if nargin < 2 || isempty(scope)
    scope = "all";
end
scope = lower(strtrim(string(scope(:))));
scope(strlength(scope) == 0) = [];
if isempty(scope) || any(scope == "all")
    scope = ["observers"; "legitimate"; "rogues"; "ues"];
end
if istable(places)
    spec = fromTable(places, scope);
else
    spec = fromResolved(towercheck.resolvePlaces(places), scope);
end
end

function spec = fromTable(places, scope)
% The table already has the open-field sites, or the sites saved for this scene.
T = towercheck.applyFixedRogues(places, true);
[T.Label, phoneIdx] = towercheck.placeLabels(T);
role = string(T.Role);
observers = zeros(0, 3);
txs = zeros(0, 3);
phones = zeros(0, 3);
observerNames = strings(0, 1);
txNames = strings(0, 1);
phoneNames = strings(0, 1);
labels = strings(0, 1);
if any(scope == "observers")
    [observers, observerNames] = shownRows(T, role == "Observer");
    if ~isempty(observers)
        labels(end + 1) = "observers";
    end
end
if any(scope == "legitimate")
    idx = find(role == "Legitimate");
    if isempty(idx)
        txs = [txs; 0, 0, 0];
        txNames = [txNames; "Legitimate"];
        labels(end + 1) = "the legitimate tower";
    else
        [xy, names] = shownRows(T, role == "Legitimate");
        if ~isempty(xy)
            txs = [txs; xy];
            txNames = [txNames; names];
            labels(end + 1) = "the legitimate tower";
        end
    end
end
if any(scope == "rogues")
    namedBefore = numel(txNames);
    groups = ["Rogue off the line", "Rogue on the line", "Closer rogue"];
    for g = 1:numel(groups)
        [xy, names] = shownRows(T, role == groups(g));
        if isempty(xy)
            continue
        end
        txs = [txs; xy];
        txNames = [txNames; names];
    end
    if numel(txNames) > namedBefore
        labels(end + 1) = "rogues";
    end
end
if any(scope == "ues") && ~isempty(phoneIdx)
    keep = T.Show(phoneIdx);
    idx = phoneIdx(keep);
    if ~isempty(idx)
        phones = [T.East(idx), T.North(idx), T.Height(idx)];
        phoneNames = string(T.Label(idx));
        labels(end + 1) = "UEs";
    end
end
spec = pack(observers, txs, phones, observerNames, txNames, phoneNames, labels, ...
    "Check a row in the location table to show it in the 3D view.");
end

function spec = fromResolved(P, scope)
observers = zeros(0, 3);
txs = zeros(0, 3);
phones = zeros(0, 3);
observerNames = strings(0, 1);
txNames = strings(0, 1);
phoneNames = strings(0, 1);
labels = strings(0, 1);
if any(scope == "observers") && isfield(P, "observers") && ~isempty(P.observers)
    observers = [P.observers, P.observersH];
    observerNames = numbered("Observer", size(observers, 1));
    labels(end + 1) = "observers";
end
if any(scope == "legitimate")
    if isempty(P.legit)
        txs = [txs; 0, 0, 0];
        txNames = [txNames; "Legitimate"];
    else
        txs = [txs; P.legit, P.legitH];
        txNames = [txNames; numbered("Legitimate", size(P.legit, 1))];
    end
    labels(end + 1) = "the legitimate tower";
end
if any(scope == "rogues")
    namedBefore = numel(txNames);
    groups = {P.rogueOff, P.rogueOffH, "Rogue off the line"; ...
              P.rogueOn, P.rogueOnH, "Rogue on the line"; ...
              P.rogueCloser, P.rogueCloserH, "Closer rogue"};
    for g = 1:size(groups, 1)
        xy = groups{g, 1};
        if isempty(xy)
            continue
        end
        txs = [txs; xy, groups{g, 2}];
        txNames = [txNames; numbered(groups{g, 3}, size(xy, 1))];
    end
    if numel(txNames) > namedBefore
        labels(end + 1) = "rogues";
    end
end
if any(scope == "ues")
    phones = phoneList(P);
    if ~isempty(phones)
        phoneNames = "UE" + string((1:size(phones, 1)).');
        labels(end + 1) = "UEs";
    end
end
spec = pack(observers, txs, phones, observerNames, txNames, phoneNames, labels, ...
    "Choose a group to show in the 3D view.");
end

function spec = pack(observers, txs, phones, observerNames, txNames, phoneNames, labels, emptyMessage)
if isempty(observers) && isempty(txs) && isempty(phones)
    error("towercheck:places", "%s", emptyMessage);
end
if isempty(labels)
    labels = "the checked rows";
end
spec.transmitters = txs;
spec.phones = phones;
spec.observers = observers;
spec.transmitterNames = txNames;
spec.phoneNames = phoneNames;
spec.observerNames = observerNames;
spec.caption = "Showing " + strjoin(labels, ", ") + ".";
end

function [xy, names] = shownRows(T, mask)
idx = find(mask);
if isempty(idx)
    xy = zeros(0, 3);
    names = strings(0, 1);
    return
end
idx = idx(T.Show(idx));
if isempty(idx)
    xy = zeros(0, 3);
    names = strings(0, 1);
    return
end
xy = [T.East(idx), T.North(idx), T.Height(idx)];
names = string(T.Label(idx));
end

function names = numbered(base, n)
% One site keeps the plain name. Later sites of that role get a number.
if n <= 0
    names = strings(0, 1);
elseif n == 1
    names = string(base);
else
    names = string(base) + " " + (1:n).';
end
end

function phones = phoneList(P)
phones = [P.phones, P.phonesH];
if ~isempty(P.phonesOff) || ~isempty(P.phonesOn)
    listed = [P.phonesOff, P.phonesOffH; P.phonesOn, P.phonesOnH];
    if ~isempty(listed)
        phones = unique(listed, "rows", "stable");
    end
end
end
