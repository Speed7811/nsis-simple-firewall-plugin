library SimpleFC;

uses
  Winapi.Windows,
  System.SysUtils,
  NSIS in 'NSIS.pas',
  FirewallControl in 'FirewallControl.pas',
  ServiceControl in 'ServiceControl.pas',
  NetFwTypeLib_TLB in 'NetFwTypeLib_TLB.pas';

const
  PLUGIN_EXCEPTION_ERROR = 1359;
  ENTRY_NOT_FOUND_ERROR = 1168;
  WIN32_HRESULT_FACILITY_MASK = $FFFF0000;
  WIN32_HRESULT_FACILITY = $80070000;
  WIN32_HRESULT_CODE_MASK = $0000FFFF;
  MIN_PORT = 1;
  MAX_PORT = 65535;
  MIN_PROTOCOL = 0;
  MAX_PROTOCOL = 256;
  MIN_SCOPE = 0;
  MAX_SCOPE = 3;
  MIN_IP_VERSION = 0;
  MAX_IP_VERSION = 3;
  MIN_DIRECTION = 1;
  MAX_DIRECTION = 2;
  MIN_ACTION = 0;
  MAX_ACTION = 1;
  MIN_PROFILE = 1;
  MAX_PROFILE = $7FFFFFFF;
  MIN_ICMP_TYPE = 0;
  MAX_ICMP_TYPE = 255;

function BoolToStr(Value: Boolean): String;
begin
  if Value then
    result := '1'
  else
    result := '0';
end;

function HResultToErrorCode(Value: HRESULT): Integer;
begin
  if Value = S_OK then
    Result := 0
  else if Value = S_FALSE then
    Result := ENTRY_NOT_FOUND_ERROR
  else if (Cardinal(Value) and WIN32_HRESULT_FACILITY_MASK) = WIN32_HRESULT_FACILITY then
    Result := Cardinal(Value) and WIN32_HRESULT_CODE_MASK
  else
    Result := Value;
end;

function ExceptionErrorCode: Integer;
begin
  if ExceptObject is EOSError then
    Result := EOSError(ExceptObject).ErrorCode
  else if ExceptObject is EOutOfMemory then
    Result := ERROR_NOT_ENOUGH_MEMORY
  else
    Result := PLUGIN_EXCEPTION_ERROR;
end;

function ParseBool(const Value: String; var Flag: Boolean): Boolean;
begin
  Result := (Value = '0') or (Value = '1');
  Flag := Value = '1';
end;

function ParseInt64(const Value: String; var Number: Int64): Boolean;
var
  Code: Integer;
begin
  Number := 0;
  Result := (Value <> '') and (Value = Trim(Value));

  if Result then
  begin
    Val(Value, Number, Code);
    Result := Code = 0;

    if not Result then
      Number := 0;
  end;
end;

function ParseRange(const Value: String; MinValue: Integer; MaxValue: Integer; var Number: Integer): Boolean;
var
  Number64: Int64;
begin
  Result := ParseInt64(Value, Number64) and (Number64 >= MinValue) and (Number64 <= MaxValue);

  if Result then
    Number := Number64
  else
    Number := 0;
end;

