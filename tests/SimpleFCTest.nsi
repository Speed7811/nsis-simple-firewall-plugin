!ifndef PLUGIN_DIR
  !error "PLUGIN_DIR must point to the folder that contains SimpleFC.dll"
!endif

!ifndef OUT_FILE
  !error "OUT_FILE must name the test executable to build"
!endif

!ifndef UNICODE_BUILD
  !define UNICODE_BUILD 0
!endif

!if ${UNICODE_BUILD} == 1
  Unicode true
!else
  Unicode false
!endif

!addplugindir "${PLUGIN_DIR}"
!include "${__FILEDIR__}\include\TestFramework.nsh"

Name "SimpleFC Test"
OutFile "${OUT_FILE}"
RequestExecutionLevel admin
SilentInstall silent
ShowInstDetails nevershow

!define TEST_DIRECTORY_NAME "Simple FC Test"
!define TEST_DIRECTORY_NAME_OTHER_CASE "simple fc test"
!define TEST_APPLICATION_FILE "SimpleFCTestApp.exe"
!define TEST_APPLICATION_FILE_OTHER_CASE "SIMPLEFCTESTAPP.EXE"
!define TEST_APPLICATION_NAME "SimpleFC Test Application"
!define MISSING_APPLICATION_FILE "SimpleFCMissingApp.exe"
!define UNICODE_DIRECTORY_NAME "Tëst Ä"
!define UNICODE_DIRECTORY_NAME_OTHER_CASE "TËST ä"

!define TEST_PORT 47811
!define MISSING_PORT 47812
!define RULE_PORT 47813
!define TEST_PORT_NAME "SimpleFC Test Port"
!define TEST_RULE_NAME "SimpleFC Test Rule"
!define TEST_RULE_NAME_OTHER_CASE "simplefc test rule"
!define TEST_ICMP_RULE_NAME "SimpleFC Test ICMP Rule"
!define MISSING_RULE_NAME "SimpleFC Missing Rule"
!define CUSTOM_REMOTE_ADDRESSES "192.168.0.0/255.255.0.0"

!define PROTOCOL_ICMP_V4 1
!define PROTOCOL_TCP 6
!define PROTOCOL_UDP 17
!define SCOPE_ALL 0
!define SCOPE_LOCAL_SUBNET 1
!define SCOPE_CUSTOM 2
!define SCOPE_MAX 3
!define IP_VERSION_V4 0
!define IP_VERSION_ANY 2
!define DIRECTION_IN 1
!define PROFILE_ALL 7
!define ACTION_ALLOW 1
!define ICMP_INBOUND_ECHO_REQUEST 8
!define FIREWALL_RESULT_SUCCESS 0
!define ERROR_INVALID_PARAMETER 87
!define ERROR_NOT_FOUND 1168

Var TestDir
Var TestApplication
Var TestApplicationOtherCase
Var OriginalValue
Var ChangedValue

Section "Tests"
  ${TestBegin}

  Call TestAdministrator
  Call PrepareEnvironment
  Call TestInvalidInput
  Call TestReadOnlyQueries
  Call TestPorts
  Call TestApplications
  Call TestUnicodeApplicationPath
  Call TestAdvancedRules
  Call TestGlobalSettings
  Call TestErrorMessage
  Call CleanupEnvironment

  ${TestEnd}
SectionEnd

Function TestAdministrator
  ${TestCase} "Environment"

  UserInfo::GetAccountType
  Pop $0
  ${AssertEqualIgnoreCase} $0 "Admin" "test runs with administrator rights"
FunctionEnd

Function RemoveTestEntries
  SimpleFC::RemovePort "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  SimpleFC::RemovePort "${TEST_PORT}" "${PROTOCOL_UDP}"
  Pop $0
  SimpleFC::RemoveApplication "$TestApplication"
  Pop $0
  SimpleFC::AdvRemoveRule "${TEST_RULE_NAME}"
  Pop $0
  SimpleFC::AdvRemoveRule "${TEST_ICMP_RULE_NAME}"
  Pop $0
FunctionEnd

Function PrepareEnvironment
  SetShellVarContext all
  StrCpy $TestDir "$APPDATA\${TEST_DIRECTORY_NAME}"
  StrCpy $TestApplication "$TestDir\${TEST_APPLICATION_FILE}"
  StrCpy $TestApplicationOtherCase "$APPDATA\${TEST_DIRECTORY_NAME_OTHER_CASE}\${TEST_APPLICATION_FILE_OTHER_CASE}"

  RMDir /r "$TestDir"
  CreateDirectory "$TestDir"
  CopyFiles /SILENT "$EXEPATH" "$TestApplication"

  Call RemoveTestEntries
