# NESPass development preview. Use only in an isolated Windows test VM.
[CmdletBinding()]
param(
    [string]$VcpkgRoot = $env:VCPKG_ROOT,
    [ValidateRange(1,8)][int]$Jobs = 2
)
$ErrorActionPreference = 'Stop'
if ($env:OS -ne 'Windows_NT') { throw 'Windows only.' }
$source = Split-Path $PSScriptRoot -Parent
$build = Join-Path $source 'build-nespass-preview'
if (Test-Path $build) { throw 'Preview build directory already exists. Use a new isolated checkout.' }
if (-not $VcpkgRoot) { throw 'Set VCPKG_ROOT to an existing official vcpkg installation.' }
$toolchain = Join-Path $VcpkgRoot 'scripts\buildsystems\vcpkg.cmake'
if (-not (Test-Path $toolchain -PathType Leaf)) { throw 'vcpkg toolchain not found.' }
foreach ($cmd in @('git','cmake','ctest','cl.exe')) {
    Get-Command $cmd -ErrorAction Stop | Out-Null
}
$branch = & git -C $source branch --show-current
if ($LASTEXITCODE -ne 0 -or $branch -ne 'nespass-dev') { throw 'Checkout nespass-dev first.' }
# Preview disables optional external integrations; never install into real system.
$cmakeArgs = @('-S', $source, '-B', $build, '-G', 'Visual Studio 17 2022', '-A', 'x64',
    "-DCMAKE_TOOLCHAIN_FILE=$toolchain",
    '-DKPXC_FEATURE_NETWORK=OFF', '-DKPXC_FEATURE_UPDATES=OFF',
    '-DKPXC_FEATURE_BROWSER=OFF', '-DKPXC_FEATURE_SSHAGENT=OFF',
    '-DKPXC_FEATURE_DOCS=OFF', '-DWITH_TESTS=ON', '-DWITH_GUI_TESTS=OFF')
& cmake @cmakeArgs
if ($LASTEXITCODE -ne 0) { throw 'CMake failed.' }
& cmake --build $build --config Release --parallel $Jobs
if ($LASTEXITCODE -ne 0) { throw 'Build failed.' }
& ctest --test-dir $build -C Release --output-on-failure
if ($LASTEXITCODE -ne 0) { throw 'Tests failed.' }
Write-Host 'Preview build and tests finished. Do not install or use real credentials.'
