function folder = dataFolder(which)
% Live data folders under the Matlab directory.
% "autoencoder" is Autoencoder_Data.
% "bearing" is Geometric_bearing_data.
% "settings" is Settings.
here = fileparts(mfilename("fullpath"));
root = fileparts(here);
switch string(which)
    case "autoencoder"
        name = "Autoencoder_Data";
    case "bearing"
        name = "Geometric_bearing_data";
    case "settings"
        name = "Settings";
    otherwise
        error("towercheck:dataFolder", "Data folder must be autoencoder, bearing, or settings.");
end
folder = fullfile(root, name);
if ~isfolder(folder)
    mkdir(folder);
end
end
