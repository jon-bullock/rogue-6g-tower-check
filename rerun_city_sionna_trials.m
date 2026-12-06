function rerun_city_sionna_trials()
% City Sionna trials on the enrollment files already on disk.
% Does not rebuild the autoencoder or the geometric network.
% Saved-phone trials for Etoile, Munich, Florence, and San Francisco.
% The 1000-phone draw for Munich, Florence, and San Francisco.
% Etoile seed 1501 was already scored after today's network and is left as it is.
set(0, "DefaultFigureVisible", "off");
diary("city_sionna_rerun_2026-12-05.log");
diary on
cleaner = onCleanup(@() diary("off")); %#ok<NASGU>
towercheck.signalOptions(towercheck.loadSignalSettings());
towercheck.pathOptions(towercheck.loadPathSettings());
towercheck.networkChoice("reset");
scenes = ["etoile", "munich", "florence", "san_francisco"];
seeds = [1501, 1601, 1701, 1801];
skipThousand = "etoile";
fprintf("START %s city Sionna trials. Existing autoencoder and geometric files. No rebuild.\n", string(datetime("now")));
for i = 1:numel(scenes)
    scene = scenes(i);
    fprintf("\n######## %s ########\n", scene);
    [observers, rogues, shared, found] = towercheck.loadSceneDefaults(scene);
    if ~found
        fprintf("FAILED %s: no saved scene locations.\n", scene);
        continue
    end
    saved = [observers; rogues; shared];
    runOne(scene + " Trial 2", @() towercheck.trial2("current", 11, "enrolled", "fixed", "sionna", scene, 0, 1.5, saved, "sionna"));
    runOne(scene + " Trial 3", @() towercheck.trial3("enrolled", "fixed", "sionna", scene, 0, 1.5, trial3Places(saved), "sionna"));
    runOne(scene + " Trial 4", @() towercheck.trial4("enrolled", "fixed", "sionna", scene, 0, 1.5, trial4Places(saved), "sionna"));
    runOne(scene + " Trial 5", @() towercheck.trial5("current", 11, "enrolled", "fixed", "sionna", scene, 0, 1.5, saved, "sionna"));
    runOne(scene + " Closer copy", @() towercheck.limitCheck("enrolled", "fixed", "sionna", scene, 0, 1.5, closerPlaces(saved), "sionna"));
    if scene == skipThousand
        fprintf("Skipping 1000 UE for %s. Seed %d was scored after today's network.\n", scene, seeds(i));
        continue
    end
    runThousand(scene, seeds(i), saved);
end
fprintf("ALL CITY RUNS DONE %s\n", string(datetime("now")));
end

function runThousand(scene, seed, places)
label = scene + " 1000 UE";
fprintf("\n==== %s seed %d ====\n", label, seed);
try
    towercheck.trial1000(seed, "enrolled", "fixed", "sionna", scene, places, "sionna", 1000);
catch err
    fprintf("FAILED %s: %s\n", label, err.message);
    for k = 1:numel(err.stack)
        fprintf("  %s line %d\n", err.stack(k).name, err.stack(k).line);
    end
end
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

function places = trial3Places(saved)
base = keepRoles(saved, ["Legitimate", "Rogue off the line", "Rogue on the line"]);
xy = ueXY(saved);
off = phoneRows("UE off the line", [[-200, -400]; xy]);
on = phoneRows("UE on the line", [xy(2, :); xy([1, 3, 4], :)]);
places = [base; off; on];
end

function places = trial4Places(saved)
base = keepRoles(saved, ["Legitimate", "Rogue off the line"]);
places = [base; phoneRows("UE", [0, -80; 700, 220])];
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
