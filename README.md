# Rogue 6G tower check

A phone checks a tower with a stored radio fingerprint and a predicted path before it connects. MATLAB builds the 5G waveform and trains the two networks. Sionna RT builds the radio paths when the channel is Sionna.

Run every script from this folder so MATLAB can see the `+towercheck` package. 5G Toolbox and Deep Learning Toolbox are required. Communications Toolbox is not. `Test_autoencoder.m` and `Test_autoencoder_Live_Script.mlx` call the same functions as the window.

| Note | What it covers |
| --- | --- |
| `Setup.md` | Install this folder and Sionna RT 2.2.0, then open the window. |
| `Beginner_Guide.md` | First run: the open field, then San Francisco. |
| `GUI_Guide.md` | Every menu and button. |
| `Command_Line_Guide.md` | The same work from the Command Window. |
| `Software_Flow.md` | How a call moves from enrollment to a scored row. |
| `Theory_of_Operation.md` | The fingerprint, the tower network, and the accept rule. |
| `Equipment.md` | The tower, the observers, the phones, and the rogues. |
| `PROJECT_LOG.md` | Dated record of how the work got here. |

Trained networks are in `Autoencoder_Data` and `Geometric_bearing_data`. Saved window settings are in `Settings`. Recorded 1000-phone rows and maps are in `Results_1000_UE`.

The archive named in `PROJECT_LOG.md` is not in this copy.
