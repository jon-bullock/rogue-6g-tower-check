function R = skipScore(R, name, reason)
% Keep this row and leave it unscored. The trial continues with the next row.
k = numel(R) + 1;
R(k).name = name;
R(k).dz = NaN;
R(k).dp = NaN;
R(k).accept = false;
R(k).call = "Not scored";
fprintf("  %s: Not scored. %s\n", name, reason);
end
