#!/bin/bash

# Cyber Converge - Active Response IP Blocking Script
# Author: Md. Alif
# Description: Automatically block malicious IPs using iptables
#
# This script is called by Wazuh when a rule triggers active response
# Usage: ip-block.sh <action> <user> <ip> <alert_id> <rule_id>

# Get action and IP address from Wazuh
ACTION=$1      
USERNAME=$2    
IP=$3          
ALERTID=$4     
RULEID=$5      


LOG_FILE="/var/ossec/logs/active-responses.log"


log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}


validate_ip() {
    if [[ $1 =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]]; then
        return 0
    else
        return 1
    fi
}


add_block() {
    local ip=$1
    
    
    if ! validate_ip "$ip"; then
        log_message "ERROR: Invalid IP address format: $ip"
        exit 1
    fi
    
    
    if iptables -L INPUT -n | grep -q "$ip"; then
        log_message "INFO: IP $ip is already blocked"
        exit 0
    fi
    
    
    iptables -I INPUT -s "$ip" -j DROP
    
    if [ $? -eq 0 ]; then
        log_message "SUCCESS: Blocked IP $ip (Alert: $ALERTID, Rule: $RULEID)"
        
       
        logger -t wazuh-active-response "Blocked malicious IP: $ip (Rule: $RULEID)"
        
       
    else
        log_message "ERROR: Failed to block IP $ip"
        exit 1
    fi
}


remove_block() {
    local ip=$1
    
    
    if ! validate_ip "$ip"; then
        log_message "ERROR: Invalid IP address format: $ip"
        exit 1
    fi
    
    
    if ! iptables -L INPUT -n | grep -q "$ip"; then
        log_message "INFO: IP $ip is not in block list"
        exit 0
    fi
    
  
    iptables -D INPUT -s "$ip" -j DROP
    
    if [ $? -eq 0 ]; then
        log_message "SUCCESS: Unblocked IP $ip"
        logger -t wazuh-active-response "Unblocked IP: $ip"
    else
        log_message "ERROR: Failed to unblock IP $ip"
        exit 1
    fi
}


list_blocks() {
    log_message "INFO: Listing all blocked IPs"
    iptables -L INPUT -n | grep DROP | awk '{print $4}' >> "$LOG_FILE"
}


case "$ACTION" in
    add)
        if [ -z "$IP" ] || [ "$IP" = "-" ]; then
            log_message "ERROR: No IP address provided for blocking"
            exit 1
        fi
        
       
        if [[ $IP =~ ^127\. ]] || [[ $IP =~ ^192\.168\. ]] || [[ $IP =~ ^10\. ]] || [[ $IP =~ ^172\.(1[6-9]|2[0-9]|3[0-1])\. ]]; then
            log_message "WARNING: Refusing to block private/local IP: $IP"
            exit 0
        fi
        
        add_block "$IP"
        ;;
        
    delete)
        if [ -z "$IP" ] || [ "$IP" = "-" ]; then
            log_message "ERROR: No IP address provided for unblocking"
            exit 1
        fi
        remove_block "$IP"
        ;;
        
    *)
        log_message "ERROR: Invalid action: $ACTION (use 'add' or 'delete')"
        exit 1
        ;;
esac

exit 0
