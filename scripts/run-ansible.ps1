param(
  [Parameter(Mandatory = $true)]
  [string]$PublicIp,

  [string]$Version = $env:MINECRAFT_VERSION
)

if ([string]::IsNullOrWhiteSpace($Version)) {
  $Version = "26.1.2"
}

$RepoRoot = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$AnsibleDir = Join-Path $RepoRoot "ansible"
$SshDir = Join-Path $RepoRoot ".ssh"
$PrivateKey = Join-Path $SshDir "minecraft-part2"
$PublicKey = Join-Path $SshDir "minecraft-part2.pub"
$InventoryPath = Join-Path $AnsibleDir "inventory.ini"

if (-not (Test-Path $PrivateKey)) {
  throw "Missing SSH private key at $PrivateKey"
}

$Inventory = @"
[minecraft]
$PublicIp ansible_user=ec2-user ansible_ssh_private_key_file=$PrivateKey ansible_python_interpreter=/usr/bin/python3
"@

Set-Content -Path $InventoryPath -Value $Inventory -Encoding ascii

$AnsiblePlaybook = (Get-Command ansible-playbook -ErrorAction SilentlyContinue).Source
if ([string]::IsNullOrWhiteSpace($AnsiblePlaybook)) {
  $AnsiblePlaybook = "ansible-playbook"
}

& $AnsiblePlaybook -i $InventoryPath $AnsibleDir\minecraft.yml --extra-vars "minecraft_version=$Version"
