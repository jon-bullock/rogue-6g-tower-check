function saveOutcomeMap(file, phones, rows, legit, rogue, mapTitle)
% One map of phone outcomes, in the same colors as the 10 m grid maps.
% Gray is no path. Red is neither. Blue is the autoencoder only.
% Orange is the bearing only. Green is both. Purple is the early bound.
% The early bound is an autoencoder pass and a bearing pass whose accept failed.
if nargin < 6 || strlength(string(mapTitle)) == 0
    mapTitle = "Phone outcomes";
end
flag = zeros(size(phones, 1), 1);
heard = [rows.heard].';
ae = [rows.ae].';
bearing = [rows.bearing].';
both = [rows.both].';
flag(~heard) = 0;
flag(heard & ~ae & ~bearing) = 1;
flag(heard & ae & ~bearing) = 2;
flag(heard & ~ae & bearing) = 3;
flag(heard & ae & bearing & ~both) = 5;
flag(both) = 4;
fig = figure("Visible", "off");
hold on
names = ["No path", "Neither", "Autoencoder only", "Bearing only", "Both", "Early bound"];
colors = [0.75 0.75 0.75; 0.75 0.2 0.2; 0.2 0.4 0.85; 0.95 0.55 0.1; 0.15 0.65 0.25; 0.6 0.2 0.7];
for k = [0, 1, 2, 3, 5, 4]
    keep = flag == k;
    if ~any(keep)
        continue
    end
    scatter(phones(keep, 1), phones(keep, 2), 18, colors(k + 1, :), "filled", "DisplayName", names(k + 1));
end
plot(legit(1), legit(2), "b^", "MarkerSize", 10, "LineWidth", 1.5, "DisplayName", "Legitimate");
plot(rogue(1), rogue(2), "rd", "MarkerSize", 9, "LineWidth", 1.5, "DisplayName", "Rogue");
axis equal
grid on
xlabel("East (m)");
ylabel("North (m)");
title(mapTitle);
legend("Location", "best");
exportgraphics(fig, file, "Resolution", 140);
close(fig);
end
