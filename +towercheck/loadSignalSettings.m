function signal = loadSignalSettings()
% Transmission settings last saved from the trial window.
% A missing file keeps the built-in signal.
signal = towercheck.defaultSignal();
file = settingsFile();
if ~isfile(file)
    return
end
try
    saved = jsondecode(fileread(file));
catch
    return
end
if ~isstruct(saved)
    return
end
signal = towercheck.defaultSignal(saved);
end

function file = settingsFile()
file = fullfile(towercheck.dataFolder("settings"), "signal_settings.json");
end
