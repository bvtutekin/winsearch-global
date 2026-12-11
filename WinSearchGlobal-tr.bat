@echo off
setlocal
chcp 65001 >nul
title Windows Arama - Tum Takili Diskleri Dahil Et

set "BAT_SELF=%~f0"
set "BAT_ARG=%~1"

if /i "%BAT_ARG%"=="/status" goto :RUN_PS

:: Yonetici yetkisi kontrolu (Otomatik UAC yukseltme)
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Bu islem icin Yonetici yetkisi gerekiyor. Izin isteniyor...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "if ($env:BAT_ARG) { Start-Process -FilePath 'cmd.exe' -ArgumentList ('/c \"\"' + $env:BAT_SELF + '\" ' + $env:BAT_ARG + '\"') -Verb RunAs } else { Start-Process -FilePath $env:BAT_SELF -Verb RunAs }"
    exit /b
)

:RUN_PS
powershell -NoProfile -ExecutionPolicy Bypass -Command "$lines = [System.IO.File]::ReadAllLines($env:BAT_SELF, [System.Text.Encoding]::UTF8); $idx = [Array]::IndexOf($lines, ':: === PS_START ==='); if ($idx -lt 0) { Write-Error 'PS_START bulunamadi!'; exit 1 }; $code = ($lines[($idx + 1)..($lines.Length - 1)] -join [Environment]::NewLine); & ([ScriptBlock]::Create($code)) $env:BAT_ARG"

if /i not "%BAT_ARG%"=="/auto" if /i not "%BAT_ARG%"=="/status" (
    echo.
    pause
)
exit /b

:: === PS_START ===
param([string]$Mode = "")

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = "Stop"

$csharp = @'
using System;
using System.Runtime.InteropServices;

[ComImport, Guid("7D096C5F-AC08-4F1F-BEB7-5C22C517CE39")]
public class CSearchManager {}

[ComImport, Guid("30766BD2-EA1C-4F28-BF27-0B44E2F68DB7")]
public class CSearchRoot {}

