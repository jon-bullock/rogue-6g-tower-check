function [labels, phoneIdx] = placeLabels(T)
% Names drawn in the 3D view, one per location row.
% Phones are UE1, UE2, and so on. One tower keeps its role name.
% Later towers of that same role are "Observer 1", "Observer 2", and so on.
role = string(T.Role);
labels = strings(height(T), 1);
labels = assignGroup(labels, role == "Observer", "Observer");
labels = assignGroup(labels, role == "Legitimate", "Legitimate");
labels = assignGroup(labels, role == "Rogue off the line", "Rogue off the line");
labels = assignGroup(labels, role == "Rogue on the line", "Rogue on the line");
labels = assignGroup(labels, role == "Closer rogue", "Closer rogue");
phoneIdx = phoneRows(role);
labels(phoneIdx) = "UE" + string((1:numel(phoneIdx)).');
end

function labels = assignGroup(labels, mask, base)
idx = find(mask);
n = numel(idx);
if n == 0
    return
elseif n == 1
    labels(idx) = string(base);
else
    labels(idx) = string(base) + " " + string((1:n).');
end
end

function idx = phoneRows(role)
plain = find(role == "UE");
off = find(role == "UE off the line");
on = find(role == "UE on the line");
if isempty(off) && isempty(on)
    idx = plain;
    return
end
idx = [off; plain; on];
end
