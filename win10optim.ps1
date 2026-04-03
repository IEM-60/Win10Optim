# Microsoft Office telemetry remover and privacy optimizer script
# PowerShell 7 compatible / Must be run as administrator
# Author: IEMV
# Version 00.27.03 - 2025-10-25

# FUNCTIONS
# Registry edit function
function Edit-RegxDW {
	param (
		[string]$rpath,
        [string]$rname,
        [object]$rvalue,
        [Microsoft.Win32.RegistryValueKind]$rtype = [Microsoft.Win32.RegistryValueKind]::DWord
	)
	
	if (Test-Path $rpath) {
		$readvalue = Get-ItemProperty -Path $rpath -Name $rname -ErrorAction SilentlyContinue
		
		if ($readvalue -ne $null -and $readvalue.PSObject.Properties.Name -contains $rname) {
			Write-Host "[$rname] is set to: $($readvalue.$rname)" -ForegroundColor Yellow
				
			if ($readvalue.$rname -ne $rvalue) {
				$regxresponse = Read-Host "Set $rname to $rvalue ? (Y/N)"
					
				if ($regxresponse -match "^[Yy]$") {
					# Set property to desired value
					Set-ItemProperty -Path $rpath -Name $rname -Type $rtype -Value $rvalue
					Write-Host "[$rname] set to $rvalue" -ForegroundColor Green
				}
	
				else {
					Write-Host "[$rname] settings were not modified" -ForegroundColor Magenta
				}
					
			}
					
			else {
				Write-Host "[$rname] already set to $rvalue" -ForegroundColor Green
			}
	
		}
	
		else {
			Write-Host "[$rname] is not set" -ForegroundColor Yellow
			
			$regxresponse = Read-Host "Set $rname to $rvalue ? (Y/N)"
					
				if ($regxresponse -match "^[Yy]$") {
					# Set property to desired value
					Set-ItemProperty -Path $rpath -Name $rname -Type $rtype -Value $rvalue
					Write-Host "[$rname] set to $rvalue" -ForegroundColor Green
				}
					
				else {
					Write-Host "[$rname] settings were not modified" -ForegroundColor Magenta
				}
					
		}
		
	}
	
	else {
		Write-Host "Path does not exist" -ForegroundColor Magenta
		
		$regxresponse = Read-Host "Create registry key and set $rname to $rvalue ? (Y/N)"
					
		if ($regxresponse -match "^[Yy]$") {
			# Create registry path
			New-Item -Path $rpath -Force
			Write-Host "Registry path created" -ForegroundColor green
			# Set property to desired value
			Set-ItemProperty -Path $rpath -Name $rname -Type $rtype -Value $rvalue
			Write-Host "[$rname] set to $rvalue" -ForegroundColor Green
		}
					
		else {
			Write-Host "[$rname] settings were not modified" -ForegroundColor Magenta
		}
					
	}

	
}
# Function ends

#Disable scheduled tasks function
# Function starts
function Task-Disabling {
	param (
		[Parameter(Mandatory)]
		[string]$tskpath,
		
		[Parameter(Mandatory)]
		[string]$tskname
		
	)
	
	try {
		$taskstat = (Get-ScheduledTask -TaskName "$tskname" -TaskPath "$tskpath" -ErrorAction Stop).State
		
		Write-Host "[$tskname] status is: $taskstat" -ForegroundColor Yellow

		if ($taskstat -ne "Disabled") {
			$taskresponse = Read-Host "Would you like to set $tskname status to: Disabled (Y/N)"
			if ($taskresponse -match "^[Yy]$") {
				Get-ScheduledTask -TaskName "$tskname" -TaskPath "$tskpath" | Disable-ScheduledTask
				Write-Host "$tskname was disabled" -ForegroundColor Green
			}
			
			else {
				Write-Host "No changes made to [$tskname]" -ForegroundColor Magenta
			}		
		}
		
		else {
			Write-Host "$tskname already disabled" -ForegroundColor Green
		}
	
	}
	
	catch {
		Write-Host "[$tskname] not found or path does not exist" -ForegroundColor Magenta
	}
	
}
#Function ends


$INTRO = @" 

 __  ______  __    __  __   __  
/\ \/\  ___\/\ "-./  \/\ \ / /  
\ \ \ \  __\\ \ \-./\ \ \ \'/   
 \ \_\ \_____\ \_\ \ \_\ \__|   
  \/_/\/_____/\/_/  \/_/\/_/    

	WIN10OPTIM
     Check and disable:
   - Windows 10 telemetry -
   - Preview build program -
   - Microsoft Office telemetry -
   - Unnecessary/privacy invasive processes -
   - Microsoft compatibility appraiser -
   - Feedback notifications -
   - Windows Customer Experience Improvement Program -
   - Windows error reporting -  
   - Location tracking - 
   - Advertising ID -
   - Tailored experiences -
   - Cortana -
   - Typing collection -
   - Background apps -
   - App install restrictions -
   - Activity history -
   - Tips, sugestions and ads -
   - Parental control -
   - Webcam -
   - Microphone -
   - Windows activity feed -
   - Copilot -
   - Microsoft Edge startup boost and background mode - 
   - More privacy and performance oriented tweaks -
"@

Write-Host $INTRO -ForegroundColor green

Write-Host

Write-Host "Press any key to continue" -ForegroundColor Green
[void][System.Console]::ReadKey($true)

# Check for admin rights
$principal = [Security.Principal.WindowsPrincipal](
    [Security.Principal.WindowsIdentity]::GetCurrent()
)

If (-not $principal.IsInRole(
        [Security.Principal.WindowsBuiltInRole] "Administrator"
    )) {
    Write-Host "Please run this script with admin privileges" -ForegroundColor Red
    return
}

Write-Host
Write-Host

# Time stamp
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
# Backup directory
$backupFolder = "C:\Backups"

# Notice
Write-Host "WARNING:" -ForegroundColor Red
Write-Host "This script will let you alter important system settings like:" -ForegroundColor Yellow
Write-Host "Registry entries, services, scheduled tasks and policies." -ForegroundColor Yellow
Write-Host "It's strongly recommended to create a restore point and a registry backup for your system." -ForegroundColor Yellow
Write-Host "Before starting making changes, the script will let you create both if you choose to." -ForegroundColor Yellow

Write-Host

# Restore point user prompt
$restorepresp = Read-Host "Do you want to create a restore point before starting? (recommended) (Y/N)"

if ($restorepresp -match "^[Yy]$") {
	Write-Host "Creating restore point..." -ForegroundColor Yellow
	Write-Host "This might take a while..." -ForegroundColor Yellow
	
	powershell.exe -Command "Checkpoint-Computer -Description 'Before new settings' -RestorePointType 'MODIFY_SETTINGS'"
	
	Write-Host
	Write-Host "Restore point created" -ForegroundColor Green
	Write-Host
}

else {
	Write-Host "Proceeding without restore point" -ForegroundColor Magenta
}

# Registry backup user prompt
$backupresp = Read-Host "Do you want to create a registry backup before starting? (recommended) (Y/N)"