[ComImport, Guid("04C18CCF-1F57-4CBD-88CC-3900F5195CE3"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface ISearchRoot {
    void put_Schedule([MarshalAs(UnmanagedType.LPWStr)] string pszSchedule);
    [return: MarshalAs(UnmanagedType.LPWStr)] string get_Schedule();
    void put_RootURL([MarshalAs(UnmanagedType.LPWStr)] string pszUrl);
    [return: MarshalAs(UnmanagedType.LPWStr)] string get_RootURL();
    void put_IsHierarchical([MarshalAs(UnmanagedType.Bool)] bool fIsHierarchical);
    [return: MarshalAs(UnmanagedType.Bool)] bool get_IsHierarchical();
    void put_ProvidesNotifications([MarshalAs(UnmanagedType.Bool)] bool fProvidesNotifications);
    [return: MarshalAs(UnmanagedType.Bool)] bool get_ProvidesNotifications();
    void put_UseNotificationsOnly([MarshalAs(UnmanagedType.Bool)] bool fUseNotificationsOnly);
    [return: MarshalAs(UnmanagedType.Bool)] bool get_UseNotificationsOnly();
}

[ComImport, Guid("AB310581-AC80-11D1-8DF3-00C04FB6EF69"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface ISearchManager {
    void GetIndexerVersionStr([MarshalAs(UnmanagedType.LPWStr)] out string ppszVersionString);
    void GetIndexerVersion(out uint pdwMajor, out uint pdwMinor);
    void GetParameter([MarshalAs(UnmanagedType.LPWStr)] string pszName, out IntPtr ppValue);
    void SetParameter([MarshalAs(UnmanagedType.LPWStr)] string pszName, IntPtr pValue);
    void get_ProxyName([MarshalAs(UnmanagedType.LPWStr)] out string ppszProxyName);
    void get_BypassList([MarshalAs(UnmanagedType.LPWStr)] out string ppszBypassList);
    void SetProxy(int sUseProxy, [MarshalAs(UnmanagedType.Bool)] bool fLocalByPassProxy, uint dwPortNumber, [MarshalAs(UnmanagedType.LPWStr)] string pszProxyName, [MarshalAs(UnmanagedType.LPWStr)] string pszByPassList);
    ISearchCatalogManager GetCatalog([MarshalAs(UnmanagedType.LPWStr)] string pszCatalog);
}

[ComImport, Guid("AB310581-AC80-11D1-8DF3-00C04FB6EF50"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface ISearchCatalogManager {
    [return: MarshalAs(UnmanagedType.LPWStr)] string get_Name();
    IntPtr GetParameter([MarshalAs(UnmanagedType.LPWStr)] string pszName);
    void SetParameter([MarshalAs(UnmanagedType.LPWStr)] string pszName, IntPtr pValue);
    void GetCatalogStatus(out int pStatus, out int pPausedReason);
    void Reset();
    void Reindex();
    void ReindexMatchingURLs([MarshalAs(UnmanagedType.LPWStr)] string pszPattern);
    void ReindexSearchRoot([MarshalAs(UnmanagedType.LPWStr)] string pszRoot);
    void put_ConnectTimeout(uint dwConnectTimeout);
    uint get_ConnectTimeout();
    void put_DataTimeout(uint dwDataTimeout);
    uint get_DataTimeout();
    int NumberOfItems();
    void NumberOfItemsToIndex(out int plIncrementalCount, out int plNotificationQueue, out int plHighPriorityQueue);
    [return: MarshalAs(UnmanagedType.LPWStr)] string URLBeingIndexed();
    uint GetURLIndexingState([MarshalAs(UnmanagedType.LPWStr)] string psz);
    IntPtr GetPersistentItemsChangedSink();
    void RegisterViewForNotification([MarshalAs(UnmanagedType.LPWStr)] string pszView, IntPtr pViewChangedSink, out uint pdwCookie);
    void GetItemsChangedSink(IntPtr pISearchNotifyInlineSite, ref Guid riid, out IntPtr ppv, out Guid pGUIDCatalogResetSignature, out Guid pGUIDCheckPointSignature, out uint pdwLastCheckPointNumber);
    void UnregisterViewForNotification(uint dwCookie);
    void SetExtensionClusion([MarshalAs(UnmanagedType.LPWStr)] string pszExtension, [MarshalAs(UnmanagedType.Bool)] bool fExclude);
    IntPtr EnumerateExcludedExtensions();
    IntPtr GetQueryHelper();
    void put_DiacriticSensitivity([MarshalAs(UnmanagedType.Bool)] bool fDiacriticSensitive);
    [return: MarshalAs(UnmanagedType.Bool)] bool get_DiacriticSensitivity();
    ISearchCrawlScopeManager GetCrawlScopeManager();
}

[ComImport, Guid("AB310581-AC80-11D1-8DF3-00C04FB6EF55"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface ISearchCrawlScopeManager {
    void AddDefaultScopeRule([MarshalAs(UnmanagedType.LPWStr)] string pszUrl, [MarshalAs(UnmanagedType.Bool)] bool fInclude, uint fFollowFlags);
    void AddRoot([MarshalAs(UnmanagedType.Interface)] ISearchRoot pSearchRoot);
    void RemoveRoot([MarshalAs(UnmanagedType.LPWStr)] string pszUrl);
    IntPtr EnumerateRoots();
    void AddHierarchicalScope([MarshalAs(UnmanagedType.LPWStr)] string pszUrl, [MarshalAs(UnmanagedType.Bool)] bool fInclude, [MarshalAs(UnmanagedType.Bool)] bool fDefault, [MarshalAs(UnmanagedType.Bool)] bool fOverrideChildren);
    void AddUserScopeRule([MarshalAs(UnmanagedType.LPWStr)] string pszUrl, [MarshalAs(UnmanagedType.Bool)] bool fInclude, [MarshalAs(UnmanagedType.Bool)] bool fOverrideChildren, uint fFollowFlags);
    void RemoveScopeRule([MarshalAs(UnmanagedType.LPWStr)] string pszRule);
    IntPtr EnumerateScopeRules();
    [return: MarshalAs(UnmanagedType.Bool)] bool HasParentScopeRule([MarshalAs(UnmanagedType.LPWStr)] string pszUrl);
    [return: MarshalAs(UnmanagedType.Bool)] bool HasChildScopeRule([MarshalAs(UnmanagedType.LPWStr)] string pszUrl);
    [return: MarshalAs(UnmanagedType.Bool)] bool IncludedInCrawlScope([MarshalAs(UnmanagedType.LPWStr)] string pszUrl);
    void IncludedInCrawlScopeEx([MarshalAs(UnmanagedType.LPWStr)] string pszUrl, [MarshalAs(UnmanagedType.Bool)] out bool pfIsIncluded, out int pReason);
    void RevertToDefaultScopes();
    void SaveAll();
}

public static class WinSearchConfigurator {
    public static bool IsIncluded(string rootPath) {
        var mgr = (ISearchManager)(new CSearchManager());
        var cat = mgr.GetCatalog("SystemIndex");
        var csm = cat.GetCrawlScopeManager();
        string url = "file:///" + rootPath;
        return csm.IncludedInCrawlScope(url);
    }

    public static int GetIndexedCount() {
        var mgr = (ISearchManager)(new CSearchManager());
        var cat = mgr.GetCatalog("SystemIndex");
        return cat.NumberOfItems();
    }

    public static int GetPendingCount() {
        var mgr = (ISearchManager)(new CSearchManager());
        var cat = mgr.GetCatalog("SystemIndex");
        int inc, notif, high;
        cat.NumberOfItemsToIndex(out inc, out notif, out high);
        return inc + notif + high;
    }

    public static void IncludeDrive(string rootPath, bool supportsNotifications) {
        var mgr = (ISearchManager)(new CSearchManager());
        var cat = mgr.GetCatalog("SystemIndex");
        var csm = cat.GetCrawlScopeManager();
        string url = "file:///" + rootPath;

        var searchRoot = (ISearchRoot)(new CSearchRoot());
        searchRoot.put_RootURL(url);
        searchRoot.put_IsHierarchical(true);
        searchRoot.put_ProvidesNotifications(supportsNotifications);

        try {
            csm.AddRoot(searchRoot);
        } catch {
            // Kok zaten kayitliysa devam et
        }

        // fInclude=true, fOverrideChildren=false (Windows, Temp, $RECYCLE.BIN gibi sistem istisnalarini korur), FF_INDEXCOMPLEXURLS=1
        csm.AddUserScopeRule(url, true, false, 1);
        csm.SaveAll();

        try {
            cat.ReindexSearchRoot(url);
        } catch {
            // SaveAll zaten taramayi kuyruga alir
        }
    }

    public static void ResetToDefaults() {
        var mgr = (ISearchManager)(new CSearchManager());
        var cat = mgr.GetCatalog("SystemIndex");
        var csm = cat.GetCrawlScopeManager();
        csm.RevertToDefaultScopes();
        csm.SaveAll();
    }
}
'@

if (-not ("WinSearchConfigurator" -as [type])) {
    Add-Type -TypeDefinition $csharp
}

function Ensure-SearchServiceRunning {
    $svc = Get-Service -Name "WSearch" -ErrorAction SilentlyContinue
    if ($null -eq $svc) {
        throw "Windows Search (WSearch) servisi bu sistemde bulunamadi!"
    }
    if ($svc.StartType -eq 'Disabled') {
        Write-Host "[*] Windows Search servisi 'Otomatik' olarak ayarlaniyor..." -ForegroundColor Yellow
        Set-Service -Name "WSearch" -StartupType Automatic
    }
    if ($svc.Status -ne 'Running') {
        Write-Host "[*] Windows Search servisi baslatiliyor..." -ForegroundColor Yellow
        Start-Service -Name "WSearch"
        Start-Sleep -Seconds 2
    }
}

function Get-AttachedTargetDrives([bool]$IncludeRemovable) {
    $allowedTypes = @([System.IO.DriveType]::Fixed)
    if ($IncludeRemovable) {
        $allowedTypes += [System.IO.DriveType]::Removable
    }
    return [System.IO.DriveInfo]::GetDrives() | Where-Object {
        $_.IsReady -and ($allowedTypes -contains $_.DriveType)
    }
}

function Show-CurrentStatus {
    Write-Host ""
    Write-Host "==================================================================" -ForegroundColor Cyan
    Write-Host "   WINDOWS ARAMA (WSEARCH) VE TAKILI DISKLERIN MEVCUT DURUMU" -ForegroundColor Cyan
    Write-Host "==================================================================" -ForegroundColor Cyan

    $svc = Get-Service -Name "WSearch" -ErrorAction SilentlyContinue
    $regPath = "HKLM:\SOFTWARE\Microsoft\Windows Search"
    $enhanced = 0
    if (Test-Path $regPath) {
        $prop = Get-ItemProperty -Path $regPath -Name "EnableFindMyFiles" -ErrorAction SilentlyContinue
        if ($null -ne $prop) { $enhanced = $prop.EnableFindMyFiles }
    }

    $modeText = if ($enhanced -eq 1) { "Gelismis (Tum Bilgisayar)" } else { "Klasik (Sadece Kitapliklar/Masaustu)" }
    $modeColor = if ($enhanced -eq 1) { "Green" } else { "Yellow" }

    Write-Host ("  Servis Durumu        : {0} ({1})" -f $svc.Status, $svc.StartType)
    Write-Host -NoNewline "  Arama Modu           : "
    Write-Host $modeText -ForegroundColor $modeColor

    if ($svc.Status -eq 'Running') {
        try {
            $indexed = [WinSearchConfigurator]::GetIndexedCount()
            $pending = [WinSearchConfigurator]::GetPendingCount()
            Write-Host ("  Indekslenen Oge      : {0:N0} (Sirada bekleyen: {1:N0})" -f $indexed, $pending)
        } catch {}
    }

    Write-Host "------------------------------------------------------------------" -ForegroundColor DarkGray
    Write-Host ("  {0,-8} {1,-18} {2,-14} {3,-10} {4}" -f "Surucu", "Etiket", "Tur", "DosyaSis", "Arama Kapsami") -ForegroundColor White
    Write-Host "------------------------------------------------------------------" -ForegroundColor DarkGray

    $drives = Get-AttachedTargetDrives -IncludeRemovable $true
    foreach ($d in $drives) {
        $label = if ([string]::IsNullOrWhiteSpace($d.VolumeLabel)) { "(Isimsiz Disk)" } else { $d.VolumeLabel }
        $typeTr = if ($d.DriveType -eq [System.IO.DriveType]::Fixed) { "Sabit Disk" } else { "USB/Tasinabilir" }
        $inc = $false
        if ($svc.Status -eq 'Running') {
            try { $inc = [WinSearchConfigurator]::IsIncluded($d.Name) } catch {}
        }
        $statusStr = if ($inc) { "[DAHIL]" } else { "[HARIC]" }
        $color = if ($inc) { "Green" } else { "Red" }

        Write-Host -NoNewline ("  {0,-8} {1,-18} {2,-14} {3,-10} " -f $d.Name, $label, $typeTr, $d.DriveFormat)
        Write-Host $statusStr -ForegroundColor $color
    }
    Write-Host "==================================================================" -ForegroundColor Cyan
}

function Enable-AllDrivesSearch([bool]$IncludeRemovable) {
    Ensure-SearchServiceRunning

    $regPath = "HKLM:\SOFTWARE\Microsoft\Windows Search"
    Write-Host ""
    Write-Host "[1/3] Windows 'Gelismis Arama Modu' (EnableFindMyFiles = 1) etkinlestiriliyor..." -ForegroundColor Cyan
    Set-ItemProperty -Path $regPath -Name "EnableFindMyFiles" -Value 1 -Type DWord

    $remVal = if ($IncludeRemovable) { 0 } else { 1 }
    Set-ItemProperty -Path $regPath -Name "DisableAutomaticRemovableDriveIndexing" -Value $remVal -Type DWord

    $drives = Get-AttachedTargetDrives -IncludeRemovable $IncludeRemovable
    Write-Host ("[2/3] Takili diskler ({0} adet) Windows Arama indeksine ekleniyor..." -f $drives.Count) -ForegroundColor Cyan

    foreach ($d in $drives) {
        $label = if ([string]::IsNullOrWhiteSpace($d.VolumeLabel)) { "Isimsiz Disk" } else { $d.VolumeLabel }
        $supportsNotif = ($d.DriveFormat -in @("NTFS", "ReFS"))
        Write-Host ("      -> Ekleniyor: {0} ({1} - {2})..." -f $d.Name, $label, $d.DriveFormat) -ForegroundColor Yellow
        [WinSearchConfigurator]::IncludeDrive($d.Name, $supportsNotif)
    }

    Write-Host "[3/3] Windows Search servisi yeni kapsami uygulamasi icin yenileniyor..." -ForegroundColor Cyan
    Restart-Service -Name "WSearch" -Force
    Start-Sleep -Seconds 2

    Write-Host ""
    Write-Host "[OK] Islem basariyla tamamlandi!" -ForegroundColor Green
    Write-Host "     Not: Disklerdeki dosya sayisina bagli olarak ilk indekslemenin arka planda" -ForegroundColor Gray
    Write-Host "     tamamlanmasi birkac dakika surebilir. Indeksleme bittikce tum disklerdeki" -ForegroundColor Gray
    Write-Host "     dosya ve klasorler Windows Arama kutusunda aninda cikacaktir." -ForegroundColor Gray

    Show-CurrentStatus
}

function Reset-SearchDefaults {
    Ensure-SearchServiceRunning
    $regPath = "HKLM:\SOFTWARE\Microsoft\Windows Search"
    Write-Host ""
    Write-Host "[*] Windows Arama ayarlari varsayilan ('Klasik') moda donduruluyor..." -ForegroundColor Yellow
    Set-ItemProperty -Path $regPath -Name "EnableFindMyFiles" -Value 0 -Type DWord
    Set-ItemProperty -Path $regPath -Name "DisableAutomaticRemovableDriveIndexing" -Value 1 -Type DWord
    [WinSearchConfigurator]::ResetToDefaults()
    Restart-Service -Name "WSearch" -Force
    Start-Sleep -Seconds 2
    Write-Host "[OK] Varsayilan Windows Arama kapsam ayarlarina donuldu." -ForegroundColor Green
    Show-CurrentStatus
}

if ($Mode -eq "/status") {
    Show-CurrentStatus
    exit 0
}

if ($Mode -eq "/auto") {
    Enable-AllDrivesSearch -IncludeRemovable $true
    exit 0
}

:MenuLoop while ($true) {
    Show-CurrentStatus
    Write-Host ""
    Write-Host "  Secenekler:" -ForegroundColor White
    Write-Host "    [1] Tum Takili Diskleri Aramaya Dahil Et (Sabit Diskler + USB Diskler) [Onerilen]" -ForegroundColor Green
    Write-Host "    [2] Sadece Sabit Diskleri Dahil Et (SSD / HDD - USB bellekler haric)" -ForegroundColor Cyan
    Write-Host "    [3] Durumu Yenile (Indeksleme ilerlemesini gor)" -ForegroundColor Gray
    Write-Host "    [4] Windows Varsayilan Arama Ayarlarina Geri Don (Sifirla)" -ForegroundColor Yellow
    Write-Host "    [0] Cikis" -ForegroundColor DarkGray
    Write-Host ""
    $choice = Read-Host "  Seciminiz (Varsayilan = 1)"
    if ([string]::IsNullOrWhiteSpace($choice)) { $choice = "1" }

    switch ($choice.Trim()) {
        "1" {
            Enable-AllDrivesSearch -IncludeRemovable $true
            break MenuLoop
        }
        "2" {
            Enable-AllDrivesSearch -IncludeRemovable $false
            break MenuLoop
        }
        "3" {
            Clear-Host
            continue MenuLoop
        }
        "4" {
            $confirm = Read-Host "  Varsayilan ayarlara donmek istediginize emin misiniz? (E/H)"
            if ($confirm -match "^[EeYy]") {
                Reset-SearchDefaults
                break MenuLoop
            }
            Clear-Host
            continue MenuLoop
        }
        "0" {
            Write-Host "  Cikis yapiliyor..." -ForegroundColor Gray
            break MenuLoop
        }
        default {
            Write-Host "  [!] Gecersiz secim, lutfen tekrar deneyin." -ForegroundColor Red
            Start-Sleep -Seconds 1
            Clear-Host
            continue MenuLoop
        }
    }
}
