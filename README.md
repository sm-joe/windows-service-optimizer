# Windows Service Optimizer

Preview and manage selected Windows services and scheduled tasks from PowerShell. The default run focuses on a small set of telemetry and data-management components. An optional mode includes services used by Windows features such as printing, Bluetooth, Search, and Remote Desktop.

## Quick start

1. [Download the project ZIP](https://github.com/sm-joe/windows-service-optimizer/archive/refs/heads/main.zip) and extract it.
2. Open Windows PowerShell in the extracted folder and preview the changes.

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\disable-services.ps1" -WhatIf
   ```

3. If the preview matches your intent, right-click `optimize-now.bat` and choose **Run as administrator**.

Use Windows PowerShell 5.1 on Windows 10 or 11. Preview can run without elevation, although Windows can restrict access to some scheduled tasks. The launcher's execution policy applies to its PowerShell process.

## What the optimizer changes

| Default targets | Action |
| --- | --- |
| `DiagTrack` and `dmwappushservice` | Stops each service if needed and disables its startup. Check with your administrator before changing `dmwappushservice` on a managed device. |
| `Consolidator`, `KernelCeipTask`, and `UsbCeip` | Disables matching tasks in the Windows Customer Experience Improvement Program folder when present. |

Use `-IncludeFeatureServices` to select the broader list. Disabling these services can affect printing, search indexing, Remote Desktop, Bluetooth, biometrics, and other features. Review the list before applying it.

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\disable-services.ps1" -IncludeFeatureServices -WhatIf
```

To apply that list, run the same command without `-WhatIf` from an elevated PowerShell session.

## Results and recovery

The summary reports changes, skipped items, and failures. Missing services and items already in the requested state are skipped. If Windows rejects an operation, the script reports the error and exits with code `1`. If a service stops but disabling startup fails, the warning identifies the partial change.

Before applying changes, record each target service's startup type and running state and each target task's enabled state. To reverse changes, restore the previous startup types and running states in **Services** and re-enable previously enabled tasks in **Task Scheduler**. Recovery is manual.

## Repository files

| File | Purpose |
| --- | --- |
| [disable-services.ps1](disable-services.ps1) | Main PowerShell script. Supports `-WhatIf` and `-IncludeFeatureServices`. |
| [optimize-now.bat](optimize-now.bat) | Applies the default settings and displays the result. |
| [setup-optimizer.bat](setup-optimizer.bat) | Creates a desktop shortcut for the current user. Run the shortcut as administrator to apply changes. |
| [Quick-Start.bat](Quick-Start.bat) | Displays the quick-start instructions. |

## License

Published under the [MIT License](LICENSE). Maintained by [sm-joe](https://github.com/sm-joe).
