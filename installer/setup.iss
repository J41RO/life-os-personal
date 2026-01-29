#define AppName "Life OS Personal"
#define AppVersion "1.0.0-001"
#define AppPublisher "MeStocker"
#define AppURL "https://mestocker.com"
#define AppExeName "personal_finance.exe"

[Setup]
; NOTE: The value of AppId uniquely identifies this application. Do not use the same AppId value in installers for other applications.
; (To generate a new GUID, click Tools | Generate GUID inside the IDE.)
AppId={{D37F28B6-2C11-4712-9A47-1606828C8471}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppPublisher}
AppPublisherURL={#AppURL}
AppSupportURL={#AppURL}
AppUpdatesURL={#AppURL}
DefaultDirName={autopf}\{#AppName}
DisableProgramGroupPage=yes
; Remove the following line to run in administrative install mode (install for all users.)
PrivilegesRequired=lowest
OutputDir=Output
OutputBaseFilename=LifeOSPersonal_Setup_v{#AppVersion}
Compression=lzma
SolidCompression=yes
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "spanish"; MessagesFile: "compiler:Languages\Spanish.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; Core Application Files
; NOTE: Using Debug build due to Release build LNK1104 issue
Source: "..\build\windows\x64\runner\Debug\{#AppExeName}"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\build\windows\x64\runner\Debug\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

; Visual C++ Runtime DLLs (incluidas directamente para garantizar funcionamiento)
Source: "prerequisites\vclibs\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "prerequisites\vclibs\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "prerequisites\vclibs\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion

; SQLite DLL
Source: "prerequisites\sqlite3.dll"; DestDir: "{app}"; Flags: ignoreversion

; VC++ Redistributable installer (backup - instala si no están en el sistema)
Source: "prerequisites\vc_redist.x64.exe"; DestDir: "{tmp}"; Flags: deleteafterinstall


[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[UninstallDelete]
; Limpieza profunda (La carpeta databases se crea dentro de AppData/MeStocker/personal_finance)
Type: files; Name: "{userappdata}\MeStocker\personal_finance\databases\*.db"
Type: files; Name: "{userappdata}\MeStocker\personal_finance\databases\*.db-journal"
Type: files; Name: "{userappdata}\MeStocker\personal_finance\*.log"
; Intentar borrar carpetas vacías
Type: dirifempty; Name: "{userappdata}\MeStocker\personal_finance\databases"
Type: dirifempty; Name: "{userappdata}\MeStocker\personal_finance"
Type: dirifempty; Name: "{userappdata}\MeStocker"

[Run]
; Install VC++ Redistributable silently (solo si no está instalado)
Filename: "{tmp}\vc_redist.x64.exe"; Parameters: "/install /quiet /norestart"; StatusMsg: "Installing Visual C++ Redistributable..."; Flags: waituntilterminated skipifdoesntexist; Check: not VCRedistInstalled

; Launch App
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#StringChange(AppName, '&', '&&')}}"; Flags: nowait postinstall skipifsilent

[Code]
function VCRedistInstalled: Boolean;
var
  VCKey: String;
begin
  Result := False;
  // Check if Visual C++ 2015-2022 Redistributable x64 is installed
  VCKey := 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64';
  if RegKeyExists(HKLM, VCKey) then
    Result := True
  else if RegKeyExists(HKCU, VCKey) then
    Result := True;
end;

// ===================================
// INTELLIGENT UNINSTALLER LOGIC
// ===================================
function InitializeUninstall(): Boolean;
var
  ResultCode: Integer;
begin
  // Preguntar al usuario si quiere desinstalar
  // (Inno lo hace por defecto, pero esto es pre-hook)
  
  // Ejecutar el asistente de backup de la app
  // "--backup-emergency" activa el modo headless/dialog
  // Esperar a que termine antes de borrar nada
  if FileExists(ExpandConstant('{app}\{#AppExeName}')) then
  begin
    if MsgBox('⚠️ IMPORTANTE: ¿Deseas guardar una copia de seguridad de tu información?' + #13#10 + #13#10 +
              'Se abrirá un asistente para guardar tu base de datos en un lugar seguro (Cloud o Local).' + #13#10 +
              'Esto te permitirá RESTAURAR toda tu información cuando vuelvas a instalar la aplicación.' + #13#10 + #13#10 +
              '¿Quieres proceder con el respaldo antes de desinstalar?', mbConfirmation, MB_YESNO) = IDYES then
    begin
      Exec(ExpandConstant('{app}\{#AppExeName}'), '--backup-emergency', '', SW_SHOW, ewWaitUntilTerminated, ResultCode);
    end;
  end;
  
  Result := True;
end;
