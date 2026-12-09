; SecureAppLocker installer (zh-CN community fork)
; Built by .github/workflows/build.yml with:
;   ISCC.exe installer\SecureAppLocker.iss /DPublishDir=<abs>\publish /DRepoDir=<abs> /DAppVersion=<x.y.z>

#ifndef AppVersion
#define AppVersion "1.2.0"
#endif
#ifndef PublishDir
#define PublishDir "..\publish"
#endif
#ifndef RepoDir
#define RepoDir ".."
#endif

[Setup]
AppId={{05991AC5-E6F4-4F4A-8066-1A794C5111D3}
AppName=SecureAppLocker
AppVersion={#AppVersion}
AppPublisher=SecureAppLocker
AppPublisherURL=https://github.com/osmanonurkoc/SecureAppLocker
AppSupportURL=https://github.com/Booting-O/SecureAppLocker/issues
DefaultDirName={autopf}\SecureAppLocker
DefaultGroupName=SecureAppLocker
UninstallDisplayName=SecureAppLocker
UninstallDisplayIcon={app}\Manager\SecureAppLocker.Manager.exe
SetupIconFile={#RepoDir}\SecureAppLocker.Manager\icon.ico
OutputDir={#RepoDir}
OutputBaseFilename=SecureAppLocker_Setup
Compression=lzma2/ultra64
SolidCompression=yes
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0.17763
PrivilegesRequired=admin
WizardStyle=modern

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"
Name: "chinesesimplified"; MessagesFile: "compiler:Languages\ChineseSimplified.isl"

[CustomMessages]
PwdFormTitle=SecureAppLocker Setup
PwdIntro=To prevent unauthorized removal, please set an uninstall password. You will need this password to uninstall SecureAppLocker. Keep it safe.
PwdLabel=Uninstall password:
PwdConfirmLabel=Confirm password:
PwdEmpty=The password cannot be empty.
PwdMismatch=The two passwords do not match.
UninstallPwdPrompt=SecureAppLocker is protected by an uninstall password.%n%nEnter the password to continue:
UninstallPwdWrong=Incorrect password. Uninstallation cancelled.
RemoveDataPrompt=Do you also want to delete the settings, logs and configuration stored in %ProgramData%\SecureAppLocker?
LaunchManager=Launch SecureAppLocker Manager

chinesesimplified.PwdFormTitle=SecureAppLocker 安装向导
chinesesimplified.PwdIntro=为防止未经授权的卸载，请设置一个卸载密码。卸载 SecureAppLocker 时需要输入该密码，请妥善保管。
chinesesimplified.PwdLabel=卸载密码：
chinesesimplified.PwdConfirmLabel=确认密码：
chinesesimplified.PwdEmpty=密码不能为空。
chinesesimplified.PwdMismatch=两次输入的密码不一致。
chinesesimplified.UninstallPwdPrompt=SecureAppLocker 受卸载密码保护。%n%n请输入卸载密码以继续：
chinesesimplified.UninstallPwdWrong=密码错误，已取消卸载。
chinesesimplified.RemoveDataPrompt=是否同时删除保存在 %ProgramData%\SecureAppLocker 中的设置、日志与配置？
chinesesimplified.LaunchManager=启动 SecureAppLocker 管理器

[Files]
Source: "{#PublishDir}\Service\*"; DestDir: "{app}\Service"; Excludes: "*.pdb"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#PublishDir}\Manager\*"; DestDir: "{app}\Manager"; Excludes: "*.pdb"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#PublishDir}\UI\*"; DestDir: "{app}\UI"; Excludes: "*.pdb"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\SecureAppLocker Manager"; Filename: "{app}\Manager\SecureAppLocker.Manager.exe"; WorkingDir: "{app}\Manager"
Name: "{group}\Uninstall SecureAppLocker"; Filename: "{uninstallexe}"

[Registry]
Root: HKLM64; Subkey: "SOFTWARE\Microsoft\Windows\CurrentVersion\Run"; ValueType: string; ValueName: "SecureAppLocker"; ValueData: """{app}\UI\SecureAppLocker.UI.exe"""; Flags: uninsdeletevalue

[Run]
Filename: "{sys}\sc.exe"; Parameters: "create SecureAppLockerService binPath= ""{app}\Service\SecureAppLocker.Service.exe"" start= auto DisplayName= ""SecureAppLocker"""; Flags: runhidden
Filename: "{sys}\sc.exe"; Parameters: "description SecureAppLockerService ""SecureAppLocker background watchdog service"""; Flags: runhidden
Filename: "{sys}\net.exe"; Parameters: "start SecureAppLockerService"; Flags: runhidden
Filename: "{app}\UI\SecureAppLocker.UI.exe"; Flags: runasoriginaluser nowait
Filename: "{app}\Manager\SecureAppLocker.Manager.exe"; Description: "{cm:LaunchManager}"; Flags: postinstall shellexec nowait unchecked

[UninstallRun]
Filename: "{sys}\taskkill.exe"; Parameters: "/f /im SecureAppLocker.UI.exe"; Flags: runhidden
Filename: "{sys}\taskkill.exe"; Parameters: "/f /im SecureAppLocker.Manager.exe"; Flags: runhidden
Filename: "{sys}\net.exe"; Parameters: "stop SecureAppLockerService"; Flags: runhidden
Filename: "{sys}\sc.exe"; Parameters: "delete SecureAppLockerService"; Flags: runhidden

[Code]
var
  UninstallPwdHash: String;

procedure TeardownForUpgrade();
var
  RC: Integer;
begin
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/f /im SecureAppLocker.UI.exe', '', SW_HIDE, ewWaitUntilTerminated, RC);
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/f /im SecureAppLocker.Manager.exe', '', SW_HIDE, ewWaitUntilTerminated, RC);
  Exec(ExpandConstant('{sys}\net.exe'), 'stop SecureAppLockerService', '', SW_HIDE, ewWaitUntilTerminated, RC);
  Exec(ExpandConstant('{sys}\sc.exe'), 'delete SecureAppLockerService', '', SW_HIDE, ewWaitUntilTerminated, RC);
end;

function PromptPassword(const Confirm: Boolean; var Password, PasswordConfirm: String): Boolean;
var
  Form: TSetupForm;
  IntroText, Label1, Label2: TNewStaticText;
  Edit1, Edit2: TPasswordEdit;
  OkButton, CancelButton: TNewButton;
  W: Integer;
begin
  Result := False;
  Password := '';
  PasswordConfirm := '';

  Form := CreateCustomForm(ScaleX(360), ScaleY(214), False, True);
  try
    Form.Caption := CustomMessage('PwdFormTitle');
    Form.BorderIcons := [biSystemMenu];
    Form.BorderStyle := bsDialog;

    IntroText := TNewStaticText.Create(Form);
    IntroText.Parent := Form;
    IntroText.Left := ScaleX(12);
    IntroText.Top := ScaleY(10);
    IntroText.Width := Form.ClientWidth - ScaleX(24);
    IntroText.AutoSize := False;
    IntroText.WordWrap := True;
    IntroText.Height := ScaleY(50);
    IntroText.Caption := CustomMessage('PwdIntro');

    Label1 := TNewStaticText.Create(Form);
    Label1.Parent := Form;
    Label1.Left := ScaleX(12);
    Label1.Top := ScaleY(66);
    Label1.Caption := CustomMessage('PwdLabel');

    Edit1 := TPasswordEdit.Create(Form);
    Edit1.Parent := Form;
    Edit1.Left := ScaleX(12);
    Edit1.Top := ScaleY(84);
    Edit1.Width := Form.ClientWidth - ScaleX(24);
    Edit1.Height := ScaleY(21);

    Label2 := TNewStaticText.Create(Form);
    Label2.Parent := Form;
    Label2.Left := ScaleX(12);
    Label2.Top := ScaleY(114);
    Label2.Caption := CustomMessage('PwdConfirmLabel');

    Edit2 := TPasswordEdit.Create(Form);
    Edit2.Parent := Form;
    Edit2.Left := ScaleX(12);
    Edit2.Top := ScaleY(132);
    Edit2.Width := Form.ClientWidth - ScaleX(24);
    Edit2.Height := ScaleY(21);

    OkButton := TNewButton.Create(Form);
    OkButton.Parent := Form;
    OkButton.Caption := SetupMessage(msgButtonOK);
    OkButton.Left := Form.ClientWidth - ScaleX(75 + 6 + 75 + 10);
    OkButton.Top := Form.ClientHeight - ScaleY(23 + 10);
    OkButton.Height := ScaleY(23);
    OkButton.ModalResult := mrOk;
    OkButton.Default := True;

    CancelButton := TNewButton.Create(Form);
    CancelButton.Parent := Form;
    CancelButton.Caption := SetupMessage(msgButtonCancel);
    CancelButton.Left := Form.ClientWidth - ScaleX(75 + 10);
    CancelButton.Top := Form.ClientHeight - ScaleY(23 + 10);
    CancelButton.Height := ScaleY(23);
    CancelButton.ModalResult := mrCancel;
    CancelButton.Cancel := True;

    W := Form.CalculateButtonWidth([OkButton.Caption, CancelButton.Caption]);
    OkButton.Width := W;
    CancelButton.Width := W;
    CancelButton.Left := Form.ClientWidth - ScaleX(10) - W;
    OkButton.Left := CancelButton.Left - ScaleX(6) - W;

    if not Confirm then
    begin
      Label2.Visible := False;
      Edit2.Visible := False;
    end;

    Form.ActiveControl := Edit1;
    if Form.ShowModal() = mrOk then
    begin
      Password := Edit1.Text;
      PasswordConfirm := Edit2.Text;
      Result := True;
    end;
  finally
    Form.Free();
  end;
end;

function AskUninstallPasswordForSetup(): Boolean;
var
  Pwd, Pwd2: String;
begin
  Result := False;
  while True do
  begin
    if not PromptPassword(True, Pwd, Pwd2) then
      Exit;
    if Pwd = '' then
    begin
      MsgBox(CustomMessage('PwdEmpty'), mbError, MB_OK);
      Continue;
    end;
    if Pwd <> Pwd2 then
    begin
      MsgBox(CustomMessage('PwdMismatch'), mbError, MB_OK);
      Continue;
    end;
    UninstallPwdHash := GetSHA1OfUnicodeString(Pwd);
    Result := True;
    Exit;
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = wpWelcome then
  begin
    if WizardSilent() then
      Exit;
    if (UninstallPwdHash = '') and (not AskUninstallPasswordForSetup()) then
      Result := False;
  end;
end;

function PrepareToInstall(var NeedsRestart: Boolean): String;
begin
  Result := '';
  TeardownForUpgrade();
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssPostInstall then
  begin
    if UninstallPwdHash <> '' then
      RegWriteStringValue(HKLM64, 'SOFTWARE\SecureAppLocker', 'UninstallPasswordHash', UninstallPwdHash);
  end;
end;

function InitializeUninstall(): Boolean;
var
  Stored, Pwd, Pwd2: String;
begin
  Result := True;
  if RegQueryStringValue(HKLM64, 'SOFTWARE\SecureAppLocker', 'UninstallPasswordHash', Stored) and (Stored <> '') then
  begin
    while True do
    begin
      if not PromptPassword(False, Pwd, Pwd2) then
      begin
        Result := False;
        Exit;
      end;
      if GetSHA1OfUnicodeString(Pwd) = Stored then
        Exit;
      MsgBox(CustomMessage('UninstallPwdWrong'), mbError, MB_OK);
    end;
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  RC: Integer;
begin
  if CurUninstallStep = usUninstall then
  begin
    RegDeleteKeyIncludingSubkeys(HKLM64, 'SOFTWARE\SecureAppLocker');
    if MsgBox(CustomMessage('RemoveDataPrompt'), mbConfirmation, MB_YESNO) = IDYES then
      DelTree(ExpandConstant('{commonappdata}\SecureAppLocker'), True, True, True);
  end;
end;
