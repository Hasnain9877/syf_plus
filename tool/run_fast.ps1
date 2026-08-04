param([string]$Device = "")
$ErrorActionPreference = "Stop"
if ($Device) { flutter run -d $Device --debug } else { flutter run --debug }