if ($backupresp -match "^[Yy]$") {
	
	if (-not(Test-Path $backupFolder)) {
    New-Item -Path $backupFolder -ItemType Directory | Out-Null
	}
	
	Write-Host "Creating registry backup in C:\Backups" -ForegroundColor Yellow
	Write-Host "This might take a while..." -ForegroundColor Yellow
	reg export HKLM "$backupFolder\HKLM_Backup_$timestamp.reg" /y | Out-Null
	reg export HKCU "$backupFolder\HKCU_Backup_$timestamp.reg" /y | Out-Null
	Write-Host
	Write-Host "Registry backup complete" -ForegroundColor Green
	Write-Host
}

else {
	Write-Host "Proceeding without registry backup" -ForegroundColor Magenta
	Write-Host
}

# Settings > Privacy block block
$BLOCKSETPRIV = @"
/////////////////////////
///SETTINGS > PRIVACY///
///////////////////////
"@

Write-Host $BLOCKSETPRIV -ForegroundColor blue

Write-Host
Write-Host "This section will change the settings from the Settings > Privacy menu in Windows 10 and its sub-menus"
Write-Host "The toggles are controlled by the following registry keys and basically everything will be disabled"
Write-Host "All the settings disabled by the script through a policy, will left the toggle greyed out in the UI menu"

# Windows permissions
# General

Write-Host

Write-Host ::: Windows permissions ::: -ForegroundColor Cyan
Write-Host ::: General ::: -ForegroundColor Cyan

Write-host "Path: HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -ForegroundColor Gray
Write-Host "HKLM Advertising ID enabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" `
-rname "Enabled" -rvalue 0

Write-Host

Write-host "Path: HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -ForegroundColor Gray
Write-Host "HKCU Advertising ID enabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" `
-rname "Enabled" -rvalue 0

Write-Host

Write-host "Path: HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" -ForegroundColor Gray
Write-Host "Advertising ID DisabledByGroupPolicy status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AdvertisingInfo" `
-rname "DisabledByGroupPolicy" -rvalue 1

Write-Host

# Controls whether or no, Microsoft sends your preferred language to websites and web services
Write-host "Path: HKCU:\Control Panel\International\User Profile" -ForegroundColor Gray
Write-Host "HttpAcceptLanguageOptOut staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Control Panel\International\User Profile" `
-rname "HttpAcceptLanguageOptOut" -rvalue 1

Write-Host

# Setting for the tracking of app launches for the "frequently used apps" or "most used apps" in the start menu
Write-Host "Path: HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -ForegroundColor Gray
Write-Host "Start_TrackProgs status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
-rname "Start_TrackProgs" -rvalue 0

Write-Host

# Speech

Write-Host ::: Speech ::: -ForegroundColor Cyan

Write-Host "Speech recognition"
Write-Host "Path: HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy" -ForegroundColor Gray
Write-Host "HasAccepted status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Speech_OneCore\Settings\OnlineSpeechPrivacy" `
-rname "HasAccepted" -rvalue 0

Write-Host

# Inking and typing personalization

Write-Host ::: Inking and typing personalization ::: -ForegroundColor Cyan

Write-Host "Path: HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\TextInput" -ForegroundColor Gray
Write-Host "AllowLinguisticDataCollection status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\TextInput" `
-rname "AllowLinguisticDataCollection" -rvalue 0

Write-Host

Write-Host "Path: HKCU:\Software\Microsoft\Input\TIPC" -ForegroundColor Gray
Write-Host "Enabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Input\TIPC" `
-rname "Enabled" -rvalue 0

Write-Host

Write-Host "Path: HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" -ForegroundColor Gray
Write-Host "HKLM RestrictImplicitTextCollection status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" `
-rname "RestrictImplicitTextCollection" -rvalue 1

Write-Host

Write-Host "Path: HKCU:\SOFTWARE\Microsoft\InputPersonalization" -ForegroundColor Gray
Write-Host "HKCU RestrictImplicitTextCollection status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\InputPersonalization" `
-rname "RestrictImplicitTextCollection" -rvalue 1

Write-Host

Write-Host "Path: HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" -ForegroundColor Gray
Write-Host "HKLM RestrictImplicitInkCollection status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" `
-rname "RestrictImplicitInkCollection" -rvalue 1

Write-Host

Write-Host "Path: HKCU:\SOFTWARE\Microsoft\InputPersonalization" -ForegroundColor Gray
Write-Host "HKCU RestrictImplicitInkCollection status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\InputPersonalization" `
-rname "RestrictImplicitInkCollection" -rvalue 1

Write-Host

Write-Host "Path: HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore" -ForegroundColor Gray
Write-Host "HarvestContacts status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\InputPersonalization\TrainedDataStore" `
-rname "HarvestContacts" -rvalue 0

Write-Host

Write-Host "Typing and handwriting recolection"
Write-Host "Path: HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" -ForegroundColor Gray
Write-Host "AllowInputPersonalization status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\InputPersonalization" `
-rname "AllowInputPersonalization" -rvalue 0

Write-Host

# Diagnostics and feedback

Write-Host ::: Diagnostics and feedback ::: -ForegroundColor Cyan

Write-Host "This is one of the main telemetry controllers"
Write-Host "Path: HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" -ForegroundColor Gray
Write-Host "Windows -> DataCollection -> AllowTelemtry status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" `
-rname "AllowTelemetry" -rvalue 0

Write-Host

Write-Host "This is one of the main telemetry controllers"
Write-Host "Path: HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -ForegroundColor Gray
Write-Host "CurrentVersion -> Policies -> MaxTelemetryAllowed status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" `
-rname "MaxTelemetryAllowed" -rvalue 0

Write-Host

Write-Host "Telemetry related"
Write-Host "Path: HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -ForegroundColor Gray
Write-Host "CurrentVersion -> Policies -> AllowTelemetry status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" `
-rname "AllowTelemetry" -rvalue 0

Write-Host

Write-Host "Telemetry related"
Write-Host "Path: HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Policies\DataCollection" -ForegroundColor Gray
Write-Host "Wow6432Node... -> Policies -> MaxTelemetryAllowed status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Policies\DataCollection" `
-rname "MaxTelemetryAllowed" -rvalue 0

Write-Host

Write-Host "Wow6432Node... -> Policies -> AllowTelemetry status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Policies\DataCollection" `
-rname "AllowTelemetry" -rvalue 0

Write-Host

Write-Host "LimitDiagnosticLogCollection status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" `
-rname "LimitDiagnosticLogCollection" -rvalue 1

Write-Host

Write-Host "AllowDeviceNameInDiagnosticData status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" `
-rname "AllowDeviceNameInDiagnosticData" -rvalue 0

Write-Host

Write-Host "TailoredExperiencesWithDiagnosticDataEnabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy" `
-rname "TailoredExperiencesWithDiagnosticDataEnabled" -rvalue 0

Write-Host

Write-Host "DisableDiagnosticDataViewer status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" `
-rname "DisableDiagnosticDataViewer" -rvalue 0

Write-Host

# Activity history

