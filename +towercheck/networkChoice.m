function chosen = networkChoice(arg)
% Which saved tower network a Sionna trial scores.
% "scene" follows the scene selected for the recording.
% A scene name uses that scene's geom_network file instead.
% "reset" returns to following the selected scene.
persistent picked
if nargin >= 1
    if (isstring(arg) || ischar(arg)) && string(arg) == "reset"
        picked = [];
    else
        picked = string(arg);
    end
end
if isempty(picked) || strlength(picked) == 0
    chosen = "scene";
else
    chosen = picked;
end
end
