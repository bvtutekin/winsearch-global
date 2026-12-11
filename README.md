# WinSearch Global

**Extend native Windows Search across connected drives.**

[![Platform](https://img.shields.io/badge/platform-Windows-0078D4)](https://github.com/bvtutekin/winsearch-global) ![Interface](https://img.shields.io/badge/interface-English-informational) ![Status](https://img.shields.io/badge/status-experimental-orange) [![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

English · [Türkçe](README.tr.md)

## Overview

WinSearch Global is a lightweight, portable Windows utility that automates the configuration of native Windows Search indexing across connected SSDs, HDDs and supported removable drives.

Instead of installing a separate search engine, it uses Windows Search, PowerShell and the Windows Search COM API to extend indexing scopes, configure Enhanced search and display indexing status. It is distributed as a single, readable batch file with embedded PowerShell and C#.

## Features

- Automatically detects ready fixed and removable drives.
- Configures Enhanced search and adds eligible drive roots to the Windows Search index.
- Offers separate modes for all detected drives or fixed drives only.
- Displays drive letters, labels, file systems and reported indexing scope status.
- Displays indexed and pending item counts when available.
- Starts or restarts the Windows Search service when needed.
- Provides a reset-to-defaults option and command-line modes.
- Requires no third-party installation; the interface is in English.

## Compatibility

| Operating system | Status |
| --- | --- |
| Windows 11 | Primary target; individual editions and builds not independently verified |
| Windows 10 (1903–22H2) | Expected to be compatible; runtime testing pending |
| Older Windows versions | Not supported by this project |
| Windows Server | Untested; not a target platform |
| macOS / Linux | Not compatible |

Requirements: Windows PowerShell 5.1, the Windows Search service (`WSearch`), working Windows Search COM components and administrator privileges for configuration changes. Managed-device policies may prevent changes. CPU architectures and all file systems have not been independently tested.

## Download and run

1. Open [WinSearchGlobal.bat](https://github.com/bvtutekin/winsearch-global/blob/main/WinSearchGlobal.bat) and use the raw-file download option, or download the repository from **Code → Download ZIP**.
2. Inspect the source before running it.
3. Double-click `WinSearchGlobal.bat` and approve the administrator prompt if requested.
4. Choose an option from the menu. Indexing continues in the background.

## Menu

| Option | Action |
| --- | --- |
| `1` | Include detected fixed and removable drives |
| `2` | Include fixed drives only; do not add new removable-drive scopes |
| `3` | Refresh indexing status |
| `4` | Reset Windows Search scope settings and switch to Classic mode |
| `0` | Exit without applying a configuration change |

**Important:** pressing Enter at the menu selects option `1`. Choose `0` to exit instead. Option `2` does not remove previously added removable-drive scopes. External drives reported by Windows as fixed drives may still be included.

## Command-line usage

From Command Prompt in the directory containing the script:

```bat
WinSearchGlobal.bat
WinSearchGlobal.bat /status
WinSearchGlobal.bat /auto
```

- No argument: opens the interactive menu.
- `/status`: requests current service, indexing and drive status without requesting elevation or intentionally changing search settings.
- `/auto`: immediately configures all detected eligible drives, requesting elevation if necessary. Use only when you intend to modify system settings.

## How it works

The batch launcher invokes Windows PowerShell, which compiles embedded C# interop definitions and accesses the `SystemIndex` catalog through the Windows Search COM API. The utility changes the `EnableFindMyFiles` and `DisableAutomaticRemovableDriveIndexing` registry values under `HKLM\SOFTWARE\Microsoft\Windows Search`, adds scope rules for detected drives and restarts `WSearch` to apply the configuration. It requests reindexing of each added root where possible.

This project is not a replacement search engine and does not bypass file permissions, indexing exclusions or Windows policies. Network drives and optical media are not targeted. Supported content, results and removable-drive behavior depend on Windows and the file system. The root status is not proof that every file on a drive has been indexed.

## Safety and limitations

> [!WARNING]
> This utility changes system-wide Windows Search settings. Review your current indexing configuration before running it. On managed computers, consult your administrator.

- Initial indexing may take minutes or hours and increase CPU, disk, battery and index storage usage.
- Broader indexing can make more local files discoverable through Windows Search, subject to Windows permissions.
- The reset option restores default crawl scopes and Classic mode; it is **not** a backup or restoration of your previous custom settings. Record existing custom scopes and service settings before modifying them.
- Some COM errors are currently caught without being reported, so the displayed status or success message may not reflect every operation. Verify the result in Windows Indexing Options.
- The script contains no intentional network requests or telemetry. It uses PowerShell's process-level `ExecutionPolicy Bypass` and requests administrative access for changes.
- The project is experimental. Use on a test system or VM first if your indexing configuration is important.

## Troubleshooting

If results are missing, check that `WSearch` is running, the relevant location is included in Indexing Options and indexing has had time to complete. Reconnect removable drives before running the utility again. If execution is blocked by policy, do not bypass organizational restrictions.

For background information, see [Microsoft's Windows Search indexing documentation](https://support.microsoft.com/en-us/windows/experience/performance-optimization/search-indexing-in-windows) and [Windows Search crawl scope API documentation](https://learn.microsoft.com/en-us/windows/win32/api/searchapi/nn-searchapi-isearchcrawlscopemanager).

## Contributing

Bug reports, compatibility reports and pull requests are welcome. When reporting an issue, include your Windows version and build (`winver`), drive type and file system, selected mode and any relevant error messages. Redact personal file paths and sensitive information.

[Report an issue](https://github.com/bvtutekin/winsearch-global/issues)

## License

Distributed under the [MIT License](LICENSE). Provided as is, without warranty. This is an independent project and is not affiliated with Microsoft.

## Author

Developed by **bvtutekin** · [Website](https://bvtutekin.com) · [GitHub](https://github.com/bvtutekin)
