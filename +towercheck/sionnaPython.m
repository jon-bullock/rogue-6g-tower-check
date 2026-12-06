function pythonExe = sionnaPython()
% The Python program that has Sionna RT.
% The usual place is %USERPROFILE%\sionna-env\Scripts\python.exe.
% SIONNA_PYTHON overrides that place with a full path to python.exe.
% Setup.md is how that environment is built.
override = strtrim(string(getenv("SIONNA_PYTHON")));
if strlength(override) > 0
    pythonExe = override;
else
    pythonExe = fullfile(string(getenv("USERPROFILE")), "sionna-env", "Scripts", "python.exe");
end
if ~isfile(pythonExe)
    error("towercheck:sionnaPython", ...
        "Sionna Python was not found at %s. Build the environment in Setup.md, or set SIONNA_PYTHON to python.exe.", pythonExe);
end
end
