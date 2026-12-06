function keep = isFixedRogue(role)
% True for the rogue rows whose coordinates stay fixed.
role = string(role);
keep = role == "Rogue on the line" | role == "Closer rogue";
end