procedure AddPort(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  PortValue: String;
  Name: String;
  ProtocolValue: String;
  ScopeValue: String;
  IpVersionValue: String;
  RemoteAddresses: String;
  EnabledValue: String;
  Port: Integer;
  Protocol: Integer;
  Scope: Integer;
  IpVersion: Integer;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  PortValue := PopString;
  Name := PopString;
  ProtocolValue := PopString;
  ScopeValue := PopString;
  IpVersionValue := PopString;
  RemoteAddresses := PopString;
  EnabledValue := PopString;

  try
    if ParseRange(PortValue, MIN_PORT, MAX_PORT, Port) and
       ParseRange(ProtocolValue, MIN_PROTOCOL, MAX_PROTOCOL, Protocol) and
       ParseRange(ScopeValue, MIN_SCOPE, MAX_SCOPE, Scope) and
       ParseRange(IpVersionValue, MIN_IP_VERSION, MAX_IP_VERSION, IpVersion) and
       ParseBool(EnabledValue, Enabled) then
      FirewallResult := HResultToErrorCode(FirewallControl.AddPort(Port,
                                                                   Name,
                                                                   NET_FW_IP_PROTOCOL(Protocol),
                                                                   NET_FW_SCOPE(Scope),
                                                                   NET_FW_IP_VERSION(IpVersion),
                                                                   RemoteAddresses,
                                                                   Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure RemovePort(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  PortValue: String;
  ProtocolValue: String;
  Port: Integer;
  Protocol: Integer;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  PortValue := PopString;
  ProtocolValue := PopString;

  try
    if ParseRange(PortValue, MIN_PORT, MAX_PORT, Port) and
       ParseRange(ProtocolValue, MIN_PROTOCOL, MAX_PROTOCOL, Protocol) then
      FirewallResult := HResultToErrorCode(FirewallControl.RemovePort(Port, NET_FW_IP_PROTOCOL(Protocol)))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AddApplication(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  Name: String;
  BinaryPath: String;
  ScopeValue: String;
  IpVersionValue: String;
  RemoteAddresses: String;
  EnabledValue: String;
  Scope: Integer;
  IpVersion: Integer;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  Name := PopString;
  BinaryPath := PopString;
  ScopeValue := PopString;
  IpVersionValue := PopString;
  RemoteAddresses := PopString;
  EnabledValue := PopString;

  try
    if ParseRange(ScopeValue, MIN_SCOPE, MAX_SCOPE, Scope) and
       ParseRange(IpVersionValue, MIN_IP_VERSION, MAX_IP_VERSION, IpVersion) and
       ParseBool(EnabledValue, Enabled) then
      FirewallResult := HResultToErrorCode(FirewallControl.AddApplication(Name,
                                                                          BinaryPath,
                                                                          NET_FW_SCOPE(Scope),
                                                                          NET_FW_IP_VERSION(IpVersion),
                                                                          RemoteAddresses,
                                                                          Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure RemoveApplication(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  BinaryPath: String;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  BinaryPath := PopString;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.RemoveApplication(BinaryPath));
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure IsPortAdded(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  PortValue: String;
  ProtocolValue: String;
  Port: Integer;
  Protocol: Integer;
  Added: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  PortValue := PopString;
  ProtocolValue := PopString;
  Added := False;

  try
    if ParseRange(PortValue, MIN_PORT, MAX_PORT, Port) and
       ParseRange(ProtocolValue, MIN_PROTOCOL, MAX_PROTOCOL, Protocol) then
      FirewallResult := HResultToErrorCode(FirewallControl.IsPortAdded(Port, NET_FW_IP_PROTOCOL(Protocol), Added))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    Added := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Added));
  PushString(IntToStr(FirewallResult));
end;

procedure IsApplicationAdded(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  BinaryPath: String;
  Added: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  BinaryPath := PopString;
  Added := False;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.IsApplicationAdded(BinaryPath, Added));
  except
    Added := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Added));
  PushString(IntToStr(FirewallResult));
end;

procedure IsPortEnabled(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  PortValue: String;
  ProtocolValue: String;
  Port: Integer;
  Protocol: Integer;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  PortValue := PopString;
  ProtocolValue := PopString;
  Enabled := False;

  try
    if ParseRange(PortValue, MIN_PORT, MAX_PORT, Port) and
       ParseRange(ProtocolValue, MIN_PROTOCOL, MAX_PROTOCOL, Protocol) then
      FirewallResult := HResultToErrorCode(FirewallControl.IsPortEnabled(Port, NET_FW_IP_PROTOCOL(Protocol), Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    Enabled := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Enabled));
  PushString(IntToStr(FirewallResult));
end;

procedure IsApplicationEnabled(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  BinaryPath: String;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  BinaryPath := PopString;
  Enabled := False;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.IsApplicationEnabled(BinaryPath, Enabled));
  except
    Enabled := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Enabled));
  PushString(IntToStr(FirewallResult));
end;

procedure EnableDisablePort(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  PortValue: String;
  ProtocolValue: String;
  EnabledValue: String;
  Port: Integer;
  Protocol: Integer;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  PortValue := PopString;
  ProtocolValue := PopString;
  EnabledValue := PopString;

  try
    if ParseRange(PortValue, MIN_PORT, MAX_PORT, Port) and
       ParseRange(ProtocolValue, MIN_PROTOCOL, MAX_PROTOCOL, Protocol) and
       ParseBool(EnabledValue, Enabled) then
      FirewallResult := HResultToErrorCode(FirewallControl.EnableDisablePort(Port, NET_FW_IP_PROTOCOL(Protocol), Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure EnableDisableApplication(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  BinaryPath: String;
  EnabledValue: String;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  BinaryPath := PopString;
  EnabledValue := PopString;

  try
    if ParseBool(EnabledValue, Enabled) then
      FirewallResult := HResultToErrorCode(FirewallControl.EnableDisableApplication(BinaryPath, Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure IsFirewallEnabled(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  Enabled := False;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.IsFirewallEnabled(Enabled));
  except
    Enabled := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Enabled));
  PushString(IntToStr(FirewallResult));
end;

procedure EnableDisableFirewall(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  EnabledValue: String;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  EnabledValue := PopString;

  try
    if ParseBool(EnabledValue, Enabled) then
      FirewallResult := HResultToErrorCode(FirewallControl.EnableDisableFirewall(Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AllowDisallowExceptionsNotAllowed(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  NotAllowedValue: String;
  NotAllowed: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  NotAllowedValue := PopString;

  try
    if ParseBool(NotAllowedValue, NotAllowed) then
      FirewallResult := HResultToErrorCode(FirewallControl.AllowDisallowExceptionsNotAllowed(NotAllowed))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AreExceptionsNotAllowed(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  NotAllowed: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  NotAllowed := False;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.AreExceptionsNotAllowed(NotAllowed));
  except
    NotAllowed := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(NotAllowed));
  PushString(IntToStr(FirewallResult));
end;

procedure EnableDisableNotifications(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  EnabledValue: String;
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  EnabledValue := PopString;

  try
    if ParseBool(EnabledValue, Enabled) then
      FirewallResult := HResultToErrorCode(FirewallControl.EnableDisableNotifications(Enabled))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AreNotificationsEnabled(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  Enabled: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  Enabled := False;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.AreNotificationsEnabled(Enabled));
  except
    Enabled := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Enabled));
  PushString(IntToStr(FirewallResult));
end;

procedure StartStopFirewallService(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  StartValue: String;
  Start: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  StartValue := PopString;

  try
    if ParseBool(StartValue, Start) then
      FirewallResult := FirewallControl.StartStopFirewallService(Start)
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure IsFirewallServiceRunning(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  IsRunning: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  IsRunning := False;

  try
    FirewallResult := FirewallControl.IsFirewallServiceRunning(IsRunning);
  except
    IsRunning := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(IsRunning));
  PushString(IntToStr(FirewallResult));
end;

procedure RestoreDefaults(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  try
    FirewallResult := HResultToErrorCode(FirewallControl.RestoreDefaults);
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

type
  TIcmpSetting = function(Allow: Boolean): HRESULT;

procedure ChangeIcmpSetting(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer; Setting: TIcmpSetting);
var
  AllowValue: String;
  Allow: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  AllowValue := PopString;

  try
    if ParseBool(AllowValue, Allow) then
      FirewallResult := HResultToErrorCode(Setting(Allow))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AllowDisallowIcmpOutboundDestinationUnreachable(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpOutboundDestinationUnreachable);
end;

procedure AllowDisallowIcmpRedirect(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpRedirect);
end;

procedure AllowDisallowIcmpInboundEchoRequest(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpInboundEchoRequest);
end;

procedure AllowDisallowIcmpOutboundTimeExceeded(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpOutboundTimeExceeded);
end;

procedure AllowDisallowIcmpOutboundParameterProblem(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpOutboundParameterProblem);
end;

procedure AllowDisallowIcmpOutboundSourceQuench(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpOutboundSourceQuench);
end;

procedure AllowDisallowIcmpInboundRouterRequest(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpInboundRouterRequest);
end;

procedure AllowDisallowIcmpInboundTimestampRequest(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpInboundTimestampRequest);
end;

procedure AllowDisallowIcmpInboundMaskRequest(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpInboundMaskRequest);
end;

procedure AllowDisallowIcmpOutboundPacketTooBig(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
begin
  ChangeIcmpSetting(hwndParent, string_size, variables, stacktop, FirewallControl.AllowDisallowIcmpOutboundPacketTooBig);
end;

procedure IsIcmpTypeAllowed(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  IpVersionValue: String;
  LocalAddress: String;
  IcmpTypeValue: String;
  IpVersion: Integer;
  IcmpType: Integer;
  Allowed: Boolean;
  Restricted: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  IpVersionValue := PopString;
  LocalAddress := PopString;
  IcmpTypeValue := PopString;
  Allowed := False;
  Restricted := False;

  try
    if ParseRange(IpVersionValue, MIN_IP_VERSION, MAX_IP_VERSION, IpVersion) and
       ParseRange(IcmpTypeValue, MIN_ICMP_TYPE, MAX_ICMP_TYPE, IcmpType) then
      FirewallResult := HResultToErrorCode(FirewallControl.IsIcmpTypeAllowed(NET_FW_IP_VERSION(IpVersion),
                                                                             LocalAddress,
                                                                             NET_FW_ICMP_TYPE(IcmpType),
                                                                             Allowed,
                                                                             Restricted))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    Allowed := False;
    Restricted := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Allowed));
  PushString(BoolToStr(Restricted));
  PushString(IntToStr(FirewallResult));
end;

procedure AdvAddRule(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  Name: String;
  Description: String;
  ProtocolValue: String;
  DirectionValue: String;
  EnabledValue: String;
  ProfileValue: String;
  ActionValue: String;
  ApplicationName: String;
  ServiceName: String;
  IcmpTypesAndCodes: String;
  Group: String;
  LocalPorts: String;
  RemotePorts: String;
  LocalAddress: String;
  RemoteAddress: String;
  Protocol: Integer;
  Direction: Integer;
  Enabled: Boolean;
  Profile: Integer;
  Action: Integer;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  Name := PopString;
  Description := PopString;
  ProtocolValue := PopString;
  DirectionValue := PopString;
  EnabledValue := PopString;
  ProfileValue := PopString;
  ActionValue := PopString;
  ApplicationName := PopString;
  ServiceName := PopString;
  IcmpTypesAndCodes := PopString;
  Group := PopString;
  LocalPorts := PopString;
  RemotePorts := PopString;
  LocalAddress := PopString;
  RemoteAddress := PopString;

  try
    if ParseRange(ProtocolValue, MIN_PROTOCOL, MAX_PROTOCOL, Protocol) and
       ParseRange(DirectionValue, MIN_DIRECTION, MAX_DIRECTION, Direction) and
       ParseBool(EnabledValue, Enabled) and
       ParseRange(ProfileValue, MIN_PROFILE, MAX_PROFILE, Profile) and
       ParseRange(ActionValue, MIN_ACTION, MAX_ACTION, Action) then
      FirewallResult := HResultToErrorCode(FirewallControl.AdvAddRule(Name,
                                                                      Description,
                                                                      NET_FW_IP_PROTOCOL(Protocol),
                                                                      NET_FW_RULE_DIRECTION(Direction),
                                                                      Enabled,
                                                                      NET_FW_PROFILE_TYPE2(Profile),
                                                                      NET_FW_ACTION(Action),
                                                                      ApplicationName,
                                                                      ServiceName,
                                                                      IcmpTypesAndCodes,
                                                                      Group,
                                                                      LocalPorts,
                                                                      RemotePorts,
                                                                      LocalAddress,
                                                                      RemoteAddress))
    else
      FirewallResult := ERROR_INVALID_PARAMETER;
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AdvRemoveRule(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  Name: String;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  Name := PopString;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.AdvRemoveRule(Name));
  except
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(IntToStr(FirewallResult));
end;

procedure AdvExistsRule(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  Name: String;
  Exists: Boolean;
  FirewallResult: Integer;
begin
  Init(hwndParent, string_size, variables, stacktop);

  Name := PopString;
  Exists := False;

  try
    FirewallResult := HResultToErrorCode(FirewallControl.AdvExistsRule(Name, Exists));
  except
    Exists := False;
    FirewallResult := ExceptionErrorCode;
  end;

  PushString(BoolToStr(Exists));
  PushString(IntToStr(FirewallResult));
end;

procedure GetErrorMessage(const hwndParent: HWND; const string_size: integer;
  const variables: PChar; const stacktop: pointer); cdecl;
var
  ErrorCodeValue: String;
  ErrorCode: Int64;
  ErrorMessage: String;
begin
  Init(hwndParent, string_size, variables, stacktop);

  ErrorCodeValue := PopString;
  ErrorMessage := '';

  try
    if ParseInt64(ErrorCodeValue, ErrorCode) and (ErrorCode >= Low(Integer)) and (ErrorCode <= High(DWORD)) then
      ErrorMessage := SysErrorMessage(Integer(ErrorCode));
  except
    ErrorMessage := '';
  end;

  PushString(ErrorMessage);
end;

exports AddPort;
exports RemovePort;
exports AddApplication;
exports RemoveApplication;
exports IsPortAdded;
exports IsApplicationAdded;
exports IsPortEnabled;
exports IsApplicationEnabled;
exports EnableDisablePort;
exports EnableDisableApplication;
exports IsFirewallEnabled;
exports EnableDisableFirewall;
exports AllowDisallowExceptionsNotAllowed;
exports AreExceptionsNotAllowed;
exports EnableDisableNotifications;
exports AreNotificationsEnabled;
exports StartStopFirewallService;
exports IsFirewallServiceRunning;
exports RestoreDefaults;
exports AllowDisallowIcmpOutboundDestinationUnreachable;
exports AllowDisallowIcmpRedirect;
exports AllowDisallowIcmpInboundEchoRequest;
exports AllowDisallowIcmpOutboundTimeExceeded;
exports AllowDisallowIcmpOutboundParameterProblem;
exports AllowDisallowIcmpOutboundSourceQuench;
exports AllowDisallowIcmpInboundRouterRequest;
exports AllowDisallowIcmpInboundTimestampRequest;
exports AllowDisallowIcmpInboundMaskRequest;
exports AllowDisallowIcmpOutboundPacketTooBig;
exports IsIcmpTypeAllowed;
exports AdvAddRule;
exports AdvRemoveRule;
exports AdvExistsRule;
exports GetErrorMessage;

end.