FunctionEnd

Function CleanupEnvironment
  Call RemoveTestEntries
  RMDir /r "$TestDir"
FunctionEnd

Function TestInvalidInput
  ${TestCase} "Invalid input"

  ${StackMarker}
  SimpleFC::AddPort "abc" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_ALL}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AddPort rejects a non-numeric port"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddPort "70000" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_ALL}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AddPort rejects a port above 65535"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddPort "${TEST_PORT}" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_MAX}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AddPort rejects scope ${SCOPE_MAX}"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddPort "${TEST_PORT}" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_CUSTOM}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AddPort rejects a custom scope without remote addresses"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddPort "${TEST_PORT}" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_ALL}" "${IP_VERSION_ANY}" "" "yes"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AddPort rejects a status other than 0 or 1"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::RemovePort "x" "${PROTOCOL_TCP}"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "RemovePort rejects a non-numeric port"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::IsPortAdded "x" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "87|0" "IsPortAdded rejects a non-numeric port"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::IsPortEnabled "${TEST_PORT}" "x"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "87|0" "IsPortEnabled rejects a non-numeric protocol"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::EnableDisablePort "${TEST_PORT}" "${PROTOCOL_TCP}" "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "EnableDisablePort rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddApplication "${TEST_APPLICATION_NAME}" "$TestApplication" "x" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AddApplication rejects a non-numeric scope"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::EnableDisableApplication "$TestApplication" "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "EnableDisableApplication rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::EnableDisableFirewall "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "EnableDisableFirewall rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowExceptionsNotAllowed "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowExceptionsNotAllowed rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::EnableDisableNotifications "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "EnableDisableNotifications rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::StartStopFirewallService "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "StartStopFirewallService rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpOutboundDestinationUnreachable "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpOutboundDestinationUnreachable rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpRedirect "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpRedirect rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpInboundEchoRequest "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpInboundEchoRequest rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpOutboundTimeExceeded "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpOutboundTimeExceeded rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpOutboundParameterProblem "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpOutboundParameterProblem rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpOutboundSourceQuench "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpOutboundSourceQuench rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpInboundRouterRequest "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpInboundRouterRequest rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpInboundTimestampRequest "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpInboundTimestampRequest rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpInboundMaskRequest "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpInboundMaskRequest rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AllowDisallowIcmpOutboundPacketTooBig "x"
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AllowDisallowIcmpOutboundPacketTooBig rejects an invalid status"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::IsIcmpTypeAllowed "x" "" "${ICMP_INBOUND_ECHO_REQUEST}"
  Pop $0
  Pop $1
  Pop $2
  ${AssertEqual} "$0|$1|$2" "87|0|0" "IsIcmpTypeAllowed rejects a non-numeric IP version"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AdvAddRule "${TEST_RULE_NAME}" "" "${PROTOCOL_TCP}" "5" "1" "${PROFILE_ALL}" "${ACTION_ALLOW}" "" "" "" "" "${RULE_PORT}" "" "" ""
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AdvAddRule rejects an invalid direction"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AdvAddRule "${TEST_RULE_NAME}" "" "${PROTOCOL_TCP}" "${DIRECTION_IN}" "1" "0" "${ACTION_ALLOW}" "" "" "" "" "${RULE_PORT}" "" "" ""
  Pop $0
  ${AssertEqual} $0 "${ERROR_INVALID_PARAMETER}" "AdvAddRule rejects an empty profile mask"
  ${AssertStackBalanced}

  SimpleFC::AdvExistsRule "${TEST_RULE_NAME}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "rejected AdvAddRule calls do not create a rule"
FunctionEnd

Function TestReadOnlyQueries
  ${TestCase} "Read-only queries"

  ${StackMarker}
  SimpleFC::IsFirewallEnabled
  Pop $0
  Pop $1
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "IsFirewallEnabled succeeds"
  ${AssertBoolean} $1 "IsFirewallEnabled returns 0 or 1"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AreExceptionsNotAllowed
  Pop $0
  Pop $1
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AreExceptionsNotAllowed succeeds"
  ${AssertBoolean} $1 "AreExceptionsNotAllowed returns 0 or 1"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AreNotificationsEnabled
  Pop $0
  Pop $1
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AreNotificationsEnabled succeeds"
  ${AssertBoolean} $1 "AreNotificationsEnabled returns 0 or 1"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::IsFirewallServiceRunning
  Pop $0
  Pop $1
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "IsFirewallServiceRunning succeeds"
  ${AssertEqual} $1 "1" "the firewall service is running"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::IsIcmpTypeAllowed "${IP_VERSION_V4}" "" "${ICMP_INBOUND_ECHO_REQUEST}"
  Pop $0
  Pop $1
  Pop $2
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "IsIcmpTypeAllowed succeeds"
  ${AssertBoolean} $1 "IsIcmpTypeAllowed returns restricted as 0 or 1"
  ${AssertBoolean} $2 "IsIcmpTypeAllowed returns allowed as 0 or 1"
  ${AssertStackBalanced}
