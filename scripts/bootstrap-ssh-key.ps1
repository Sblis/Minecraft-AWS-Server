param(
  [string]$KeyName = "minecraft-part2"
)

$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$SshDir = Join-Path $RepoRoot ".ssh"
$PrivateKeyPath = Join-Path $SshDir $KeyName
$PublicKeyPath = Join-Path $SshDir "$KeyName.pub"

if (-not (Test-Path $SshDir)) {
  New-Item -ItemType Directory -Path $SshDir | Out-Null
}

if ((Test-Path $PrivateKeyPath) -or (Test-Path $PublicKeyPath)) {
  throw "SSH key pair already exists at $PrivateKeyPath"
}

Write-Host "Generating SSH key pair..."
Write-Host "When prompted for passphrase, press Enter twice (empty passphrase required)"
Write-Host ""

$batchFile = Join-Path $env:TEMP "ssh-keygen-batch-$((Get-Random)).bat"
$batchContent = @"
@echo off
cd /d "$SshDir"
ssh-keygen -t ed25519 -f "$KeyName" -C "minecraft-part2"
"@

$batchContent | Out-File -FilePath $batchFile -Encoding ASCII -Force
& cmd /c $batchFile
Remove-Item $batchFile -Force

if ((Test-Path $PrivateKeyPath) -and (Test-Path $PublicKeyPath)) {
  Write-Host "SSH key pair created successfully!"
  Write-Host "Private key: $PrivateKeyPath"
  Write-Host "Public key: $PublicKeyPath"
} else {
  throw "Failed to create SSH key pair"
}
