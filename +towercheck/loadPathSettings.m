function paths = loadPathSettings()
% Path switches last saved from the trial window.
% A missing file keeps the built-in search.
paths = towercheck.defaultPaths();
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
paths = towercheck.defaultPaths(saved);
end

function file = settingsFile()
file = fullfile(towercheck.dataFolder("settings"), "path_settings.json");
end
