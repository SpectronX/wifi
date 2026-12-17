#! /bin/bash

get_networks(){
    local getnetworks

    getnetworks=$(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list)
    netdetails=$(awk -F ':' '$2 != "" { ssid=$2
                                        signal=$3 + 0
                                        security=$4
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

while true; do
    clear
    mapfile -t available <<< "$networks"
    mapfile -t network_details < <(cut -d '|' -f 2- <<< "$netdetails")
    available+=("Refresh Networks")
    available+=("Exit")

    printf "%-5s %-25s %-12s %-12s\n" \
    "No." "SSID" "SIGNAL" "SECURITY"

    printf '%s\n' "-------------------------------------------------------------"

    for i in "${!available[@]}"; do
        if ((i < ${#network_details[@]})); then
        read -r signal security <<< "${network_details[i]}"
            printf "%-5s %-25s %-12s %-12s\n" \
            "$((i + 1))" \
            "${available[i]}" \
            "${signal}%" \
            "$security"
        fi
    done
    printf "\n%d) Refresh Networks\n" "$((${#network_details[@]} + 1))"
    printf "%d) Exit\n" "$((${#network_details[@]} + 2))"

    read -rp "Select an option: " selection

    if [[ "$selection" =~ ^[0-9]+$ ]] && (( selection >= 1 && selection <= ${#available[@]} )); then

        choice="${available[selection-1]}"

        if [[ "$choice" == "Refresh Networks" ]]; then
            get_networks
            if [[ -z "$networks" ]]; then
                echo "No Networks Found"
            fi
        elif [[ "${choice,,}" == "exit" ]]; then
            echo "Exiting WiFi Manager..."
            break
        elif [[ "$choice" == "$current_ssid" ]]; then
            echo "Already Connected"
        else
            echo "You selected: $choice"
            echo "Connecting..."
            if nmcli --ask device wifi connect "$choice"; then
                echo "Connection Successful"
                break
            else
                echo "Connection Unsuccessful"
            fi
        fi
    else
        echo "Invalid Selection"
    fi
done
