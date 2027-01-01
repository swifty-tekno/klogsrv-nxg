[CmdletBinding()]
param(
    [ValidateSet('all', 'ps4', 'ps5')]
    [string]$Platform = 'all'
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker Desktop is required. Install it, start it with Linux containers enabled, then rerun this script.'
}

$engineType = (& docker info --format '{{.OSType}}').Trim()
if ($LASTEXITCODE -ne 0) {
    throw 'Docker is not running. Start Docker Desktop and rerun this script.'
}
if ($engineType -ne 'linux') {
    throw 'Docker must be using Linux containers. Switch Docker Desktop to Linux containers and rerun this script.'
}

$projectRoot = (Resolve-Path $PSScriptRoot).Path
$dockerfile = Join-Path $projectRoot 'build.Dockerfile'
$imageName = 'klogsrv-nxg-build:latest'

& docker build --pull --tag $imageName --file $dockerfile $projectRoot
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to prepare the build container.'
}

& docker run --rm `
    --mount "type=bind,source=$projectRoot,target=/src" `
    $imageName $Platform.ToLowerInvariant()
if ($LASTEXITCODE -ne 0) {
    throw 'The payload build failed. See the container output above.'
}