FunctionEnd

Function TestPorts
  ${TestCase} "Ports"

  ${StackMarker}
  SimpleFC::IsPortAdded "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsPortAdded reports a port that is not added"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddPort "${TEST_PORT}" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_ALL}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AddPort adds a TCP port"
  ${AssertStackBalanced}

  SimpleFC::IsPortAdded "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsPortAdded finds the TCP port"

  SimpleFC::IsPortAdded "${TEST_PORT}" "${PROTOCOL_UDP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsPortAdded distinguishes the protocol"

  ${StackMarker}
  SimpleFC::IsPortEnabled "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsPortEnabled reports the enabled port"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::EnableDisablePort "${TEST_PORT}" "${PROTOCOL_TCP}" "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisablePort disables the port"
  ${AssertStackBalanced}

  SimpleFC::IsPortEnabled "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsPortEnabled reports the disabled port"

  SimpleFC::EnableDisablePort "${TEST_PORT}" "${PROTOCOL_TCP}" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisablePort enables the port again"

  SimpleFC::IsPortEnabled "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsPortEnabled reports the enabled port again"

  SimpleFC::EnableDisablePort "${MISSING_PORT}" "${PROTOCOL_TCP}" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_NOT_FOUND}" "EnableDisablePort reports a port that does not exist"

  ${StackMarker}
  SimpleFC::RemovePort "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RemovePort removes the port"
  ${AssertStackBalanced}

  SimpleFC::IsPortAdded "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsPortAdded no longer finds the removed port"

  SimpleFC::AddPort "${TEST_PORT}" "${TEST_PORT_NAME}" "${PROTOCOL_UDP}" "${SCOPE_CUSTOM}" "${IP_VERSION_ANY}" "${CUSTOM_REMOTE_ADDRESSES}" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AddPort adds a UDP port with custom remote addresses"

  SimpleFC::IsPortAdded "${TEST_PORT}" "${PROTOCOL_UDP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsPortAdded finds the UDP port"

  SimpleFC::RemovePort "${TEST_PORT}" "${PROTOCOL_UDP}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RemovePort removes the UDP port"

  SimpleFC::AddPort "${TEST_PORT}" "${TEST_PORT_NAME}" "${PROTOCOL_TCP}" "${SCOPE_LOCAL_SUBNET}" "${IP_VERSION_ANY}" "" "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AddPort adds a disabled port for the local subnet"

  SimpleFC::IsPortEnabled "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsPortEnabled reports the port added as disabled"

  SimpleFC::RemovePort "${TEST_PORT}" "${PROTOCOL_TCP}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RemovePort removes the local subnet port"
FunctionEnd

Function TestApplications
  ${TestCase} "Applications"

  ${StackMarker}
  SimpleFC::IsApplicationAdded "$TestApplication"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsApplicationAdded reports an application that is not added"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AddApplication "${TEST_APPLICATION_NAME}" "$TestApplication" "${SCOPE_ALL}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AddApplication adds the application"
  ${AssertStackBalanced}

  SimpleFC::IsApplicationAdded "$TestApplication"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsApplicationAdded finds the application"

  SimpleFC::IsApplicationAdded "$TestApplicationOtherCase"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsApplicationAdded ignores the case of the path"

  ${StackMarker}
  SimpleFC::IsApplicationEnabled "$TestApplication"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsApplicationEnabled reports the enabled application"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::EnableDisableApplication "$TestApplication" "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisableApplication disables the application"
  ${AssertStackBalanced}

  SimpleFC::IsApplicationEnabled "$TestApplication"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsApplicationEnabled reports the disabled application"

  SimpleFC::EnableDisableApplication "$TestApplication" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisableApplication enables the application again"

  SimpleFC::EnableDisableApplication "$TestDir\${MISSING_APPLICATION_FILE}" "1"
  Pop $0
  ${AssertEqual} $0 "${ERROR_NOT_FOUND}" "EnableDisableApplication reports an application that is not added"

  ${StackMarker}
  SimpleFC::RemoveApplication "$TestApplication"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RemoveApplication removes the application"
  ${AssertStackBalanced}

  SimpleFC::IsApplicationAdded "$TestApplication"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "IsApplicationAdded no longer finds the removed application"

  SimpleFC::AddApplication "${TEST_APPLICATION_NAME}" "$TestApplication" "${SCOPE_CUSTOM}" "${IP_VERSION_ANY}" "${CUSTOM_REMOTE_ADDRESSES}" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AddApplication adds the application with custom remote addresses"

  SimpleFC::RemoveApplication "$TestApplication"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RemoveApplication removes the application with custom remote addresses"
