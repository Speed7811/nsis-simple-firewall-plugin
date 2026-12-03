{
License Agreement

This content is subject to the Mozilla Public License Version 1.1 (the "License");
you may not use this plugin except in compliance with the License. You may
obtain a copy of the License at http://www.mozilla.org/MPL.

Alternatively, you may redistribute this library, use and/or modify it
under the terms of the GNU Lesser General Public License as published
by the Free Software Foundation; either version 2.1 of the License,
or (at your option) any later version. You may obtain a copy
of the LGPL at www.gnu.org/copyleft.

Software distributed under the License is distributed on an "AS IS" basis,
WITHOUT WARRANTY OF ANY KIND, either express or implied. See the License
for the specific language governing rights and limitations under the License.

The original code is FirewallControl.pas, released April 16, 2007.

The initial developer of the original code is Speed7811 (https://github.com/Speed7811).

SimpleFC - NSIS Firewall Control Plugin is written, published and maintained by Speed7811.
}
unit FirewallControl;

interface

uses
  Winapi.Windows, Winapi.ActiveX, System.Win.ComObj, System.Variants, System.SysUtils, NetFwTypeLib_TLB, ServiceControl;

type
  NET_FW_IP_VERSION = (
    NET_FW_IP_VERSION_V4 = $00000000,
    NET_FW_IP_VERSION_V6 = $00000001,
    NET_FW_IP_VERSION_ANY = $00000002,
    NET_FW_IP_VERSION_MAX = $00000003
  );

  NET_FW_IP_PROTOCOL = (
    NET_FW_IP_PROTOCOL_ICMP_V4 = $00000001,
    NET_FW_IP_PROTOCOL_ICMP_V6 = $0000003A,
    NET_FW_IP_PROTOCOL_TCP = $00000006,
    NET_FW_IP_PROTOCOL_UDP = $00000011,
    NET_FW_IP_PROTOCOL_ANY = $00000100
  );

  NET_FW_ACTION = (
    NET_FW_ACTION_BLOCK = $00000000,
    NET_FW_ACTION_ALLOW = $00000001,
    NET_FW_ACTION_MAX = $00000002
  );

  NET_FW_SCOPE = (
    NET_FW_SCOPE_ALL = $00000000,
    NET_FW_SCOPE_LOCAL_SUBNET = $00000001,
    NET_FW_SCOPE_CUSTOM = $00000002,
    NET_FW_SCOPE_MAX = $00000003
  );

  NET_FW_PROFILE_TYPE2 = (
    NET_FW_PROFILE2_DOMAIN = $00000001,
    NET_FW_PROFILE2_PRIVATE = $00000002,
    NET_FW_PROFILE2_PUBLIC = $00000004,
    NET_FW_PROFILE2_ALL = $7FFFFFFF
  );

  NET_FW_RULE_DIRECTION = (
    NET_FW_RULE_DIR_IN = $00000001,
    NET_FW_RULE_DIR_OUT = $00000002,
    NET_FW_RULE_DIR_MAX = $00000003
  );

  NET_FW_ICMP_TYPE = (
    NET_FW_ICMP_V4_OUTBOUND_DESTINATION_UNREACHABLE = $00000003,
    NET_FW_ICMP_V4_OUTBOUND_SOURCE_QUENCH = $00000004,
    NET_FW_ICMP_V4_REDIRECT = $00000005,
    NET_FW_ICMP_V4_INBOUND_ECHO_REQUEST = $00000008,
    NET_FW_ICMP_V4_INBOUND_ROUTER_REQUEST = $00000009,
    NET_FW_ICMP_V4_OUTBOUND_TIME_EXCEEDED = $0000000B,
    NET_FW_ICMP_V4_OUTBOUND_PARAMETER_PROBLEM = $0000000C,
    NET_FW_ICMP_V4_INBOUND_TIMESTAMP_REQUEST = $0000000D,
    NET_FW_ICMP_V4_INBOUND_MASK_REQUEST = $00000011,
    NET_FW_ICMP_V6_OUTBOUND_DESTINATION_UNREACHABLE = $00000001,
    NET_FW_ICMP_V6_OUTBOUND_PACKET_TOO_BIG = $00000002,
    NET_FW_ICMP_V6_OUTBOUND_TIME_EXCEEDED = $00000003,
    NET_FW_ICMP_V6_OUTBOUND_PARAMETER_PROBLEM = $00000004,
    NET_FW_ICMP_V6_INBOUND_ECHO_REQUEST = $00000080,
    NET_FW_ICMP_V6_REDIRECT = $00000089
  );

  { Functions for Windows Firewall }
  function AddPort(Port: Integer; Name: String; Protocol: NET_FW_IP_PROTOCOL;
    Scope: NET_FW_SCOPE; IpVersion: NET_FW_IP_VERSION; RemoteAddresses: String;
    Enabled: Boolean): HRESULT;
  function RemovePort(Port: Integer; Protocol: NET_FW_IP_PROTOCOL): HRESULT;
  function AddApplication(Name: String; BinaryPath: String; Scope: NET_FW_SCOPE;
    IpVersion: NET_FW_IP_VERSION; RemoteAddresses: String; Enabled: Boolean): HRESULT;
  function RemoveApplication(BinaryPath: String): HRESULT;
  function IsPortAdded(Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
    var Added: Boolean): HRESULT;
  function IsApplicationAdded(BinaryPath: String; var Added: Boolean): HRESULT;
  function IsPortEnabled(Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
    var Enabled: Boolean): HRESULT;
  function IsApplicationEnabled(BinaryPath: String; var Enabled: Boolean): HRESULT;
  function EnableDisablePort(Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
    Enabled: Boolean): HRESULT;
  function EnableDisableApplication(BinaryPath: String; Enabled: Boolean): HRESULT;
  function IsFirewallEnabled(var Enabled: Boolean): HRESULT;
  function EnableDisableFirewall(Enabled: Boolean): HRESULT;
  function AllowDisallowExceptionsNotAllowed(NotAllowed: Boolean): HRESULT;
  function AreExceptionsNotAllowed(var NotAllowed: Boolean): HRESULT;
  function EnableDisableNotifications(Enabled: Boolean): HRESULT;
  function AreNotificationsEnabled(var Enabled: Boolean): HRESULT;
  function IsFirewallServiceRunning(var IsRunning: Boolean): Integer;
  function StartStopFirewallService(StartService: Boolean): Integer;
  function RestoreDefaults: HRESULT;
  function AllowDisallowIcmpOutboundDestinationUnreachable(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpRedirect(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpInboundEchoRequest(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpOutboundTimeExceeded(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpOutboundParameterProblem(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpOutboundSourceQuench(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpInboundRouterRequest(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpInboundTimestampRequest(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpInboundMaskRequest(Allow: Boolean): HRESULT;
  function AllowDisallowIcmpOutboundPacketTooBig(Allow: Boolean): HRESULT;
  function IsIcmpTypeAllowed(IpVersion: NET_FW_IP_VERSION; LocalAddress: String;
    IcmpType: NET_FW_ICMP_TYPE; var Allowed: Boolean; var Restricted: Boolean): HRESULT;

  { Functions for Windows Firewall with advanced security }
  function AdvAddRule(Name: String; Description: String;
    Protocol: NET_FW_IP_PROTOCOL; Direction: NET_FW_RULE_DIRECTION;
    Enabled: Boolean; Profile: NET_FW_PROFILE_TYPE2; Action: NET_FW_ACTION;
    ApplicationName: String; ServiceName: String; IcmpTypesAndCodes: String;
    Group: String; LocalPorts: String; RemotePorts: String;
    LocalAddress: String; RemoteAddress: String): HRESULT;
  function AdvRemoveRule(Name: String): HRESULT;
  function AdvExistsRule(Name: String; var Exists: Boolean): HRESULT;

implementation

const
  FW_MGR_CLASS_NAME = 'HNetCfg.FwMgr';
  FW_OPENPORT_CLASS_NAME = 'HNetCfg.FwOpenPort';
  FW_AUTHORIZED_APPLICATION = 'HNetCfg.FwAuthorizedApplication';
  FW_POLICY2_NAME = 'HNetCfg.FwPolicy2';
  FW_RULE_NAME = 'HNetCfg.FWRule';
  FW_SERVICE_XP_WIN2003 = 'SharedAccess';
  FW_SERVICE_VISTA = 'MpsSvc';
  FW_SERVICE_TIMEOUT_SECONDS = 30;
  MAX_RULE_REMOVALS = 1000;

type
  TFwProfiles = array of INetFwProfile;
  TProfileSetting = procedure(Profile: INetFwProfile; Value: Boolean);

function ExceptionToHResult(E: Exception): HRESULT;
begin
  if E is EOleSysError then
    Result := EOleSysError(E).ErrorCode
  else
    Result := E_FAIL;

  if Result = S_OK then
    Result := E_FAIL;
end;

function VariantToBoolean(const Value: OleVariant): Boolean;
begin
  if VarIsNull(Value) or VarIsEmpty(Value) then
    Result := False
  else
    Result := Boolean(Value);
end;

function CreateFwMgr: INetFwMgr;
begin
  Result := CreateOleObject(FW_MGR_CLASS_NAME) as INetFwMgr;
end;

function CreateFwPolicy2: INetFwPolicy2;
begin
  Result := CreateOleObject(FW_POLICY2_NAME) as INetFwPolicy2;
end;

function GetCurrentProfile(FwMgr: INetFwMgr): INetFwProfile;
begin
  Result := FwMgr.LocalPolicy.CurrentProfile;
end;

function GetChangeProfiles(FwMgr: INetFwMgr): TFwProfiles;
var
  Profiles: TFwProfiles;
  ProfileTypes: array[0..1] of NET_FW_PROFILE_TYPE_;
  Profile: INetFwProfile;
  i: Integer;
begin
  Profiles := nil;
  SetLength(Profiles, 1);
  Profiles[0] := GetCurrentProfile(FwMgr);

  ProfileTypes[0] := NET_FW_PROFILE_DOMAIN;
  ProfileTypes[1] := NET_FW_PROFILE_STANDARD;

  for i := Low(ProfileTypes) to High(ProfileTypes) do
  begin
    try
      Profile := FwMgr.LocalPolicy.GetProfileByType(ProfileTypes[i]);

      if (Profile <> nil) and (Profile.Type_ <> Profiles[0].Type_) then
      begin
        SetLength(Profiles, Length(Profiles) + 1);
        Profiles[High(Profiles)] := Profile;
      end;
    except
      Profile := nil;
    end;
  end;

  Result := Profiles;
end;

function ChangeAllProfiles(Setting: TProfileSetting; Value: Boolean): HRESULT;
var
  Profiles: TFwProfiles;
  i: Integer;
begin
  Profiles := nil;
  Result := S_OK;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        Setting(Profiles[i], Value);
      except
        if i = 0 then
          raise;
      end;
    end;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function FindOpenPort(Profile: INetFwProfile; Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
  var OpenPort: INetFwOpenPort): HRESULT;
var
  Instances: IEnumVariant;
  Item: OleVariant;
  Fetched: Cardinal;
  Candidate: INetFwOpenPort;
  Status: HRESULT;
begin
  Result := S_OK;
  OpenPort := nil;

  Instances := Profile.GloballyOpenPorts.Get__NewEnum as IEnumVariant;

  repeat
    Item := Unassigned;
    Status := Instances.Next(1, Item, Fetched);

    if Status = S_OK then
    begin
      Candidate := IUnknown(Item) as INetFwOpenPort;

      if (Candidate.Port = Port) and (Candidate.Protocol = TOleEnum(Protocol)) then
        OpenPort := Candidate;
    end
    else if Status < 0 then
      Result := Status;
  until (Status <> S_OK) or (OpenPort <> nil);
end;

function FindApplication(Profile: INetFwProfile; BinaryPath: String;
  var Application: INetFwAuthorizedApplication): HRESULT;
var
  Instances: IEnumVariant;
  Item: OleVariant;
  Fetched: Cardinal;
  Candidate: INetFwAuthorizedApplication;
  Status: HRESULT;
begin
  Result := S_OK;
  Application := nil;

  Instances := Profile.AuthorizedApplications.Get__NewEnum as IEnumVariant;

  repeat
    Item := Unassigned;
    Status := Instances.Next(1, Item, Fetched);

    if Status = S_OK then
    begin
      Candidate := IUnknown(Item) as INetFwAuthorizedApplication;

      if AnsiSameText(Candidate.ProcessImageFileName, BinaryPath) then
        Application := Candidate;
    end
    else if Status < 0 then
      Result := Status;
  until (Status <> S_OK) or (Application <> nil);
end;

function FindRule(FwPolicy2: INetFwPolicy2; Name: String; var RuleName: WideString;
  var Found: Boolean): HRESULT;
var
  Instances: IEnumVariant;
  Item: OleVariant;
  Fetched: Cardinal;
  Candidate: INetFwRule;
  Status: HRESULT;
begin
  Result := S_OK;
  Found := False;
  RuleName := '';

  Instances := FwPolicy2.Rules.Get__NewEnum as IEnumVariant;

  repeat
    Item := Unassigned;
    Status := Instances.Next(1, Item, Fetched);

    if Status = S_OK then
    begin
      Candidate := IUnknown(Item) as INetFwRule;

      if AnsiSameText(Candidate.Name, Name) then
      begin
        RuleName := Candidate.Name;
        Found := True;
      end;
    end
    else if Status < 0 then
      Result := Status;
  until (Status <> S_OK) or Found;
end;

function IsScopeValid(Scope: NET_FW_SCOPE; RemoteAddresses: String): Boolean;
begin
  case Scope of
    NET_FW_SCOPE_ALL, NET_FW_SCOPE_LOCAL_SUBNET:
      Result := True;
    NET_FW_SCOPE_CUSTOM:
      Result := RemoteAddresses <> '';
  else
    Result := False;
  end;
end;

procedure SetFirewallEnabled(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.FirewallEnabled := Value;
end;

procedure SetExceptionsNotAllowed(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.ExceptionsNotAllowed := Value;
end;

procedure SetNotificationsEnabled(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.NotificationsDisabled := not Value;
end;

procedure SetIcmpOutboundDestinationUnreachable(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowOutboundDestinationUnreachable := Value;
end;

procedure SetIcmpRedirect(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowRedirect := Value;
end;

procedure SetIcmpInboundEchoRequest(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowInboundEchoRequest := Value;
end;

procedure SetIcmpOutboundTimeExceeded(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowOutboundTimeExceeded := Value;
end;

procedure SetIcmpOutboundParameterProblem(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowOutboundParameterProblem := Value;
end;

procedure SetIcmpOutboundSourceQuench(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowOutboundSourceQuench := Value;
end;

procedure SetIcmpInboundRouterRequest(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowInboundRouterRequest := Value;
end;

procedure SetIcmpInboundTimestampRequest(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowInboundTimestampRequest := Value;
end;

procedure SetIcmpInboundMaskRequest(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowInboundMaskRequest := Value;
end;

procedure SetIcmpOutboundPacketTooBig(Profile: INetFwProfile; Value: Boolean);
begin
  Profile.IcmpSettings.AllowOutboundPacketTooBig := Value;
end;

function AdvAddRule(Name: String; Description: String;
  Protocol: NET_FW_IP_PROTOCOL; Direction: NET_FW_RULE_DIRECTION;
  Enabled: Boolean; Profile: NET_FW_PROFILE_TYPE2; Action: NET_FW_ACTION;
  ApplicationName: String; ServiceName: String; IcmpTypesAndCodes: String;
  Group: String; LocalPorts: String; RemotePorts: String;
  LocalAddress: String; RemoteAddress: String): HRESULT;
var
  FwPolicy2: INetFwPolicy2;
  FwRule: INetFwRule;
begin
  Result := S_OK;

  try
    FwPolicy2 := CreateFwPolicy2;
    FwRule := CreateOleObject(FW_RULE_NAME) as INetFwRule;

    FwRule.Name := Name;
    FwRule.Description := Description;
    FwRule.Protocol := Integer(Protocol);
    FwRule.Direction := Integer(Direction);
    FwRule.Enabled := Enabled;
    FwRule.Profiles := Integer(Profile);
    FwRule.Action := TOleEnum(Action);

    if ApplicationName <> '' then
      FwRule.ApplicationName := ApplicationName;

    if ServiceName <> '' then
      FwRule.ServiceName := ServiceName;

    if IcmpTypesAndCodes <> '' then
      FwRule.IcmpTypesAndCodes := IcmpTypesAndCodes;

    if Group <> '' then
      FwRule.Grouping := Group;

    if LocalPorts <> '' then
      FwRule.LocalPorts := LocalPorts;

    if RemotePorts <> '' then
      FwRule.RemotePorts := RemotePorts;

    if LocalAddress <> '' then
      FwRule.LocalAddresses := LocalAddress;

    if RemoteAddress <> '' then
      FwRule.RemoteAddresses := RemoteAddress;

    FwPolicy2.Rules.Add(FwRule);
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function AdvRemoveRule(Name: String): HRESULT;
var
  FwPolicy2: INetFwPolicy2;
  RuleName: WideString;
  Found: Boolean;
  Removals: Integer;
begin
  try
    FwPolicy2 := CreateFwPolicy2;
    Removals := 0;

    repeat
      Result := FindRule(FwPolicy2, Name, RuleName, Found);

      if (Result = S_OK) and Found then
      begin
        if Removals >= MAX_RULE_REMOVALS then
          Result := E_FAIL
        else
        begin
          FwPolicy2.Rules.Remove(RuleName);
          Inc(Removals);
        end;
      end;
    until (Result <> S_OK) or not Found;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function AdvExistsRule(Name: String; var Exists: Boolean): HRESULT;
var
  RuleName: WideString;
begin
  Exists := False;

  try
    Result := FindRule(CreateFwPolicy2, Name, RuleName, Exists);
  except
    on E: Exception do
    begin
      Exists := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function AddPort(Port: Integer; Name: String; Protocol: NET_FW_IP_PROTOCOL;
  Scope: NET_FW_SCOPE; IpVersion: NET_FW_IP_VERSION; RemoteAddresses: String;
  Enabled: Boolean): HRESULT;
var
  Profiles: TFwProfiles;
  FwOpenPort: INetFwOpenPort;
  i: Integer;
begin
  Profiles := nil;
  Result := S_OK;

  if not IsScopeValid(Scope, RemoteAddresses) then
  begin
    Result := E_INVALIDARG;
    Exit;
  end;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        FwOpenPort := CreateOleObject(FW_OPENPORT_CLASS_NAME) as INetFwOpenPort;

        FwOpenPort.Port := Port;
        FwOpenPort.Name := Name;
        FwOpenPort.Protocol := TOleEnum(Protocol);

        if Scope = NET_FW_SCOPE_CUSTOM then
          FwOpenPort.RemoteAddresses := RemoteAddresses
        else
          FwOpenPort.Scope := TOleEnum(Scope);

        FwOpenPort.IpVersion := TOleEnum(IpVersion);
        FwOpenPort.Enabled := Enabled;

        Profiles[i].GloballyOpenPorts.Add(FwOpenPort);
      except
        if i = 0 then
          raise;
      end;
    end;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function RemovePort(Port: Integer; Protocol: NET_FW_IP_PROTOCOL): HRESULT;
var
  Profiles: TFwProfiles;
  i: Integer;
begin
  Profiles := nil;
  Result := S_OK;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        Profiles[i].GloballyOpenPorts.Remove(Port, TOleEnum(Protocol));
      except
        if i = 0 then
          raise;
      end;
    end;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function AddApplication(Name: String; BinaryPath: String; Scope: NET_FW_SCOPE;
  IpVersion: NET_FW_IP_VERSION; RemoteAddresses: String;
  Enabled: Boolean): HRESULT;
var
  Profiles: TFwProfiles;
  FwApp: INetFwAuthorizedApplication;
  i: Integer;
begin
  Profiles := nil;
  Result := S_OK;

  if not IsScopeValid(Scope, RemoteAddresses) then
  begin
    Result := E_INVALIDARG;
    Exit;
  end;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        FwApp := CreateOleObject(FW_AUTHORIZED_APPLICATION) as INetFwAuthorizedApplication;

        FwApp.Name := Name;
        FwApp.ProcessImageFileName := BinaryPath;

        if Scope = NET_FW_SCOPE_CUSTOM then
          FwApp.RemoteAddresses := RemoteAddresses
        else
          FwApp.Scope := TOleEnum(Scope);

        FwApp.IpVersion := TOleEnum(IpVersion);
        FwApp.Enabled := Enabled;

        Profiles[i].AuthorizedApplications.Add(FwApp);
      except
        if i = 0 then
          raise;
      end;
    end;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function RemoveApplication(BinaryPath: String): HRESULT;
var
  Profiles: TFwProfiles;
  i: Integer;
begin
  Profiles := nil;
  Result := S_OK;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        Profiles[i].AuthorizedApplications.Remove(BinaryPath);
      except
        if i = 0 then
          raise;
      end;
    end;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function IsPortAdded(Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
  var Added: Boolean): HRESULT;
var
  FwOpenPort: INetFwOpenPort;
begin
  Added := False;

  try
    Result := FindOpenPort(GetCurrentProfile(CreateFwMgr), Port, Protocol, FwOpenPort);
    Added := FwOpenPort <> nil;
  except
    on E: Exception do
    begin
      Added := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function IsApplicationAdded(BinaryPath: String; var Added: Boolean): HRESULT;
var
  FwApp: INetFwAuthorizedApplication;
begin
  Added := False;

  try
    Result := FindApplication(GetCurrentProfile(CreateFwMgr), BinaryPath, FwApp);
    Added := FwApp <> nil;
  except
    on E: Exception do
    begin
      Added := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function IsPortEnabled(Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
  var Enabled: Boolean): HRESULT;
var
  FwOpenPort: INetFwOpenPort;
begin
  Enabled := False;

  try
    Result := FindOpenPort(GetCurrentProfile(CreateFwMgr), Port, Protocol, FwOpenPort);

    if FwOpenPort <> nil then
      Enabled := FwOpenPort.Enabled;
  except
    on E: Exception do
    begin
      Enabled := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function IsApplicationEnabled(BinaryPath: String;
  var Enabled: Boolean): HRESULT;
var
  FwApp: INetFwAuthorizedApplication;
begin
  Enabled := False;

  try
    Result := FindApplication(GetCurrentProfile(CreateFwMgr), BinaryPath, FwApp);

    if FwApp <> nil then
      Enabled := FwApp.Enabled;
  except
    on E: Exception do
    begin
      Enabled := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function EnableDisablePort(Port: Integer; Protocol: NET_FW_IP_PROTOCOL;
  Enabled: Boolean): HRESULT;
var
  Profiles: TFwProfiles;
  FwOpenPort: INetFwOpenPort;
  SearchResult: HRESULT;
  Found: Boolean;
  i: Integer;
begin
  Profiles := nil;
  Found := False;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        SearchResult := FindOpenPort(Profiles[i], Port, Protocol, FwOpenPort);

        if (SearchResult <> S_OK) and (i = 0) then
          OleCheck(SearchResult);

        if FwOpenPort <> nil then
        begin
          FwOpenPort.Enabled := Enabled;
          Found := True;
        end;
      except
        if i = 0 then
          raise;
      end;
    end;

    if Found then
      Result := S_OK
    else
      Result := S_FALSE;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function EnableDisableApplication(BinaryPath: String; Enabled: Boolean): HRESULT;
var
  Profiles: TFwProfiles;
  FwApp: INetFwAuthorizedApplication;
  SearchResult: HRESULT;
  Found: Boolean;
  i: Integer;
begin
  Profiles := nil;
  Found := False;

  try
    Profiles := GetChangeProfiles(CreateFwMgr);

    for i := 0 to High(Profiles) do
    begin
      try
        SearchResult := FindApplication(Profiles[i], BinaryPath, FwApp);

        if (SearchResult <> S_OK) and (i = 0) then
          OleCheck(SearchResult);

        if FwApp <> nil then
        begin
          FwApp.Enabled := Enabled;
          Found := True;
        end;
      except
        if i = 0 then
          raise;
      end;
    end;

    if Found then
      Result := S_OK
    else
      Result := S_FALSE;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function IsFirewallEnabled(var Enabled: Boolean): HRESULT;
begin
  Result := S_OK;
  Enabled := False;

  try
    Enabled := GetCurrentProfile(CreateFwMgr).FirewallEnabled;
  except
    on E: Exception do
    begin
      Enabled := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function EnableDisableFirewall(Enabled: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetFirewallEnabled, Enabled);
end;

function AllowDisallowExceptionsNotAllowed(NotAllowed: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetExceptionsNotAllowed, NotAllowed);
end;

function AreExceptionsNotAllowed(var NotAllowed: Boolean): HRESULT;
begin
  Result := S_OK;
  NotAllowed := False;

  try
    NotAllowed := GetCurrentProfile(CreateFwMgr).ExceptionsNotAllowed;
  except
    on E: Exception do
    begin
      NotAllowed := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function EnableDisableNotifications(Enabled: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetNotificationsEnabled, Enabled);
end;

function AreNotificationsEnabled(var Enabled: Boolean): HRESULT;
begin
  Result := S_OK;
  Enabled := False;

  try
    Enabled := not GetCurrentProfile(CreateFwMgr).NotificationsDisabled;
  except
    on E: Exception do
    begin
      Enabled := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function IsFirewallServiceRunning(var IsRunning: Boolean): Integer;
begin
  IsRunning := False;

  try
    if ServiceControl.ExistsService(FW_SERVICE_VISTA) = 0 then
      Result := ServiceControl.ServiceIsRunning(FW_SERVICE_VISTA, IsRunning)
    else if ServiceControl.ExistsService(FW_SERVICE_XP_WIN2003) = 0 then
      Result := ServiceControl.ServiceIsRunning(FW_SERVICE_XP_WIN2003, IsRunning)
    else
      Result := ERROR_SERVICE_DOES_NOT_EXIST;
  except
    on E: Exception do
    begin
      IsRunning := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

function ControlFirewallService(ServiceName: String; StartService: Boolean): Integer;
begin
  if StartService then
  begin
    Result := ServiceControl.StartService(ServiceName, '', FW_SERVICE_TIMEOUT_SECONDS);

    if Result = ERROR_SERVICE_ALREADY_RUNNING then
      Result := 0;
  end
  else
  begin
    Result := ServiceControl.StopService(ServiceName, False, FW_SERVICE_TIMEOUT_SECONDS);

    if Result = ERROR_SERVICE_NOT_ACTIVE then
      Result := 0;
  end;
end;

function StartStopFirewallService(StartService: Boolean): Integer;
begin
  try
    if ServiceControl.ExistsService(FW_SERVICE_VISTA) = 0 then
      Result := ControlFirewallService(FW_SERVICE_VISTA, StartService)
    else if ServiceControl.ExistsService(FW_SERVICE_XP_WIN2003) = 0 then
      Result := ControlFirewallService(FW_SERVICE_XP_WIN2003, StartService)
    else
      Result := ERROR_SERVICE_DOES_NOT_EXIST;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function RestoreDefaults: HRESULT;
begin
  Result := S_OK;

  try
    CreateFwMgr.RestoreDefaults;
  except
    on E: Exception do
      Result := ExceptionToHResult(E);
  end;
end;

function AllowDisallowIcmpOutboundDestinationUnreachable(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpOutboundDestinationUnreachable, Allow);
end;

function AllowDisallowIcmpRedirect(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpRedirect, Allow);
end;

function AllowDisallowIcmpInboundEchoRequest(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpInboundEchoRequest, Allow);
end;

function AllowDisallowIcmpOutboundTimeExceeded(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpOutboundTimeExceeded, Allow);
end;

function AllowDisallowIcmpOutboundParameterProblem(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpOutboundParameterProblem, Allow);
end;

function AllowDisallowIcmpOutboundSourceQuench(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpOutboundSourceQuench, Allow);
end;

function AllowDisallowIcmpInboundRouterRequest(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpInboundRouterRequest, Allow);
end;

function AllowDisallowIcmpInboundTimestampRequest(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpInboundTimestampRequest, Allow);
end;

function AllowDisallowIcmpInboundMaskRequest(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpInboundMaskRequest, Allow);
end;

function AllowDisallowIcmpOutboundPacketTooBig(Allow: Boolean): HRESULT;
begin
  Result := ChangeAllProfiles(SetIcmpOutboundPacketTooBig, Allow);
end;

function IsIcmpTypeAllowed(IpVersion: NET_FW_IP_VERSION; LocalAddress: String;
  IcmpType: NET_FW_ICMP_TYPE; var Allowed: Boolean; var Restricted: Boolean): HRESULT;
var
  TempAllowed: OleVariant;
  TempRestricted: OleVariant;
begin
  Result := S_OK;
  Allowed := False;
  Restricted := False;

  try
    CreateFwMgr.IsIcmpTypeAllowed(TOleEnum(IpVersion), LocalAddress, Byte(IcmpType), TempAllowed, TempRestricted);

    Allowed := VariantToBoolean(TempAllowed);
    Restricted := VariantToBoolean(TempRestricted);
  except
    on E: Exception do
    begin
      Allowed := False;
      Restricted := False;
      Result := ExceptionToHResult(E);
    end;
  end;
end;

end.
