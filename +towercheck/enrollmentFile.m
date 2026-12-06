function path = enrollmentFile(which, scene)
% Saved autoencoder. "matlab" is enrolled.mat.
% "sionna" with a scene, including empty, is enrolled_sionna_<scene>.mat.
% "sionna" with no scene is enrolled_sionna.mat, the last named scene trained.
% An omitted choice is the MATLAB autoencoder.
if nargin < 1 || strlength(string(which)) == 0
    which = "matlab";
end
if nargin < 2
    scene = "";
end
which = towercheck.parseEnrollment(which);
scene = string(scene);
if which == "sionna" && strlength(strtrim(scene)) > 0
    scene = towercheck.parseScene(scene);
    name = "enrolled_sionna_" + scene + ".mat";
elseif which == "sionna"
    name = "enrolled_sionna.mat";
else
    name = "enrolled.mat";
end
path = fullfile(towercheck.dataFolder("autoencoder"), name);
end
