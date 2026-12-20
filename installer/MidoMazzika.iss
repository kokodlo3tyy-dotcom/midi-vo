; installer/MidoMazzika.iss
#define AppVer "0.1.0"

[Setup]
AppName=Mido Mazzika
AppVersion={#AppVer}
AppPublisher=Mido Mazzika
DefaultDirName={autopf}\Mido Mazzika
DefaultGroupName=Mido Mazzika
OutputDir=..\dist
OutputBaseFilename=MidoMazzika_Setup
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=admin
Compression=lzma2
SolidCompression=yes
UninstallDisplayIcon={app}\Mido Mazzika.exe

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; Flags: unchecked

[Files]
Source: "..\build\MidoMazzika_artefacts\Release\Standalone\Mido Mazzika.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\MidoMazzika_artefacts\Release\VST3\Mido Mazzika.vst3\*"; DestDir: "{commoncf64}\VST3\Mido Mazzika.vst3"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Mido Mazzika"; Filename: "{app}\Mido Mazzika.exe"
Name: "{group}\Uninstall Mido Mazzika"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Mido Mazzika"; Filename: "{app}\Mido Mazzika.exe"; Tasks: desktopicon
