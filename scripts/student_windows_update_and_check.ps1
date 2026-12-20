# ============================================================================
#  Windows Student Helper: Update & Verify the VLSI-DSP Docker Container
#  Usage (in Windows PowerShell):
#    powershell -ExecutionPolicy Bypass -File .\student_windows_update_and_check.ps1
#
#  What this script does:
#    1. Verifies Docker Desktop is running
#    2. Stops any old 'numpy-to-silicon' container if still open
#    3. Pulls ONLY the small updated course layers (~10 MB; no full re-download)
#    4. Runs the full 21-check verification inside the updated container
#    5. Optionally launches JupyterLab (:8888) and Desktop (:6080) right away
# ============================================================================

$ErrorActionPreference = "Stop"
$Image = "segfault610/numpy-to-silicon:latest"
$WorkRoot = Join-Path $HOME "numpy-to-silicon"
$WorkDir  = Join-Path $WorkRoot "work"

Write-Host "`n=== Step 1: Checking Docker Desktop ===" -ForegroundColor Cyan
try {
    docker info > $null 2>&1
    if ($LASTEXITCODE -ne 0) { throw "Docker daemon not ready" }
} catch {
    Write-Host "ERROR: Docker Desktop is not running!" -ForegroundColor Red
    Write-Host "Please open Docker Desktop from the Start Menu, wait for 'Engine running', and try again." -ForegroundColor Yellow
    exit 1
}
Write-Host "Docker Desktop is running." -ForegroundColor Green

Write-Host "`n=== Step 2: Stopping any old workshop container (if running) ===" -ForegroundColor Cyan
docker stop numpy-to-silicon 2>$null | Out-Null

Write-Host "`n=== Step 3: Updating image (downloads only small changed layers) ===" -ForegroundColor Cyan
docker pull $Image
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: 'docker pull' failed. Check your internet connection and retry." -ForegroundColor Red
    exit 1
}

# Print the course version baked into the updated image
$CourseVer = docker run --rm $Image cat /opt/course/VERSION
Write-Host "Updated course version: $CourseVer" -ForegroundColor Green

Write-Host "`n=== Step 4: Running the 21-check workshop verification (~1 minute) ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $WorkDir | Out-Null

# Start virtual display :1 inside this one-shot test so all 21 checks (including GUI display) run cleanly
docker run --rm `
  -v "${WorkDir}:/home/student/work" `
  $Image bash -c "Xvfb :1 -screen 0 1280x800x24 >/dev/null 2>&1 & sleep 1; bash ~/work/numpy-to-silicon/scripts/smoke_test.sh"

if ($LASTEXITCODE -ne 0) {
    Write-Host "`nSome check(s) failed above. Please screenshot this window and share with your instructor." -ForegroundColor Red
    exit 1
}

Write-Host "`n=== SUCCESS! Your laptop is ready for the VLSI-DSP workshop. ===" -ForegroundColor Green
$ans = Read-Host "`nDo you want to launch JupyterLab & Desktop now? (y/n)"
if ($ans -match "^[Yy]") {
    Write-Host "`nStarting container..." -ForegroundColor Cyan
    Write-Host "  JupyterLab : http://localhost:8888" -ForegroundColor Yellow
    Write-Host "  Desktop    : http://localhost:6080/vnc.html?autoconnect=1&resize=remote" -ForegroundColor Yellow
    Write-Host "  (Keep this window open; press Ctrl+C to stop when finished.)`n" -ForegroundColor Gray
    docker run -it --rm --name numpy-to-silicon `
      -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 `
      -v "${WorkDir}:/home/student/work" `
      $Image
}
