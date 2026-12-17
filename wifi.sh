#! /bin/bash

get_networks(){
    local getnetworks

    getnetworks=$(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list)
    netdetails=$(awk -F ':' '$2 !== "" {ssid=$2 signal=$3 security=$4
                            if(!(ssid in best) || signal > best[ssid]){
                                best[ssid] = signal
                                network_info[ssid] = signal " " security}}
                            END {
                                for (ssid in network_info){
                                    print ssid "|" network_info[ssid]}
                                }' <<< "$getnetworks" | sort )
    networks=$(cut -d '|' -f 1 <<< "$netdetails")
    current_ssid=$(awk -F ':' '$1=="*" {print $2}' <<< "$getnetworks")
}

get_networks

if [[ -z "$networks" ]]; then
    echo "No Networks Found"
    exit 1
fi