Write-Host ::: Activity history ::: -ForegroundColor Cyan

Write-Host "PublishUserActivities status:" -ForegroundColor blue

Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" `
-rname "PublishUserActivities" -rvalue 0

Write-Host

Write-Host "UploadUserActivities status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" `
-rname "UploadUserActivities" -rvalue 0

Write-Host

Write-Host "EnableActivityFeed status:" -ForegroundColor blue # Disable timeline
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" `
-rname "EnableActivityFeed" -rvalue 0

Write-Host

# App permissions
# Notifications

Write-Host ::: App permissions ::: -ForegroundColor Cyan
Write-Host ::: Notifications ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> userNotificationListener -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> userNotificationListener -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userNotificationListener" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Account Info
Write-Host ::: Account info ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> userAccountInformation -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> userAccountInformation -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userAccountInformation" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKLM LetAppsAccessAccountInfo:" -ForegroundColor blue

Edit-RegxDW -rpath "HKLM:\Software\Policies\Microsoft\Windows\AppPrivacy" `
-rname "LetAppsAccessAccountInfo" -rvalue 2

Write-Host

Write-Host "HKCU LetAppsAccessAccountInfo:" -ForegroundColor blue

Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\AppPrivacy" `
-rname "LetAppsAccessAccountInfo" -rvalue 2

Write-Host

# Contacts
Write-Host ::: Contacts ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> contacts -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> contacts -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\contacts" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Calendars
Write-Host ::: Calendar ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> appointments -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> appointments -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appointments" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Phone calls
Write-Host ::: Phone calls ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> Phone calls -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> Phone calls -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\phoneCall" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Tasks
Write-Host ::: Tasks ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> userDataTasks -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> userDataTasks -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\userDataTasks" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Messaging
Write-Host ::: Messaging ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> chat -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> chat -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\chat" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Radios
Write-Host ::: Radios ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> radios -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\radios" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> radios -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\radios" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Background apps
Write-Host ::: Background apps ::: -ForegroundColor Cyan

Write-Host "GlobalUserDisabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" `
-rname "GlobalUserDisabled" -rvalue 1

Write-Host

Write-Host "LetAppsRunInBackground status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" `
-rname "LetAppsRunInBackground" -rvalue 2

Write-Host

Write-Host "BackgroundAppGlobalToggle status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" `
-rname "BackgroundAppGlobalToggle" -rvalue 0

Write-Host

# App diagnostics
Write-Host ::: App diagnostics ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> appDiagnostics -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> appDiagnostics -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "LetAppsGetDiagnosticInfo status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppPrivacy" `
-rname "LetAppsGetDiagnosticInfo" -rvalue 2

Write-Host

# Documents
Write-Host ::: Documents ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> documentsLibrary -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\documentsLibrary" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> documentsLibrary -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\documentsLibrary" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Pictures
Write-Host ::: Pictures ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> picturesLibrary -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\picturesLibrary" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> picturesLibrary -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\picturesLibrary" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# Videos
Write-Host ::: Videos ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> videosLibrary -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\videosLibrary" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> videosLibrary -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\videosLibrary" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

# File system
Write-Host ::: File system ::: -ForegroundColor Cyan

Write-Host "HKLM ConsentStore -> broadFileSystemAccess -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\broadFileSystemAccess" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKCU ConsentStore -> broadFileSystemAccess -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\broadFileSystemAccess" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host
Write-Host
Write-Host

# Feedback notifications block
$BLOCKFN = @"
//////////////////////////////
///FEEDBACK NOTIFICATIONS ///
////////////////////////////
"@

Write-Host $BLOCKFN -ForegroundColor blue

Write-Host "System initiated user feedback programed prompts" -ForegroundColor blue

Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Siuf\Rules" `
-rname "NumberOfSIUFInPeriod" -rvalue 0

Write-Host

Write-Host "System initiated user feedback programed period (in days)" -ForegroundColor blue

Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Siuf\Rules" `
-rname "PeriodInDays" -rvalue 0

Write-Host

Write-Host "DoNotShowFeedbackNotifications status:" -ForegroundColor blue

Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" `
-rname "DoNotShowFeedbackNotifications" -rvalue 1

Write-Host

Write-Host "Notification Task status:" -ForegroundColor blue
Task-Disabling -tskname "Notification Task" -tskpath "\Microsoft\Windows\Feedback\Siuf\"

Write-Host

Write-Host "DmClient status:" -ForegroundColor blue
Task-Disabling -tskname "DmClient" -tskpath "\Microsoft\Windows\Feedback\Siuf\"

Write-Host

Write-Host "DmClientOnScenarioDownload status:" -ForegroundColor blue
Task-Disabling -tskname "DmClientOnScenarioDownload" -tskpath "\Microsoft\Windows\Feedback\Siuf\"

Write-Host
Write-Host
Write-Host

# Location tracking block
$BLOCKLT = @"
////////////////////////
///LOCATION TRACKING///
///////////////////////
"@

Write-Host $BLOCKLT -ForegroundColor blue

Write-Host "Location service status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Services\lfsvc\Service\Configuration" `
-rname "Status" -rvalue 0

Write-Host

Write-Host "HKCU ConsentStore -> Location -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "HKLM ConsentStore -> Location -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "ConsentStore -> Location -> NonPackaged -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\location\NonPackaged" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host

Write-Host "SensorPermissionState status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Sensor\Overrides\{BFA794E4-F964-4FDB-90F6-51056BFE4B44}" `
-rname "SensorPermissionState" -rvalue 0

Write-Host

Write-Host "DisableLocation status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" `
-rname "DisableLocation" -rvalue 1

Write-Host

Write-Host "DisableLocationScripting status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" `
-rname "DisableLocationScripting" -rvalue 1

Write-Host

Write-Host "DisableWindowsLocationProvider status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\LocationAndSensors" `
-rname "DisableWindowsLocationProvider" -rvalue 1

Write-Host
Write-Host
Write-Host

# Webcam block
$BLOCKWEBCAM = @"
/////////////
///WEBCAM///
///////////
"@

Write-Host $BLOCKWEBCAM -ForegroundColor blue

Write-Host "HKLM ConsentStore -> webcam -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host "HKCU ConsentStore -> webcam -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\webcam" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host
Write-Host
Write-Host

# Microphone block
$BLOCKMIC = @"
/////////////////
///MICROPHONE///
///////////////
"@

Write-Host $BLOCKMIC -ForegroundColor blue

Write-Host "HKLM ConsentStore -> microphone -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host "HKCU ConsentStore -> microphone -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host "HKLM ConsentStore -> voiceActivation -> Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\voiceActivation" `
-rname "Value" -rvalue "Deny" -rtype ([Microsoft.Win32.RegistryValueKind]::String)

Write-Host
Write-Host
Write-Host


# Preview build block
$BLOCKPREVBUILD = @"
////////////////////
///PREVIEW BUILD///
//////////////////
"@
Write-Host $BLOCKPREVBUILD -ForegroundColor blue

Write-Host "Opt out of preview build program" -ForegroundColor blue

Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\PreviewBuilds" `
-rname "AllowBuildPreview" -rvalue 0

