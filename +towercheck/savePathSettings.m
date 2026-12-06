function savePathSettings(paths)
% Store the trial window's Sionna path switches for the next time it opens.
paths = towercheck.defaultPaths(paths);
file = settingsFile();
fid = fopen(file, "w");
if fid < 0
    error("towercheck:paths", "Could not save the path settings.");
end
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, jsonencode(paths));
clear cleaner
end

function file = settingsFile()
file = fullfile(towercheck.dataFolder("settings"), "path_settings.json");
end
