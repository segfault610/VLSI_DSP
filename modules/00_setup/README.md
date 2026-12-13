# Module 00 — Setup  ⏱ 10 min (do steps 1–2 **before** the workshop!)

Everything (Python, Jupyter, Verilog simulators, Yosys, xschem, ngspice, LibreLane, KLayout, the sky130 PDK) is in **one Docker image**. You only need Docker and a browser.

## 1. Install Docker
| OS | what to install |
|---|---|
| **Windows 10/11** | [Docker Desktop](https://docs.docker.com/desktop/setup/install/windows-install/) with the **WSL 2** backend (the installer offers it). Reboot when asked. |
| **macOS** (Intel or Apple Silicon) | [Docker Desktop for Mac](https://docs.docker.com/desktop/setup/install/mac-install/). On Apple Silicon also enable *Settings → General → "Use Rosetta for x86_64/amd64 emulation"*. |
| **Linux** | Docker Engine: `curl -fsSL https://get.docker.com \| sh` then `sudo usermod -aG docker $USER` and log out/in. |

Needs ~6 GB free disk and 4 GB RAM (8 GB recommended).

## 2. Download the workshop image (1.2 GB download, 3.7 GB on disk; please do this at home on good Wi-Fi)
```bash
docker pull segfault610/numpy-to-silicon:latest
```

## 3. Start it
Make a folder for the workshop. Your work is saved in its `work/` subfolder, which stays on your laptop after you stop the container.

**Linux / macOS (Terminal):**
```bash
mkdir -p ~/numpy-to-silicon/work && cd ~/numpy-to-silicon
docker run -it --rm --name numpy-to-silicon -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 \
  -v "$PWD/work:/home/student/work" segfault610/numpy-to-silicon:latest
```
**Windows (PowerShell):**
```powershell
mkdir $HOME\numpy-to-silicon\work -Force; cd $HOME\numpy-to-silicon
docker run -it --rm --name numpy-to-silicon -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 `
  -v "${PWD}\work:/home/student/work" segfault610/numpy-to-silicon:latest
```
(or use `scripts/run.sh` / `scripts/run.ps1` from this repository)

## 4. Open the two browser tabs
| tab | URL | used for |
|---|---|---|
| **JupyterLab** | http://localhost:8888 | notebooks, terminals, file editor (all modules) |
| **Desktop** | http://localhost:6080/vnc.html?autoconnect=1&resize=remote | xschem, GTKWave, KLayout, ngspice plots (Modules 02–06) |

On the desktop, **right-click** for a menu with shortcuts to every schematic, waveform and layout.
Graphical programs started from a JupyterLab terminal (e.g. `xschem`, `gtkwave`) also appear on the desktop tab.

## 5. Smoke test
In JupyterLab: *File → New → Terminal*, then:
```bash
bash ~/work/numpy-to-silicon/scripts/smoke_test.sh
```
You should see **"All 20 checks passed"** (takes about 1 minute). If not, post the output in the workshop chat.

## Stop / restart
* Stop: `Ctrl+C` in the terminal where you ran `docker run` (or `docker stop numpy-to-silicon`).
* Restart: run the same `docker run` command again from the same folder. Your files are still in `work/numpy-to-silicon`.
* New image version: your old folder is kept as `work/numpy-to-silicon-old-<date>` and a fresh copy is made.
* Start over completely: delete `work/numpy-to-silicon`; a fresh copy is made on the next start.

## Troubleshooting
| symptom | fix |
|---|---|
| `port is already allocated` | Another program uses 8888/6080. Change the left number: `-p 127.0.0.1:9999:8888`, then open `localhost:9999`. |
| `docker: command not found` / daemon not running | Start Docker Desktop and wait for "Engine running". |
| Windows: `-v` path error | Run the command from PowerShell (not cmd), from inside your user folder. |
| Apple Silicon: very slow / crashes | Enable Rosetta (step 1). The image is amd64; emulation is ~2× slower but works. |
| Desktop tab is black | Click *Connect*; reload the page; it takes ~3 s after start. |
| Linux: files in `work/` owned by root | You let Docker create the folder. Stop, `sudo chown -R $USER work`, and always `mkdir work` first. |
