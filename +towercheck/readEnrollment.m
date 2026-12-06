function S = readEnrollment(which, scene)
% Load one saved autoencoder. Does not move the random-number generator.
% "matlab" reads enrolled.mat. "sionna" with a scene reads enrolled_sionna_<scene>.mat.
if nargin < 1 || strlength(string(which)) == 0
    which = "matlab";
end
if nargin < 2
    scene = "";
end
which = towercheck.parseEnrollment(which);
scene = string(scene);
path = towercheck.enrollmentFile(which, scene);
if ~isfile(path)
    if which == "sionna" && strlength(strtrim(scene)) > 0 && scene ~= "empty"
        error("No autoencoder is saved for %s. Set Channel to Sionna and press Rebuild autoencoder. That writes enrolled_sionna_%s.mat and leaves enrolled.mat in place.", scene, scene);
    elseif which == "sionna"
        error("Sionna autoencoder is missing. Set Channel to Sionna and press Rebuild autoencoder.");
    else
        error("MATLAB autoencoder is missing. Press Rebuild autoencoder.");
    end
end
loaded = load(path, "S");
S = loaded.S;
end
