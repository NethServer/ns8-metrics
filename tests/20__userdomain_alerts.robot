*** Settings ***
Documentation    Built-in user domain alert rules are written and loaded by Prometheus.
Library          SSHLibrary

*** Variables ***
${MID}         metrics1
${PROM_API}    http://127.0.0.1:9091/prometheus/api/v1

*** Test Cases ***
Rule file exists
    ${out} =    Run Command    runagent -m ${MID} test -s rules.d/userdomains.yml && echo ok
    Should Be Equal    ${out}    ok

Prometheus loads the user domain alerts
    Wait Until Keyword Succeeds    60s    3s    Alerts Should Be Loaded

*** Keywords ***
Alerts Should Be Loaded
    ${out} =    Run Command    curl -fsS --max-time 5 ${PROM_API}/rules
    FOR    ${name}    IN    UserDomainProviderDown    UserDomainDown    UserDomainProbeStale
        Should Contain    ${out}    "name":"${name}"
    END
    Should Match Regexp    ${out}    "name":"UserDomainDown"[^}]*?"duration":600
    Should Match Regexp    ${out}    "name":"UserDomainProviderDown"[^}]*?"duration":600

Run Command
    [Arguments]    ${command}
    ${output}    ${stderr}    ${rc} =    Execute Command    ${command}
    ...    return_stderr=${True}    return_rc=${True}    timeout=15s
    Should Be Equal As Integers    ${rc}    0    ${output}\n${stderr}
    RETURN    ${output.strip()}
