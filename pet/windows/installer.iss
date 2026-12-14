#ifndef APP_VERSION
#define APP_VERSION "0.1.0-preview"
#endif
[Setup]
AppId=AIVEXUS.Pet
AppName=AIVEXUS Pet
AppVersion={#APP_VERSION}
DefaultDirName={localappdata}\Programs\AIVEXUS Pet
DefaultGroupName=AIVEXUS Pet
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=AIVEXUS-Pet-Windows-Setup
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\aivexus_pet.exe
CloseApplications=yes
[Files]
Source: "..\..\generated\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
[Icons]
Name: "{group}\AIVEXUS Pet"; Filename: "{app}\aivexus_pet.exe"
Name: "{autodesktop}\AIVEXUS Pet"; Filename: "{app}\aivexus_pet.exe"; Tasks: desktopicon
[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked
[Run]
Filename: "{app}\aivexus_pet.exe"; Description: "Launch AIVEXUS Pet"; Flags: nowait postinstall skipifsilent