Write-Host
Write-Host
Write-Host

# Office block
$BLOCKOFFICE = @"
/////////////////////////////////
///MICROSOFT OFFICE TELEMETRY///
///////////////////////////////
"@
Write-Host $BLOCKOFFICE -ForegroundColor blue

Write-Host "HKCU policies sendcustomerdata status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\Office\16.0\Common" `
-rname "sendcustomerdata" -rvalue 0

Write-Host

Write-Host "HKCU sendcustomerdata status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Common" `
-rname "sendcustomerdata" -rvalue 0

Write-Host

Write-Host "Microsoft Office DisableTelemetry status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Office\Common\ClientTelemetry" `
-rname "DisableTelemetry" -rvalue 1

Write-Host

Write-Host "Microsoft Office 16.0 DisableTelemetry status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Common\ClientTelemetry" `
-rname "DisableTelemetry" -rvalue 1

Write-Host

Write-Host "EnableLogging status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\Office\16.0\OSM" `
-rname "EnableLogging" -rvalue 0

Write-Host

Write-Host "sendtelemetry status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\Office\16.0\common\clienttelemetry" `
-rname "sendtelemetry" -rvalue 1

Write-Host

Write-Host "usercontentdisabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\office\16.0\common\privacy" `
-rname "usercontentdisabled" -rvalue 1

Write-Host

Write-Host "downloadcontentdisabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\office\16.0\common\privacy" `
-rname "downloadcontentdisabled" -rvalue 1

Write-Host

Write-Host "controllerconnectedservicesenabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\office\16.0\common\privacy" `
-rname "controllerconnectedservicesenabled" -rvalue 1

Write-Host

Write-Host "disconnectedstate status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\office\16.0\common\privacy" `
-rname "disconnectedstate" -rvalue 1

Write-Host

Write-Host "EnableUpload status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\Office\16.0\OSM" `
-rname "EnableUpload" -rvalue 0

Write-Host

Write-Host "VerboseLogging status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Common\ClientTelemetry" `
-rname "VerboseLogging" -rvalue 0

Write-Host

Write-Host "Feedback\enabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Common\Feedback" `
-rname "enabled" -rvalue 0

Write-Host

Write-Host "includescreenshot status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Common\Feedback" `
-rname "includescreenshot" -rvalue 0

Write-Host

Write-Host "Outlook EnableLogging status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Outlook\Options\Mail" `
-rname "EnableLogging" -rvalue 0

Write-Host

Write-Host "Word EnableLogging status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Word\Options" `
-rname "EnableLogging" -rvalue 0

Write-Host

Write-Host "ptwoptin status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\Common\ptwatson" `
-rname "ptwoptin" -rvalue 0

Write-Host

# Prevented applications from interacting with the telemetry agent

Write-Host "pptsolution status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "pptsolution" -rvalue 1

Write-Host

Write-Host "olksolution status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "olksolution" -rvalue 1

Write-Host

Write-Host "wdsolution status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "wdsolution" -rvalue 1

Write-Host

Write-Host "xlsolution status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "xlsolution" -rvalue 1

Write-Host

Write-Host "agave status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "agave" -rvalue 1

Write-Host

Write-Host "comaddins status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "comaddins" -rvalue 1

Write-Host

Write-Host "documentfiles status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "documentfiles" -rvalue 1

Write-Host

Write-Host "templatefiles status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Office\16.0\OSM\preventedapplications" `
-rname "templatefiles" -rvalue 1

Write-Host

# Tasks

Write-Host "OfficeTelemetryAgentFallBack status:" -ForegroundColor blue
Task-Disabling -tskname "OfficeTelemetryAgentFallBack" -tskpath "\Microsoft\Office\"

Write-Host

Write-Host "OfficeTelemetryAgentLogOn status:" -ForegroundColor blue
Task-Disabling -tskname "OfficeTelemetryAgentLogOn" -tskpath "\Microsoft\Office\"

Write-Host
Write-Host
Write-Host

# Services block
$BLOCKSERVICES = @"
/////////////////////////////////////////////////
///TELEMETRY RELATED SERVICES, TASKS AND KEYS///
///////////////////////////////////////////////
"@
Write-Host $BLOCKSERVICES -ForegroundColor blue

# Function starts
# Get service status / stop / disable startup
function Nuke-Serv {
	param (
		[Parameter(Mandatory)]
        [string]$ServName
	)
	
	$targserv = Get-Service -Name $ServName -ErrorAction SilentlyContinue
	
	if ($null -eq $targserv) {
		Write-Host "Service '$ServName' not found" -ForegroundColor Magenta
		Write-Host
		return
	}
	
	$startype = (Get-CimInstance -ClassName Win32_Service -Filter "Name='$ServName'").StartMode
	
	Write-Host "-----------------------------------------------------" -ForegroundColor Yellow
	Write-Host "Service: $($targserv.DisplayName) [$ServName]" -ForegroundColor Yellow
	Write-Host "Status: $($targserv.status)" -ForegroundColor Yellow
	Write-Host "Startup: $startype" -ForegroundColor Yellow
	
	# Prompt to nuke service if not already disabled
	if ($startype.ToLower() -ne 'disabled') {
		$nukeresponse = Read-Host "Would you like to stop and disable the startup of '$ServName'? (Y/N)"
		if ($nukeresponse -match "^[Yy]$") {
			Write-Host "Stopping '$ServName'" -ForegroundColor Green
			Stop-Service -Name "$ServName" -Force
			Write-Host "Disabling '$ServName' startup" -ForegroundColor Green
			Set-Service -Name "$ServName" -StartupType Disabled
			Write-Host
		}
	
		else {
			Write-Host "No changes were made" -ForegroundColor Magenta
			Write-Host
		}
		
	}

	else {
		Write-Host "Service: $($targserv.DisplayName) [$ServName] already disabled" -ForegroundColor Green
	}
}
# Function ends

# Check updated status Function
function Get-ServStat {
	param (
		[Parameter(Mandatory)]
        [string]$ServName
	)
	
	$targserv = Get-Service -Name $ServName -ErrorAction SilentlyContinue
	
	if ($null -eq $targserv) {
		Write-Host "Service '$ServName' not found" -ForegroundColor Magenta
		Write-Host
		return
	}
	
	$startype = (Get-CimInstance -ClassName Win32_Service -Filter "Name='$ServName'").StartMode
	
	Write-Host "Service: $($targserv.DisplayName) [$ServName]" -ForegroundColor Yellow
	Write-Host "Status: $($targserv.status)" -ForegroundColor Yellow
	Write-Host "Startup: $startype" -ForegroundColor Yellow
	Write-Host "-----------------------------------------------------" -ForegroundColor Yellow
}
# Function ends

# List of services to stop and disable
Nuke-Serv -ServName "DiagTrack"
Nuke-Serv -ServName "WerSvc"
Nuke-Serv -ServName "RetailDemo"
Nuke-Serv -ServName "wisvc"
Nuke-Serv -ServName "MapsBroker"
Nuke-Serv -ServName "diagnosticshub.standardcollector.service"
Nuke-Serv -ServName "WMPNetworkSvc"
Nuke-Serv -ServName "dmwappushservice"

