function noteChannel(channel)
% One line when the trial takes its delay from Sionna.
if channel == "sionna"
    fprintf("Channel: Sionna. The recording adds the direct path, wall bounces, and the bend around a corner.\n");
    fprintf("A link with no arrival is recorded, and the trial continues.\n");
end
end
