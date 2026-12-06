function rerun_empty_sionna_trials()
% Empty scene on Sionna, using the saved Sionna enrollment files.
% Trials 2, 3, 4, 4b, 5, and the closer copy. The 1000 UE test is not run.
set(0, "DefaultFigureVisible", "off");
diary("empty_sionna_rerun_2026-12-05.log");
diary on
cleaner = onCleanup(@() diary("off")); %#ok<NASGU>
towercheck.signalOptions(towercheck.loadSignalSettings());
towercheck.pathOptions(towercheck.loadPathSettings());
towercheck.networkChoice("reset");
fprintf("START %s empty Sionna trials. Enrollment files enrolled_sionna_empty.mat and geom_network_empty.mat.\n", string(datetime("now")));
fprintf("Enrolled carrier, fixed wake, tower height 0 m, phone height 1.5 m, saved open-field sites.\n");
runOne("Trial 2", @() towercheck.trial2("current", 11, "enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
runOne("Trial 3", @() towercheck.trial3("enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
runOne("Trial 4", @() towercheck.trial4("enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
runOne("Trial 4b", @() towercheck.trial4b("enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
runOne("Trial 5", @() towercheck.trial5("current", 11, "enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
runOne("Closer copy", @() towercheck.limitCheck("enrolled", "fixed", "sionna", "empty", 0, 1.5, [], "sionna"));
fprintf("DONE %s\n", string(datetime("now")));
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