# Updated status report
Write-Host
Write-Host
Write-Host "Updated services status:" -ForegroundColor Blue

Get-ServStat -ServName "DiagTrack"
Get-ServStat -ServName "WerSvc"
Get-ServStat -ServName "RetailDemo"
Get-ServStat -ServName "wisvc"
Get-ServStat -ServName "MapsBroker"
Get-ServStat -ServName "diagnosticshub.standardcollector.service"
Get-ServStat -ServName "WMPNetworkSvc"
Get-ServStat -ServName "dmwappushservice"

# DeliveryOptimization
Write-Host
Write-Host

Write-Host "Delivery Optimization service (DoSvc) download mode status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DeliveryOptimization" `
-rname "DODownloadMode" -rvalue 0

Write-Host

Write-Host "Windows\AppCompat\AITEnable status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat" `
-rname "AITEnable" -rvalue 0

Write-Host

Write-Host "AppCompatFlags\AIT\AITEnable status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\AIT\" `
-rname "AITEnable" -rvalue 0

Write-Host

Write-Host "DisableInventory status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat" `
-rname "DisableInventory" -rvalue 1

Write-Host

Write-Host "DisableUAR status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\AppCompat" `
-rname "DisableUAR" -rvalue 1

Write-Host

Write-Host "Current control set AutoLogger-Diagtrack-Listener Start status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\AutoLogger\AutoLogger-Diagtrack-Listener" `
-rname "Start" -rvalue 0

Write-Host

Write-Host "Current control set services DiagtTack Start status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Services\DiagTrack" `
-rname "Start" -rvalue 4

Write-Host

Write-Host "SQMLogger Start status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\AutoLogger\SQMLogger" `
-rname "Start" -rvalue 0

Write-Host "Dmwappushservice Start status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Services\dmwappushservice" `
-rname "Start" -rvalue 4

Write-Host

Write-Host "AllowLinguisticDataCollection status:" -ForegroundColor Blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\TextInput" `
-rname "AllowLinguisticDataCollection" -rvalue 0

Write-Host

#Tasks

Write-Host "GatherNetworkInfo status:" -ForegroundColor blue
Task-Disabling -tskname "GatherNetworkInfo" -tskpath "\Microsoft\Windows\NetTrace\"

Write-Host

Write-Host "Sqm-Tasks status:" -ForegroundColor blue
Task-Disabling -tskname "Sqm-Tasks" -tskpath "\Microsoft\Windows\PI\"

Write-Host

Write-Host "QueueReporting status:" -ForegroundColor blue
Task-Disabling -tskname "QueueReporting" -tskpath "\Microsoft\Windows\Windows Error Reporting\"

Write-Host

Write-Host "Proxy status:" -ForegroundColor blue
Task-Disabling -tskname "Proxy" -tskpath "\Microsoft\Windows\Autochk\"

Write-Host

Write-Host "BthSQM status:" -ForegroundColor blue
Task-Disabling -tskname "BthSQM" -tskpath "\Microsoft\Windows\Bluetooth\"

Write-Host

Write-Host "AitAgent status:" -ForegroundColor blue
Task-Disabling -tskname "AitAgent" -tskpath "\Microsoft\Windows\Application Experience\"

Write-Host

Write-Host "Microsoft Compatibility Appraiser status:" -ForegroundColor blue
Task-Disabling -tskname "Microsoft Compatibility Appraiser" -tskpath "\Microsoft\Windows\Application Experience\"

Write-Host
Write-Host
Write-Host

# Microsoft application experience block
$BLOCKMICROAE = @"
////////////////////////////////////////
///MICROSOFT APPLICATION EXPERIENCE ///
//////////////////////////////////////
"@

Write-Host $BLOCKMICROAE -ForegroundColor blue

Write-Host "Microsoft Compatibility Appraiser task status:" -ForegroundColor blue
Task-Disabling -tskname "Microsoft Compatibility Appraiser" -tskpath "\Microsoft\Windows\Application Experience\"

Write-Host

Write-Host "Program data updater task status:" -ForegroundColor blue
Task-Disabling -tskname "ProgramDataUpdater" -tskpath "\Microsoft\Windows\Application Experience\"

Write-Host

Write-Host "StartupAppTask status:" -ForegroundColor blue
Task-Disabling -tskname "StartupAppTask" -tskpath "\Microsoft\Windows\Application Experience\"

Write-Host
Write-Host
Write-Host

# Windows customer experience improvement program CEIP block
$BLOCKCEIP = @"
//////////////////////////////////////////////////////////////
///WINDOWS CUSTOMER EXPERIENCE IMPROVEMENT PROGRAM (CEIP) ///
////////////////////////////////////////////////////////////
"@

Write-Host $BLOCKCEIP -ForegroundColor blue

Write-Host "Policies CEIPEnable status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\SQMClient\Windows" `
-rname "CEIPEnable" -rvalue 0

Write-Host

Write-Host "Software CEIPEnable status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\SQMClient\Windows" `
-rname "CEIPEnable" -rvalue 0

Write-Host

# CEIP related scheduled tasks
Write-Host "Consolidator task" -ForegroundColor blue
Task-Disabling -tskname "Consolidator" -tskpath "\Microsoft\Windows\Customer Experience Improvement Program\"

Write-Host

Write-Host "USB customer improvement program task" -ForegroundColor blue
Task-Disabling -tskname "UsbCeip" -tskpath "\Microsoft\Windows\Customer Experience Improvement Program\"

Write-Host

Write-Host "Kernel CEIP" -ForegroundColor blue #Proabbly obsolete
Task-Disabling -tskname "KernelCeipTask" -tskpath "\Microsoft\Windows\Customer Experience Improvement Program\"

Write-Host

Write-Host "Uploader" -ForegroundColor blue #Proabbly obsolete
Task-Disabling -tskname "Uploader" -tskpath "\Microsoft\Windows\Customer Experience Improvement Program\"

Write-Host

Write-Host "HypervisorFlightingTask" -ForegroundColor blue #Proabbly obsolete
Task-Disabling -tskname "HypervisorFlightingTask" -tskpath "\Microsoft\Windows\Customer Experience Improvement Program\"

Write-Host

Write-Host "SetupSQMTask" -ForegroundColor blue #Proabbly obsolete
Task-Disabling -tskname "SetupSQMTask" -tskpath "\Microsoft\Windows\Customer Experience Improvement Program\"

Write-Host
Write-Host
Write-Host

# Windows Bing search and Cortana Consent block
$BLOCKBSCC = @"
//////////////////////////////////////////
///WINDOWS SEARCH AND CORTANA CONSENT ///
////////////////////////////////////////
"@

Write-Host $BLOCKBSCC -ForegroundColor blue

Write-Host "BingSearchEnabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" `
-rname "BingSearchEnabled" -rvalue 0

Write-Host

Write-Host "CortanaConsent status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" `
-rname "CortanaConsent" -rvalue 0

Write-Host

