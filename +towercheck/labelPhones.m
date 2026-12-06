function labelPhones(phones, kind, originalFirst)
% Write UE or Loc names beside the phone markers.
for u = 1:size(phones, 1)
    label = towercheck.placeLabel(kind, u, originalFirst && u == 1);
    text(phones(u, 1) + 20, phones(u, 2) + 20, label, "FontSize", 8);
end
end
