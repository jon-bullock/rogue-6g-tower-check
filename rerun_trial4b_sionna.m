function rerun_trial4b_sionna()
% Trial 4b on the empty scene and the four city scenes.
% Uses the enrollment files already on disk. Does not run the 1000 UE test.
set(0, "DefaultFigureVisible", "off");
diary("trial4b_sionna_rerun_2026-12-06.log");
diary on
cleaner = onCleanup(@() diary("off")); %#ok<NASGU>
towercheck.signalOptions(towercheck.loadSignalSettings());
towercheck.pathOptions(towercheck.loadPathSettings());
towercheck.networkChoice("reset");
fprintf("START %s Trial 4b. Existing autoencoder and geometric files. No rebuild. No 1000 UE test.\n", string(datetime("now")));
runOne("empty Trial 4b", @() towercheck.trial4b("enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
scenes = ["etoile", "munich", "florence", "san_francisco"];
for k = 1:numel(scenes)
    scene = scenes(k);
    [observers, rogues, shared, found] = towercheck.loadSceneDefaults(scene);
    if ~found
        fprintf("FAILED %s: no saved scene locations.\n", scene);
        continue
    end
    saved = [observers; rogues; shared];
    runOne(scene + " Trial 4b", @() towercheck.trial4b("enrolled", "fixed", "sionna", scene, 0, 1.5, trial4bPlaces(saved), "sionna"));
end
fprintf("TRIAL 4B DONE %s\n", string(datetime("now")));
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

function places = trial4bPlaces(saved)
base = keepRoles(saved, ["Legitimate", "Rogue off the line"]);
ue = saved(string(saved.Role) == "UE", :);
if height(ue) ~= 4
    error("towercheck:places", "The saved scene list needs four UE rows.");
end
places = [base; phoneRows("UE", [0, -80]); ue];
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
