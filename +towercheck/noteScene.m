function noteScene(channel, scene)
% One line naming the Sionna scene. MATLAB propagate has no scene.
if channel ~= "sionna"
    return
end
[names, labels] = towercheck.sceneCatalog();
label = labels(names == scene);
fprintf("Scene: %s.\n", label);
fprintf("%s\n", towercheck.pathSentence());
end