Write-Host "ConnectedSearchUseWeb status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" `
-rname "ConnectedSearchUseWeb" -rvalue 0

Write-Host

Write-Host "DisableSearchBoxSuggestions status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\Windows\Explorer" `
-rname "DisableSearchBoxSuggestions" -rvalue 1

Write-Host

Write-Host "AllowCloudSearch status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "AllowCloudSearch" -rvalue 0

Write-Host

Write-Host "AllowSearchToUseLocation status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "AllowSearchToUseLocation" -rvalue 0

Write-Host

Write-Host "AllowSearchToUseLocation status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "AllowSearchToUseLocation" -rvalue 0

Write-Host

Write-Host "DisableRemovableDriveIndexing status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "DisableRemovableDriveIndexing" -rvalue 1

Write-Host

Write-Host "ConnectedSearchUseWeb status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "ConnectedSearchUseWeb" -rvalue 0

Write-Host
Write-Host
Write-Host



# Cortana block
$BLOCKBLOAT = @"
///////////////////////////
///BLOATWARE UNINSTALL ///
/////////////////////////
"@

Write-Host $BLOCKBLOAT -ForegroundColor blue

# Import Appx module
Import-Module Appx -UseWindowsPowerShell
Write-Host "Windows PowerShell compatibility session started" -ForegroundColor Yellow

# Apps list
$BloatApps = @(
	[PSCustomObject]@{CustomName = "Cortana"; PackgName = "Microsoft.549981C3F5F10"}
	[PSCustomObject]@{CustomName = "3D Viewer"; PackgName = "Microsoft.3DViewer"}
	[PSCustomObject]@{CustomName = "Groove"; PackgName = "Microsoft.ZuneMusic"}
	[PSCustomObject]@{CustomName = "Films & TV"; PackgName = "Microsoft.ZuneVideo"}
	[PSCustomObject]@{CustomName = "Weather"; PackgName = "Microsoft.BingWeather"}
	[PSCustomObject]@{CustomName = "Bing News"; PackgName = "Microsoft.BingNews"}
	[PSCustomObject]@{CustomName = "Maps"; PackgName = "Microsoft.WindowsMaps"}
	[PSCustomObject]@{CustomName = "People"; PackgName = "Microsoft.People"}
	[PSCustomObject]@{CustomName = "Skype"; PackgName = "Microsoft.SkypeApp"}
	[PSCustomObject]@{CustomName = "Phone"; PackgName = "Microsoft.YourPhone"}
	[PSCustomObject]@{CustomName = "Copilot"; PackgName = "Microsoft.Copilot"}
	[PSCustomObject]@{CustomName = "New Outlook"; PackgName = "Microsoft.OutlookForWindows"}
	[PSCustomObject]@{CustomName = "Mail & Calendar"; PackgName = "microsoft.windowscommunicationsapps"}
	[PSCustomObject]@{CustomName = "OneNote"; PackgName = "Microsoft.Office.OneNote"}
)

