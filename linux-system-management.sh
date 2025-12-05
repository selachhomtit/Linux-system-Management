#!/bin/bash
# Linux System Management Tool
# Features:
# 1. System Information
# 2. User Management (Create, Update password, Delete)
# 3. Group Management (Create, Update name, Delete, Add user to group)

# Ensure script is run as sudo
if [ "$EUID" -ne 0 ]; then
    echo -e "\e[31m[ERROR] This script must be run with sudo permission!\e[0m"
    exit 1
fi

# ===== COLOR =====
GREEN="\e[32m"
CYAN="\e[36m"
YELLOW="\e[33m"
RED="\e[31m"
BLUE="\e[34m"
RESET="\e[0m"

pause() {
    read -p "Press Enter to continue..."
}

# ===== SYSTEM INFORMATION =====
system_info() {
    clear
    echo -e "${GREEN}============== System Information ==============${RESET}"
    
    echo -e "${YELLOW}Hostname:${RESET} $(hostname)"
    echo -e "${YELLOW}Uptime:${RESET} $(uptime -p)"
    echo

    echo -e "${CYAN}--- CPU Info ---${RESET}"
    lscpu | grep "Model name"
    echo

    echo -e "${CYAN}--- Memory Info ---${RESET}"
    free -h
    echo

    echo -e "${CYAN}--- Disk Info ---${RESET}"
    df -h
    echo

    echo -e "${CYAN}--- Active Logged Users ---${RESET}"
    who
    echo

    echo -e "${GREEN}============== User Accounts ==============${RESET}"
    cut -d: -f1 /etc/passwd
    echo -e "${YELLOW}Total Users:${RESET} $(cut -d: -f1 /etc/passwd | wc -l)"
    echo

    echo -e "${GREEN}============== Groups List ==============${RESET}"
    cut -d: -f1 /etc/group
    echo -e "${YELLOW}Total Groups:${RESET} $(cut -d: -f1 /etc/group | wc -l)"
    echo

    echo -e "${GREEN}=========== Users in Each Group ===========${RESET}"
    while IFS=: read -r group_name _ gid members; do
        echo -e "${CYAN}${group_name} (${gid}) :${RESET} ${members:-No members}"
    done < /etc/group

    echo -e "${GREEN}===========================================${RESET}"
    pause
}

# ===== USER MANAGEMENT =====
user_management() {
    while true; do
        clear
        echo -e "${CYAN}========= User Management =========${RESET}"
        echo -e "1. ${GREEN}Create User${RESET}"
        echo -e "2. ${YELLOW}Update User Password${RESET}"
        echo -e "3. ${RED}Delete User${RESET}"
        echo -e "0. Back"
        echo -n "[+] Insert option: "
        read opt

        case $opt in
        1)
            read -p "Enter new username: " username
            useradd -m "$username"
            passwd "$username"
            echo -e "${GREEN}User created successfully!${RESET}"
            pause
            ;;
        2)
            read -p "Enter username: " username
            passwd "$username"
            echo -e "${GREEN}Password updated!${RESET}"
            pause
            ;;
        3)
            read -p "Enter username to delete: " username
            userdel -r "$username"
            echo -e "${RED}User deleted!${RESET}"
            pause
            ;;
        0) break ;;
        *)
            echo -e "${RED}Invalid option!${RESET}"
            pause ;;
        esac
    done
}

# ===== GROUP MANAGEMENT =====
group_management() {
    while true; do
        clear
        echo -e "${CYAN}========= Group Management =========${RESET}"
        echo -e "1. ${GREEN}Create Group${RESET}"
        echo -e "2. ${YELLOW}Rename Group${RESET}"
        echo -e "3. ${RED}Delete Group${RESET}"
        echo -e "4. ${BLUE}Add User to Group${RESET}"
        echo -e "0. Back"
        echo -n "[+] Insert option: "
        read opt

        case $opt in
        1)
            read -p "Enter new group name: " group
            groupadd "$group"
            echo -e "${GREEN}Group created!${RESET}"
            pause
            ;;
        2)
            read -p "Enter old group name: " old
            read -p "Enter new group name: " new
            groupmod -n "$new" "$old"
            echo -e "${GREEN}Group renamed!${RESET}"
            pause
            ;;
        3)
            read -p "Enter group name to delete: " group
            groupdel "$group"
            echo -e "${RED}Group deleted!${RESET}"
            pause
            ;;
        4)
            read -p "Enter username: " username
            read -p "Enter group name: " group
            usermod -aG "$group" "$username"
            echo -e "${GREEN}User added to group!${RESET}"
            pause
            ;;
        0) break ;;
        *)
            echo -e "${RED}Invalid option!${RESET}"
            pause ;;
        esac
    done
}

# ===== MAIN MENU =====
while true; do
    clear
    echo -e "${GREEN}===================================${RESET}"
    echo -e "${GREEN}      Linux System Management       ${RESET}"
    echo -e "${GREEN}===================================${RESET}"
    echo -e "1. ${CYAN}System Information${RESET}"
    echo -e "2. ${CYAN}User Management${RESET}"
    echo -e "3. ${CYAN}Group Management${RESET}"
    echo -e "0. Exit"
    echo -n "[+] Insert option: "
    read option

    case $option in
    1) system_info ;;
    2) user_management ;;
    3) group_management ;;
    0)
        echo -e "${YELLOW}Exiting...${RESET}"
        exit 0
        ;;
    *)
        echo -e "${RED}Invalid option!${RESET}"
        pause ;;
    esac
done

