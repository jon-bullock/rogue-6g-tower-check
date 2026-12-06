function rerun_closer_copy_sionna()
% Closer copy on the empty scene and the four cities.
% Uses the enrollment files already on disk. Does not rebuild either network.
set(0, "DefaultFigureVisible", "off");
diary("closer_copy_sionna_2026-12-06.log");
diary on
cleaner = onCleanup(@() diary("off")); %#ok<NASGU>
towercheck.signalOptions(towercheck.loadSignalSettings());
towercheck.pathOptions(towercheck.loadPathSettings());
towercheck.networkChoice("reset");
fprintf("START %s closer copy. Existing autoencoder and geometric files. No rebuild.\n", string(datetime("now")));
runOne("empty Closer copy", @() towercheck.limitCheck("enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
scenes = ["etoile", "florence", "munich", "san_francisco"];
for k = 1:numel(scenes)
    scene = scenes(k);
    [observers, rogues, shared, found] = towercheck.loadSceneDefaults(scene);
    if ~found
        fprintf("FAILED %s: no saved scene locations.\n", scene);
        continue
    end
    saved = [observers; rogues; shared];
    runOne(scene + " Closer copy", @() towercheck.limitCheck("enrolled", "fixed", "sionna", scene, 0, 1.5, closerPlaces(saved), "sionna"));
end
fprintf("CLOSER COPY DONE %s\n", string(datetime("now")));
end

function runOne(label, fcn)
fprintf("\n==== %s ====\n", label);
try
    R = fcn();
    disp(towercheck.showComparison(R));
catch err
    fprintf("FAILED %s: %s\n", label, err.message);
    for k = 1:numel(err.stack)
        fprintf("  %s line %d\n", err.stack(k).name, err.stack(k).line);
    end
end
end

function places = closerPlaces(saved)
base = keepRoles(saved, ["Legitimate", "Closer rogue"]);
xy = ueXY(saved);
list = [xy(2, :); xy([1, 3, 4], :); 0, -80; 0, -600];
places = [base; phoneRows("UE", list)];
end

function xy = ueXY(saved)
ue = saved(string(saved.Role) == "UE", :);
xy = [double(ue.East), double(ue.North)];
if size(xy, 1) ~= 4
    error("towercheck:places", "The saved scene list needs four UE rows.");
end
end

function kept = keepRoles(saved, roles)
kept = saved(ismember(string(saved.Role), roles), :);
end

function T = phoneRows(role, xy)
n = size(xy, 1);
T = table(repmat(string(role), n, 1), xy(:, 1), xy(:, 2), repmat(1.5, n, 1), true(n, 1), ...
    VariableNames=["Role", "East", "North", "Height", "Show"]);
T = towercheck.normalizePlaces(T);
end
