function [names, labels] = savedNetworks()
% Scene names that have a saved geometric tower network.
% names are the file scenes. labels are the short scene names.
listed = dir(fullfile(towercheck.dataFolder("bearing"), "geom_network_*.mat"));
names = strings(0, 1);
labels = strings(0, 1);
[sceneNames, sceneLabels] = towercheck.sceneCatalog();
for k = 1:numel(listed)
    scene = extractBetween(string(listed(k).name), "geom_network_", ".mat");
    if isempty(scene) || strlength(scene) == 0
        continue
    end
    scene = scene(1);
    names(end + 1, 1) = scene; %#ok<AGROW>
    hit = sceneNames == scene;
    if any(hit)
        text = sceneLabels(find(hit, 1));
        boxAt = strfind(text, "  x ");
        if ~isempty(boxAt)
            text = extractBefore(text, boxAt(1));
        end
        labels(end + 1, 1) = text; %#ok<AGROW>
    else
        labels(end + 1, 1) = scene; %#ok<AGROW>
    end
end
end