# Loop start
ForEach ($BloatApp in $BloatApps) {
	# Check if app is present
	$BlotAppStat = Get-AppxPackage -AllUsers -Name $BloatApp.PackgName

	if (-not($BloatAppStat)) {
		Write-Host "$($BloatApp.CustomName) already uinstalled" -ForegroundColor Green
	}

	# Prompt to uninstall app
	else {
		Write-Host "$($BloatApp.CustomName) is installed" -ForegroundColor Magenta
		$bloatappuninstall = Read-Host "Would you like to uninstall $($BloatApp.CustomName)? (Y/N)"
		
		if ($bloatappuninstall -match "^[Yy]$") {
			Get-AppxProvisionedPackage -Online | Where-Object DisplayName -eq `
			$BloatApp.PackgName | Remove-AppxProvisionedPackage -Online
			Get-AppxPackage -AllUsers -Name $BloatApp.PackgName | Remove-AppxPackage -AllUsers
		
			Write-Host "$($BloatApp.CustomName) successfully uninstalled" -ForegroundColor Green
		}
		
		else {
			Write-Host "$($BloatApp.CustomName) was not removed" -ForegroundColor Magenta
		}
	}
}
# Done

# Removing Windows PowerShell compatibility session
Remove-PSSession -Name WinPSCompatSession
Write-Host "Removed Windows PowerShell compatibility session" -ForegroundColor Yellow

Write-Host

# Cortana registry tweaks

Write-Host "AllowCortana status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "AllowCortana" -rvalue 0

Write-Host

Write-Host "ShowCortanaButton status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
-rname "ShowCortanaButton" -rvalue 0

Write-Host

Write-Host "AllowCortanaAboveLock status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:SOFTWARE\Policies\Microsoft\Windows\Windows Search" `
-rname "AllowCortanaAboveLock" -rvalue 0

Write-Host

# OneDrive Uninstall

# Check for the OneDrive process
$OneDProcess = Get-Process -Name "OneDrive" -ErrorAction SilentlyContinue

if ($OneDProcess) {
	Write-Host "The OneDrive process is currently running... Trying to stop it..." -ForegroundColor Magenta
	Stop-Process -Name "OneDrive" -Force
	Start-Sleep -Seconds 6
    Write-Host "OneDrive process terminated" -ForegroundColor Green
}

# OS architecture check
$OSArch = (Get-WmiObject Win32_OperatingSystem).OSArchitecture
# OD Uninstall path
$ODUninstaller = "$env:SystemRoot\System32\OneDriveSetup.exe"
# 64 bit check
if ($OSArch -match "64") {
    $ODUninstaller = "$env:SystemRoot\SysWOW64\OneDriveSetup.exe"
}

#Uninstall
Write-Host
if (Test-Path $ODUninstaller) {
    $UninstPrompt = Read-Host "Would you like to uninstall OneDrive? Warning: Files and folders will be deleted (Y/N)"
    
    if ($UninstPrompt -match "^[Yy]$"){
		Write-Host
		Write-Host "OneDrive will be uninstalled. Please wait..." -ForegroundColor yellow
		Start-Process $ODUninstaller -ArgumentList "/uninstall /passive" -Wait
		Write-Host
		Write-Host "OneDrive was uninstalled" -ForegroundColor green
		Write-Host
		Write-Host "Cleaning leftovers..." -ForegroundColor yellow
		
		# Auto-start entry removal
		$AutStartKey = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Run"
		if (Get-ItemProperty -Path $AutStartKey -Name "OneDrive" -ErrorAction SilentlyContinue) {
			Remove-ItemProperty -Path $AutStartKey -Name "OneDrive"
		}
		
		else {
			Write-Host
			Write-Host "Autostart registry key not present" -ForegroundColor green
		}
	
		# Local config folders removal
		Write-Host
		Write-Host "Removing local configuration folders..." -ForegroundColor yellow
		$ODFolders = @(
			"$env:LocalAppData\Microsoft\OneDrive",
			"$env:ProgramData\Microsoft\OneDrive",
			"$env:UserProfile\OneDrive"
		)
		foreach ($ODFolder in $ODFolders) {
			if (Test-Path $ODFolder) {
				Remove-Item -Path $ODFolder -Recurse -Force
			}
		}
	}


	
	else {
		Write-Host
		Write-Host "No changes were made." -ForegroundColor magenta
	}
}

else {
	Write-Host
	Write-Host "OneDrive uninstaller not present" -ForegroundColor green
}

Write-Host
Write-Host "System.IsPinnedToNameSpaceTree status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Classes\CLSID\{018D5C66-4533-4307-9B53-224DE2ED1FE6}" `
-rname "System.IsPinnedToNameSpaceTree" -rvalue 0

Write-Host
Write-Host "DisableFileSyncNGSC status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\OneDrive" `
-rname "DisableFileSyncNGSC" -rvalue 1

Write-Host
Write-Host
Write-Host

# App install restrictions block
$BLOCKAIR = @"
////////////////////////////////
///APP INSTALL RESTRICTIONS ///
//////////////////////////////
"@

Write-Host $BLOCKAIR -ForegroundColor blue

Write-Host "DisallowAppInstall status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer" `
-rname "DisallowAppInstall" -rvalue 0

Write-Host
Write-Host
Write-Host

# Windows search block
$BLOCKWS = @"
////////////////////////////////
///WINDOWS SEARCH (INDEXING)///
//////////////////////////////
"@

Write-Host $BLOCKWS -ForegroundColor blue

Write-Host "DisableWebSearch status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search\" `
-rname "DisableWebSearch" -rvalue 1

Write-Host

Write-Host "DisableIndexing status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search\" `
-rname "DisableIndexing" -rvalue 1

Write-Host

Nuke-Serv -ServName "WSearch"

# Updated status report
Write-Host
Write-Host
Write-Host "Updated services status:" -ForegroundColor Blue

Get-ServStat -ServName "WSearch"

Write-Host
Write-Host
Write-Host

# Tips, sugestions and ads block
$BLOCKTSA = @"
///////////////////////////////////////////////////
///TIPS, SUGESTIONS, ADS AND PREINSTALLED APPS////
/////////////////////////////////////////////////
"@

Write-Host $BLOCKTSA -ForegroundColor blue

Write-Host "SilentInstalledAppsEnabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "SilentInstalledAppsEnabled" -rvalue 0

Write-Host

Write-Host "SubscribedContent-338389Enabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "SubscribedContent-338389Enabled" -rvalue 0

Write-Host

Write-Host "SystemPaneSuggestionsEnabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "SystemPaneSuggestionsEnabled" -rvalue 0

Write-Host

Write-Host "PreInstalledAppsEnabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "PreInstalledAppsEnabled" -rvalue 0

Write-Host

Write-Host "OemPreInstalledAppsEnabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "OemPreInstalledAppsEnabled" -rvalue 0

Write-Host

Write-Host "ContentDeliveryAllowed staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "ContentDeliveryAllowed" -rvalue 0

Write-Host

Write-Host "FeatureManagementEnabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "FeatureManagementEnabled" -rvalue 0

Write-Host

Write-Host "SoftLandingEnabled staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" `
-rname "SoftLandingEnabled" -rvalue 0

Write-Host

Write-Host "ShowSyncProviderNotifications staus:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
-rname "ShowSyncProviderNotifications" -rvalue 0

Write-Host
Write-Host
Write-Host

# Parental control block
$BLOCKPC = @"
///////////////////////
///PARENTAL CONTROL///
/////////////////////
"@

Write-Host $BLOCKPC -ForegroundColor blue

Write-Host "FamilySafetyUpload status:" -ForegroundColor blue
Task-Disabling -tskname "FamilySafetyUpload" -tskpath "\Microsoft\Windows\Shell\"

Write-Host

Write-Host "FamilySafetyMonitor status:" -ForegroundColor blue
Task-Disabling -tskname "FamilySafetyMonitor" -tskpath "\Microsoft\Windows\Shell\"

Write-Host

Write-Host "FamilySafetyMonitorToastTask status:" -ForegroundColor blue
Task-Disabling -tskname "FamilySafetyMonitorToastTask" -tskpath "\Microsoft\Windows\Shell\"

Write-Host

Write-Host "FamilySafetyRefreshTask status:" -ForegroundColor blue
Task-Disabling -tskname "FamilySafetyRefreshTask" -tskpath "\Microsoft\Windows\Shell\"

Write-Host

Write-Host "FamilySafetyRefresh status:" -ForegroundColor blue
Task-Disabling -tskname "FamilySafetyRefresh" -tskpath "\Microsoft\Windows\Shell\"

Write-Host
Write-Host
Write-Host

# Miscellaneous privacy tweaks block
$BLOCKWER = @"
//////////////////////////////
///WINDOWS ERROR REPORTING///
////////////////////////////
"@

Write-Host $BLOCKWER -ForegroundColor blue

Write-Host

Write-Host "The registry modifications executed in this section will disable Windows error reporting from being sent to Microsoft." -ForegroundColor blue
Write-Host "Logs for error reporting will still be generated locally." -ForegroundColor blue
Write-Host "But the data contained in the local logs might be limited because of the following changes." -ForegroundColor blue
Write-Host "If you would happen to need detailed error logging, try undoing the modifications in this section." -ForegroundColor blue

Write-Host

Write-Host "Disabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" `
-rname "Disabled" -rvalue 1

Write-Host

Write-Host "Consent status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" `
-rname "Consent" -rvalue 0

Write-Host

Write-Host "DontSendAdditionalData status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Error Reporting" `
-rname "DontSendAdditionalData" -rvalue 0

Write-Host

Write-Host "ShowUI status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\PCHealth\ErrorReporting" `
-rname "ShowUI" -rvalue 1

Write-Host

Write-Host "Disabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" `
-rname "Disabled" -rvalue 1

Write-Host

Write-Host "DontSendAdditionalData status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting" `
-rname "DontSendAdditionalData" -rvalue 1

Write-Host

Write-Host "DefaultConsent status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\Consent" `
-rname "DefaultConsent" -rvalue 1

Write-Host

Write-Host "NewUserDefaultConsent status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\Windows Error Reporting\Consent" `
-rname "NewUserDefaultConsent" -rvalue 1

Write-Host
Write-Host
Write-Host

# Windows activity feed
$BLOCKWAF = @"
////////////////////////////
///WINDOWS ACTIVITY FEED///
//////////////////////////
"@

Write-Host $BLOCKWAF -ForegroundColor blue

# Registry keys

Write-Host "EnableFeeds status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Feeds" `
-rname "EnableFeeds" -rvalue 0

Write-Host

Write-Host "Value status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\PolicyManager\default\NewsAndInterests\AllowNewsAndInterests" `
-rname "Value" -rvalue 0

Write-Host

Write-Host "ShellFeedsTaskbarViewMode status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Feeds" `
-rname "ShellFeedsTaskbarViewMode" -rvalue 0

Write-Host
Write-Host
Write-Host

# Windows autologger
$BLOCKAL = @"
/////////////////
///AUTOLOGGER///
///////////////
"@

Write-Host $BLOCKAL -ForegroundColor blue

# Registry keys

Write-Host "Microsoft-Windows-AssignedAccess-Trace Start status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\Microsoft-Windows-AssignedAccess-Trace" `
-rname "Start" -rvalue 0

Write-Host

Write-Host "SetupPlatformTel Start status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SYSTEM\CurrentControlSet\Control\WMI\Autologger\SetupPlatformTel" `
-rname "Start" -rvalue 0

Write-Host
Write-Host
Write-Host

# Microsoft Edge
$BLOCKME = @"
/////////////////////
///MICROSOFT EDGE///
///////////////////
"@

Write-Host $BLOCKME -ForegroundColor blue

# Registry keys

Write-Host "StartupBoostEnabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Edge" `
-rname "StartupBoostEnabled" -rvalue 0

Write-Host

Write-Host "BackgroundModeEnabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Edge" `
-rname "BackgroundModeEnabled" -rvalue 0

Write-Host
Write-Host
Write-Host

# Copilot
$BLOCKCOP = @"
//////////////
///COPILOT///
////////////
"@

Write-Host $BLOCKCOP -ForegroundColor blue

# Registry keys

Write-Host "HKLM TurnOffWindowsCopilot status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\Software\Policies\Microsoft\Windows\WindowsCopilot" `
-rname "TurnOffWindowsCopilot" -rvalue 1

Write-Host

Write-Host "HKCU TurnOffWindowsCopilot status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Policies\Microsoft\Windows\WindowsCopilot" `
-rname "TurnOffWindowsCopilot" -rvalue 1

Write-Host

Write-Host "ShowCopilotButton status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" `
-rname "ShowCopilotButton" -rvalue 0

Write-Host
Write-Host
Write-Host

# Miscellaneous privacy tweaks block
$BLOCKMISC = @"
////////////////////////////////////////////////
///MISCELLANEOUS PRIVACY / DEBLOATING TWEAKS///
//////////////////////////////////////////////
"@

Write-Host $BLOCKMISC -ForegroundColor blue

# Registry keys

Write-Host "AcceptedPrivacyPolicy status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Microsoft\Personalization\Settings" `
-rname "AcceptedPrivacyPolicy" -rvalue 0

Write-Host

Write-Host "DisableWindowsConsumerFeatures status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" `
-rname "DisableWindowsConsumerFeatures" -rvalue 1

Write-Host

Write-Host "DisableWindowsSpotlightFeatures status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" `
-rname "DisableWindowsSpotlightFeatures" -rvalue 1

Write-Host

Write-Host "HKML DisableThirdPartySuggestions status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" `
-rname "DisableThirdPartySuggestions" -rvalue 1

Write-Host

Write-Host "HKCU DisableThirdPartySuggestions status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" `
-rname "DisableThirdPartySuggestions" -rvalue 1

Write-Host

Write-Host "AllowSuggestedAppsInWindowsInkWorkspace status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\Software\Policies\Microsoft\WindowsInkWorkspace" `
-rname "AllowSuggestedAppsInWindowsInkWorkspace" -rvalue 1

Write-Host

Write-Host "Trick Windows into thinking telemetry data has been already uploaded" -ForegroundColor blue
Write-Host "In order to prevent future telemetry uploads" -ForegroundColor blue
Write-Host "HaveUploadedForTarget status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Appraiser" `
-rname "HaveUploadedForTarget" -rvalue 1

Write-Host

Write-Host "GameDVR_Enabled status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\System\GameConfigStore" `
-rname "GameDVR_Enabled" -rvalue 0

Write-Host

Write-Host "AllowGameDVR status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\Windows\GameDVR\" `
-rname "AllowGameDVR" -rvalue 0

Write-Host

Write-Host "DontReportInfectionInformation status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\MRT" `
-rname "DontReportInfectionInformation" -rvalue 1

Write-Host

Write-Host "ModelDownloadAllowed status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Speech_OneCore\Preferences" `
-rname "ModelDownloadAllowed" -rvalue 0

Write-Host

Write-Host "AutoDownload status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Policies\Microsoft\WindowsStore" `
-rname "AutoDownload" -rvalue 2

Write-Host

Write-Host "AutoDownload status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsStore\WindowsUpdate" `
-rname "AutoDownload" -rvalue 2

Write-Host

Write-Host "SubmitSamplesConsent status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\Software\Policies\Microsoft\Windows Defender\Spynet\" `
-rname "SubmitSamplesConsent" -rvalue 0

Write-Host

Write-Host "DisableOneSettingsDownloads status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKLM:\Software\Policies\Microsoft\Windows\DataCollection" `
-rname "DisableOneSettingsDownloads" -rvalue 1

Write-Host

Write-Host "DisableOneSettingsDownloads status:" -ForegroundColor blue
Edit-RegxDW -rpath "HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" `
-rname "HideSCAMeetNow" -rvalue 1

# Scheduled tasks

Write-Host

Write-Host "MapsToastTask status:" -ForegroundColor blue

Task-Disabling -tskname "MapsToastTask" -tskpath "\Microsoft\Windows\Maps\"

Write-Host

Write-Host "MapsUpdateTask status:" -ForegroundColor blue

Task-Disabling -tskname "MapsUpdateTask" -tskpath "\Microsoft\Windows\Maps\"

Write-Host

Write-Host "MapsUpdateTask status:" -ForegroundColor blue

Task-Disabling -tskname "MapsUpdateTask" -tskpath "\Microsoft\Windows\Maps\"

Write-Host

Write-Host "SpeechModelDownloadTask status:" -ForegroundColor blue

Task-Disabling -tskname "SpeechModelDownloadTask" -tskpath "\Microsoft\Windows\Speech\"

Write-Host

Write-Host "RefreshCache status:" -ForegroundColor blue
Task-Disabling -tskname "RefreshCache" -tskpath "\Microsoft\Windows\Flighting\OneSettings\"

Write-Host

Write-Host "LoginCheck status:" -ForegroundColor blue
Task-Disabling -tskname "LoginCheck" -tskpath "\Microsoft\Windows\PushToInstall\"

Write-Host

Write-Host "Registration status:" -ForegroundColor blue
Task-Disabling -tskname "Registration" -tskpath "\Microsoft\Windows\PushToInstall\"

# Services

Write-Host

Nuke-Serv -ServName "RemoteRegistry"

Nuke-Serv -ServName "WbioSrvc"


# End of script

# Restart promt
Write-Host
Write-Host
Write-Host
Write-Host "Done..." -ForegroundColor Green
Write-Host
Write-Host "If you made changes, it's recommended to restart your system" -ForegroundColor yellow

$restartresp = Read-Host "Would you like to restart now? (Y/N)"
if ($restartresp -match "^[Yy]$") {
	Write-Host
	Write-Host "Please save changes made to any file and close running applications before continuing..." -ForegroundColor yellow
	Write-Host
	Write-Host "Press any key to restart your system now" -ForegroundColor Black -BackgroundColor Yellow
	$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
	Write-Host
	Restart-Computer -Force
}

else {
	Write-Host
	Write-Host "You can exit now" -ForegroundColor Green
}
