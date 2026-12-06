function rerun_city_geom_and_trials()
% Rebuild the geometric tower network for the four cities, then score
% Trials 2, 3, 4, 4b, and 5 and the 1000 UE test.
% The autoencoder files are left as they are.
set(0, "DefaultFigureVisible", "off");
diary("city_geom_trials_2026-12-06.log");
diary on
cleaner = onCleanup(@() diary("off")); %#ok<NASGU>
towercheck.signalOptions(towercheck.loadSignalSettings());
towercheck.pathOptions(towercheck.loadPathSettings());
towercheck.networkChoice("reset");
scenes = ["etoile", "florence", "munich", "san_francisco"];
seeds = [1501, 1701, 1601, 1801];
sample = towercheck.geomTrainSample(300, 16);
fprintf("START %s. Rebuild geometric networks, then Trials 2, 3, 4, 4b, 5 and the 1000 UE test. Autoencoders are not rebuilt.\n", string(datetime("now")));
for i = 1:numel(scenes)
    scene = scenes(i);
    fprintf("\n######## %s ########\n", scene);
    [observers, rogues, shared, found] = towercheck.loadSceneDefaults(scene);
    if ~found
        fprintf("FAILED %s: no saved scene locations.\n", scene);
        continue
    end
    saved = [observers; rogues; shared];
    fprintf("\n==== %s geometric enrollment ====\n", scene);
    try
        towercheck.enrollGeom("sionna", scene, saved, sample);
        fprintf("GEOM DONE %s %s\n", scene, string(datetime("now")));
    catch err
        fprintf("FAILED %s geometric enrollment: %s\n", scene, err.message);
        for k = 1:numel(err.stack)
            fprintf("  %s line %d\n", err.stack(k).name, err.stack(k).line);
        end
        fprintf("GEOM FAILED %s\n", scene);
        continue
    end
    towercheck.networkChoice("reset");
    runOne(scene + " Trial 2", @() towercheck.trial2("current", 11, "enrolled", "fixed", "sionna", scene, 0, 1.5, saved, "sionna"));
    runOne(scene + " Trial 3", @() towercheck.trial3("enrolled", "fixed", "sionna", scene, 0, 1.5, trial3Places(saved), "sionna"));
    runOne(scene + " Trial 4", @() towercheck.trial4("enrolled", "fixed", "sionna", scene, 0, 1.5, trial4Places(saved), "sionna"));
    runOne(scene + " Trial 4b", @() towercheck.trial4b("enrolled", "fixed", "sionna", scene, 0, 1.5, trial4bPlaces(saved), "sionna"));
    runOne(scene + " Trial 5", @() towercheck.trial5("current", 11, "enrolled", "fixed", "sionna", scene, 0, 1.5, saved, "sionna"));
    runThousand(scene, seeds(i), saved);
    fprintf("TRIALS DONE %s %s\n", scene, string(datetime("now")));
end
fprintf("ALL CITY GEOM AND TRIALS DONE %s\n", string(datetime("now")));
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

function places = trial4bPlaces(saved)
base = keepRoles(saved, ["Legitimate", "Rogue off the line"]);
ue = saved(string(saved.Role) == "UE", :);
if height(ue) ~= 4
    error("towercheck:places", "The saved scene list needs four UE rows.");
end
places = [base; phoneRows("UE", [0, -80]); ue];
end

function places = ueXY(saved)
ue = saved(string(saved.Role) == "UE", :);
places = [double(ue.East), double(ue.North)];
if size(places, 1) ~= 4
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
