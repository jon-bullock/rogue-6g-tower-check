function noteLink(channel, scene, phoneName, phonePos, phoneH, txName, txPos, txH)
% Print where one phone sits, and the arrivals from one transmitter.
% A MATLAB capture has no scene box, so this prints nothing.
% The text is part of the trial log, which the window shows in the log box.
if towercheck.parseChannel(channel) ~= "sionna"
    return
end
scene = towercheck.parseScene(scene);
phoneName = string(phoneName);
txName = string(txName);
phoneH = towercheck.parseHeight(phoneH);
txH = towercheck.parseHeight(txH);
fprintf("%s\n", placeSentence(scene, phoneName, phonePos, phoneH));
link = towercheck.sionnaPaths(txPos, phonePos, scene, txH, phoneH);
fprintf("  From %s [%g, %g, %g]: %s\n", txName, txPos(1), txPos(2), txH, arrivalSentence(link));
end

function sentence = placeSentence(scene, phoneName, phonePos, phoneH)
outside = towercheck.outsideScene(scene, phonePos, phoneH, phoneName);
if strlength(outside) > 0
    sentence = outside;
    return
end
if isempty(towercheck.sceneBounds(scene))
    sentence = sprintf("%s [%.4g, %.4g, %.4g] has no scene box.", phoneName, phonePos(1), phonePos(2), phoneH);
else
    sentence = sprintf("%s [%.4g, %.4g, %.4g] is inside the scene box.", phoneName, phonePos(1), phonePos(2), phoneH);
end
end

function sentence = arrivalSentence(link)
if isempty(link.paths)
    sentence = "no arrival. " + string(link.reason);
    return
end
c = towercheck.constants().c;
direct = strings(0, 1);
bounce = strings(0, 1);
corner = strings(0, 1);
refract = strings(0, 1);
other = strings(0, 1);
for k = 1:numel(link.paths)
    meters = sprintf("%.3f m", link.paths(k).tau * c);
    kind = "arrival";
    if isfield(link.paths, "kind")
        kind = strtrim(string(link.paths(k).kind));
    end
    switch kind
        case "direct"
            direct(end + 1, 1) = meters; %#ok<AGROW>
        case "bounce"
            bounce(end + 1, 1) = meters; %#ok<AGROW>
        case "corner"
            corner(end + 1, 1) = meters; %#ok<AGROW>
        case "refract"
            refract(end + 1, 1) = meters; %#ok<AGROW>
        otherwise
            other(end + 1, 1) = meters; %#ok<AGROW>
    end
end
sentence = "direct path " + listMeters(direct) + ". Wall bounces: " + listMeters(bounce) + ". Corner bend: " + listMeters(corner) + ".";
if ~isempty(refract)
    sentence = sentence + " Refraction: " + listMeters(refract) + ".";
end
if ~isempty(other)
    sentence = sentence + " Other arrivals: " + listMeters(other) + ".";
end
end

function text = listMeters(items)
if isempty(items)
    text = "none";
else
    text = strjoin(items, ", ");
end
end