FunctionEnd

Function TestUnicodeApplicationPath
  ${TestCase} "Unicode application path"

!if ${UNICODE_BUILD} == 1
  CreateDirectory "$TestDir\${UNICODE_DIRECTORY_NAME}"
  CopyFiles /SILENT "$EXEPATH" "$TestDir\${UNICODE_DIRECTORY_NAME}\${TEST_APPLICATION_FILE}"

  SimpleFC::AddApplication "${TEST_APPLICATION_NAME}" "$TestDir\${UNICODE_DIRECTORY_NAME}\${TEST_APPLICATION_FILE}" "${SCOPE_ALL}" "${IP_VERSION_ANY}" "" "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AddApplication adds an application with umlauts in the path"

  SimpleFC::IsApplicationAdded "$TestDir\${UNICODE_DIRECTORY_NAME_OTHER_CASE}\${TEST_APPLICATION_FILE}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "IsApplicationAdded ignores the case of umlauts in the path"

  SimpleFC::RemoveApplication "$TestDir\${UNICODE_DIRECTORY_NAME}\${TEST_APPLICATION_FILE}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RemoveApplication removes the application with umlauts in the path"
!else
  ${TestSkip} "paths with umlauts are only tested with the Unicode plugin"
!endif
FunctionEnd

Function TestAdvancedRules
  ${TestCase} "Advanced rules"

  ${StackMarker}
  SimpleFC::AdvExistsRule "${TEST_RULE_NAME}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "AdvExistsRule reports a rule that does not exist"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AdvAddRule "${TEST_RULE_NAME}" "SimpleFC test rule" "${PROTOCOL_TCP}" "${DIRECTION_IN}" "1" "${PROFILE_ALL}" "${ACTION_ALLOW}" "" "" "" "" "${RULE_PORT}" "" "" ""
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AdvAddRule adds a TCP rule"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::AdvExistsRule "${TEST_RULE_NAME}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "AdvExistsRule finds the rule"
  ${AssertStackBalanced}

  SimpleFC::AdvExistsRule "${TEST_RULE_NAME_OTHER_CASE}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "AdvExistsRule ignores the case of the rule name"

  SimpleFC::AdvAddRule "${TEST_RULE_NAME}" "SimpleFC test rule" "${PROTOCOL_UDP}" "${DIRECTION_IN}" "1" "${PROFILE_ALL}" "${ACTION_ALLOW}" "" "" "" "" "${RULE_PORT}" "" "" ""
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AdvAddRule adds a second rule with the same name"

  ${StackMarker}
  SimpleFC::AdvRemoveRule "${TEST_RULE_NAME}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AdvRemoveRule removes the rules"
  ${AssertStackBalanced}

  SimpleFC::AdvExistsRule "${TEST_RULE_NAME}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|0" "AdvRemoveRule removed all rules with the same name"

  SimpleFC::AdvRemoveRule "${MISSING_RULE_NAME}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AdvRemoveRule succeeds for a rule that does not exist"

  SimpleFC::AdvAddRule "${TEST_ICMP_RULE_NAME}" "SimpleFC test ICMP rule" "${PROTOCOL_ICMP_V4}" "${DIRECTION_IN}" "1" "${PROFILE_ALL}" "${ACTION_ALLOW}" "" "" "8:0" "" "" "" "" ""
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AdvAddRule adds an ICMP rule"

  SimpleFC::AdvExistsRule "${TEST_ICMP_RULE_NAME}"
  Pop $0
  Pop $1
  ${AssertEqual} "$0|$1" "0|1" "AdvExistsRule finds the ICMP rule"

  SimpleFC::AdvRemoveRule "${TEST_ICMP_RULE_NAME}"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AdvRemoveRule removes the ICMP rule"
FunctionEnd

