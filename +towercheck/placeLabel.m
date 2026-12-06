function label = placeLabel(kind, index, original)
% Short name for one phone. Original is only for Loc1 when the rogue is aimed there.
if kind == "UE"
    label = "UE" + index;
elseif original
    label = "Loc" + index + " (Original)";
else
    label = "Loc" + index;
end
end
