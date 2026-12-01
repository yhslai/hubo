<#
.SYNOPSIS
    Prevent automatic sleep until Ctrl+C or terminal closure.
.DESCRIPTION
    No administrator privileges or .NET SDK needed.
    Does not change power settings or prevent manual sleep/lid-close actions.
.EXAMPLE
    stay-awake
.EXAMPLE
    stay-awake -KeepDisplayOn
#>
[CmdletBinding()]
param(
    [switch]$KeepDisplayOn,
    [Alias('h')][switch]$Help
)

if ($Help) {
    Write-Host 'Usage: stay-awake [-KeepDisplayOn]'
    Write-Host 'Prevent idle sleep until Ctrl+C. Optionally keep the screen on too.'
    return
}

if (-not ('Hubo.StayAwake' -as [type])) {
    Add-Type @'
using System.Runtime.InteropServices;
namespace Hubo {
    public static class StayAwake {
        [DllImport("kernel32.dll")]
        public static extern uint SetThreadExecutionState(uint flags);
    }
}
'@
}

# ES_CONTINUOUS | ES_SYSTEM_REQUIRED; optionally ES_DISPLAY_REQUIRED.
[uint32]$flags = 2147483649
if ($KeepDisplayOn) { $flags = $flags -bor 2 }

try {
    if ([Hubo.StayAwake]::SetThreadExecutionState($flags) -eq 0) {
        throw 'Windows could not enable the stay-awake request.'
    }
    Write-Host 'Keeping Windows awake. Press Ctrl+C to stop.'
    while ($true) { Start-Sleep -Seconds 60 }
}
finally {
    # Release the request without changing the configured sleep settings.
    [void][Hubo.StayAwake]::SetThreadExecutionState(2147483648)
}
