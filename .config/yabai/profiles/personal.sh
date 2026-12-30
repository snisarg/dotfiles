#!/usr/bin/env sh
# shellcheck disable=SC2034 # routing_ready is consumed by the sourcing .yabairc

# Personal laptop Space bindings.
personal_messaging_apps='Messages|.*WhatsApp|Telegram( Lite)?'
personal_messaging_space=chrome-10
extra_dev_apps='UTM|Docker Desktop|Ollama|Warp'
extra_planning_apps='Keep|Reminders|Notion'
github_desktop_space=code-workbench
t3_code_space=code-workbench
muse_space=mail

bind_profile_spaces() {
    label_space_by_uuid trading 2622AB54-CBD1-4440-A50A-D0ACF8748412 || routing_ready=false
    label_space_by_uuid coding 14DCFF68-C83C-4940-8F97-748EF17B4A7D || routing_ready=false
    label_space_by_uuid code-workbench 9C538986-7045-4C25-B096-98CC0AF9BC27 || routing_ready=false
    label_space_by_uuid chatgpt 6F5094D3-CB3C-442D-B6E2-B44CCA78276C || routing_ready=false
    label_space_by_uuid chrome-4 07EE4B51-4DDA-4411-843F-F79927F65574 || routing_ready=false
    label_space_by_uuid chrome-5 1BC8B667-0240-4FD1-A58D-6D6A3A3D277E || routing_ready=false
    label_space_by_uuid chrome-6 A2285501-7542-4B8E-93D8-B3397EA304B3 || routing_ready=false
    label_space_by_uuid chrome-10 CC3D8721-A4F5-42F3-B806-E2F43D09640A || routing_ready=false
    label_space_by_uuid mail 6CACBCD0-93DF-4DD6-8D40-A927250647E8 || routing_ready=false
    label_space_by_uuid planning 942E45A9-4624-4E84-AB69-03074829DEDB || routing_ready=false
    label_space_by_uuid personal-comms 4D41BD16-8A86-4171-A843-035A1FB5E888 || routing_ready=false
}
