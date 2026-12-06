function saveSignalSettings(signal)
% Store the trial window's transmission settings for the next time it opens.
signal = towercheck.defaultSignal(signal);
file = settingsFile();
fid = fopen(file, "w");
if fid < 0
    error("towercheck:signal", "Could not save the signal settings.");
end
cleaner = onCleanup(@() fclose(fid));
fwrite(fid, jsonencode(signal));
clear cleaner
end

function file = settingsFile()
file = fullfile(towercheck.dataFolder("settings"), "signal_settings.json");
end
