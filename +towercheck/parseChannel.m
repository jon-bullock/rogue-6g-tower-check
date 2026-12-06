function channel = parseChannel(channel)
% "matlab" uses the single tap. "sionna" takes the delay from Sionna RT.
if nargin < 1 || strlength(string(channel)) == 0
    channel = "matlab";
end
channel = lower(strtrim(string(channel)));
if channel ~= "matlab" && channel ~= "sionna"
    error("Channel must be ""matlab"" or ""sionna"".");
end
end
