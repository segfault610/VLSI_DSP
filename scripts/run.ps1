# Start the workshop container (Windows PowerShell).  Usage:  .\run.ps1
# Your work is saved in .\work next to where you run this.
$Image = if ($env:IMAGE) { $env:IMAGE } else { "segfault610/numpy-to-silicon:latest" }
New-Item -ItemType Directory -Force -Path work | Out-Null
docker run -it --rm --name numpy-to-silicon `
  -p 127.0.0.1:8888:8888 -p 127.0.0.1:6080:6080 `
  -v "${PWD}\work:/home/student/work" `
  $Image @args