Function TestErrorMessage
  ${TestCase} "GetErrorMessage"

  ${StackMarker}
  SimpleFC::GetErrorMessage "${ERROR_INVALID_PARAMETER}"
  Pop $0
  ${AssertNotEqual} $0 "" "GetErrorMessage returns a text for a Windows error code"
  ${AssertStackBalanced}

  ${StackMarker}
  SimpleFC::GetErrorMessage "abc"
  Pop $0
  ${AssertEqual} $0 "" "GetErrorMessage returns an empty text for a non-numeric error code"
  ${AssertStackBalanced}

  SimpleFC::EnableDisablePort "${MISSING_PORT}" "${PROTOCOL_TCP}" "1"
  Pop $0
  SimpleFC::GetErrorMessage "$0"
  Pop $1
  ${AssertNotEqual} $1 "" "GetErrorMessage explains the error code of a failed call"
FunctionEnd
Function TestToggleSetting
  ${If} $OriginalValue == "1"
    StrCpy $ChangedValue "0"
  ${Else}
    StrCpy $ChangedValue "1"
  ${EndIf}
FunctionEnd

Function TestGlobalSettings
  ${TestCase} "Global firewall settings"

  ${If} $TestDestructive != 1
    ${TestSkip} "global settings change the whole firewall and only run with /DESTRUCTIVE"
    Return
  ${EndIf}

  SimpleFC::AreNotificationsEnabled
  Pop $0
  Pop $OriginalValue
  Call TestToggleSetting

  ${StackMarker}
  SimpleFC::EnableDisableNotifications "$ChangedValue"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisableNotifications changes the setting"
  ${AssertStackBalanced}

  SimpleFC::AreNotificationsEnabled
  Pop $0
  Pop $1
  ${AssertEqual} $1 "$ChangedValue" "AreNotificationsEnabled returns the changed setting"

  SimpleFC::EnableDisableNotifications "$OriginalValue"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisableNotifications restores the setting"

  SimpleFC::AreExceptionsNotAllowed
  Pop $0
  Pop $OriginalValue
  Call TestToggleSetting

  ${StackMarker}
  SimpleFC::AllowDisallowExceptionsNotAllowed "$ChangedValue"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowExceptionsNotAllowed changes the setting"
  ${AssertStackBalanced}

  SimpleFC::AreExceptionsNotAllowed
  Pop $0
  Pop $1
  ${AssertEqual} $1 "$ChangedValue" "AreExceptionsNotAllowed returns the changed setting"

  SimpleFC::AllowDisallowExceptionsNotAllowed "$OriginalValue"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowExceptionsNotAllowed restores the setting"

  ${StackMarker}
  SimpleFC::EnableDisableFirewall "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisableFirewall disables the firewall"
  ${AssertStackBalanced}

  SimpleFC::IsFirewallEnabled
  Pop $0
  Pop $1
  ${AssertEqual} $1 "0" "IsFirewallEnabled reports the disabled firewall"

  SimpleFC::EnableDisableFirewall "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "EnableDisableFirewall enables the firewall"

  SimpleFC::IsFirewallEnabled
  Pop $0
  Pop $1
  ${AssertEqual} $1 "1" "IsFirewallEnabled reports the enabled firewall"

  ${StackMarker}
  SimpleFC::StartStopFirewallService "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "StartStopFirewallService succeeds when the service already runs"
  ${AssertStackBalanced}

  SimpleFC::AllowDisallowIcmpOutboundDestinationUnreachable "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpOutboundDestinationUnreachable succeeds"

  SimpleFC::AllowDisallowIcmpRedirect "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpRedirect succeeds"

  SimpleFC::AllowDisallowIcmpInboundEchoRequest "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpInboundEchoRequest succeeds"

  SimpleFC::AllowDisallowIcmpOutboundTimeExceeded "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpOutboundTimeExceeded succeeds"

  SimpleFC::AllowDisallowIcmpOutboundParameterProblem "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpOutboundParameterProblem succeeds"

  SimpleFC::AllowDisallowIcmpOutboundSourceQuench "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpOutboundSourceQuench succeeds"

  SimpleFC::AllowDisallowIcmpInboundRouterRequest "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpInboundRouterRequest succeeds"

  SimpleFC::AllowDisallowIcmpInboundTimestampRequest "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpInboundTimestampRequest succeeds"

  SimpleFC::AllowDisallowIcmpInboundMaskRequest "0"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpInboundMaskRequest succeeds"

  SimpleFC::AllowDisallowIcmpOutboundPacketTooBig "1"
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "AllowDisallowIcmpOutboundPacketTooBig succeeds"

  ${StackMarker}
  SimpleFC::RestoreDefaults
  Pop $0
  ${AssertEqual} $0 "${FIREWALL_RESULT_SUCCESS}" "RestoreDefaults resets the firewall"
  ${AssertStackBalanced}
FunctionEnd
