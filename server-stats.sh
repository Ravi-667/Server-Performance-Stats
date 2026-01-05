#!/bin/bash

# Server Performance Stats Script
# specific goals: Total CPU, Memory, Disk usage, Top 5 CPU/Mem processes
# Stretch: OS version, Uptime, Load Avg, Logged-in users, Failed logins

echo "========================================================="
echo "server-stats.sh: Server Performance Statistics Analysis"
echo "========================================================="
echo ""

# 1. Total CPU Usage
# Calculation method: Read /proc/stat
calculate_cpu_usage() {
    # Get the first line with aggregate 'cpu' stats
    cpu_line=$(grep '^cpu ' /proc/stat)
    
    # Read columns: user, nice, system, idle, iowait, irq, softirq, steal
    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice <<< "$cpu_line"

    # Total CPU time = sum of all columns
    # Idle CPU time = idle + iowait
    # Usage = 100 * (Total - Idle) / Total
    # Note: To get accurate "current" usage, we usually need two samples. 
    # Taking a simpler approach using 'top' for instant snapshot if preferred, 
    # but /proc/stat snapshot gives usage 'since boot' or we can do a 1-second sample manually.
    # Let's do a 1-second sample for better accuracy than "since boot".
    
    prev_total=0
    prev_idle=0
    
    # Sample 1
    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice <<< "$(grep '^cpu ' /proc/stat)"
    prev_total=$((user + nice + system + idle + iowait + irq + softirq + steal))
    prev_idle=$((idle + iowait))
    
    sleep 1
    
    # Sample 2
    read -r cpu user nice system idle iowait irq softirq steal guest guest_nice <<< "$(grep '^cpu ' /proc/stat)"
    total=$((user + nice + system + idle + iowait + irq + softirq + steal))
    idle_val=$((idle + iowait))
    
    diff_total=$((total - prev_total))
    diff_idle=$((idle_val - prev_idle))
    
    # Avoid division by zero
    if [ $diff_total -eq 0 ]; then
        cpu_usage=0
    else
        cpu_usage=$((100 * (diff_total - diff_idle) / diff_total))
    fi
    
    echo "--------------------------------------"
    echo "1. Total CPU Usage"
    echo "--------------------------------------"
    echo "CPU Usage: $cpu_usage%"
    echo ""
}

# 2. Total Memory Usage
calculate_memory_usage() {
    echo "--------------------------------------"
    echo "2. Total Memory Usage"
    echo "--------------------------------------"
    free -h | awk 'NR==2{printf "Used: %s\nFree: %s\nTotal: %s\nPercentage Used: %.2f%%\n", $3, $4, $2, $3/$2 * 100.0}'
    echo ""
}

# 3. Total Disk Usage
calculate_disk_usage() {
    echo "--------------------------------------"
    echo "3. Total Disk Usage"
    echo "--------------------------------------"
    # Show usage for mounted filesystems, filtering out tmpfs/udev for clarity usually desirable, 
    # but requirement just says "Total disk usage". 'df -h' is standard.
    # Identifying root partition specifically:
    
    df -h --total | awk '$1 == "total" || NR==1 {print $0}'
    echo ""
    echo "Detail for Root (/):"
    df -h / | awk 'NR==2 {printf "Used: %s | Free: %s | Usage: %s\n", $3, $4, $5}'
    echo ""
}

# 4. Top 5 Processes by CPU Usage
get_top_cpu_processes() {
    echo "--------------------------------------"
    echo "4. Top 5 Processes by CPU Usage"
    echo "--------------------------------------"
    ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%cpu | head -n 6
    echo ""
}

# 5. Top 5 Processes by Memory Usage
get_top_mem_processes() {
    echo "--------------------------------------"
    echo "5. Top 5 Processes by Memory Usage"
    echo "--------------------------------------"
    ps -eo pid,ppid,cmd,%mem,%cpu --sort=-%mem | head -n 6
    echo ""
}

# 6. Stretch Goals
get_system_info() {
    echo "--------------------------------------"
    echo "6. Extra System Stats"
    echo "--------------------------------------"
    
    # OS Version
    echo -n "OS Version: "
    if [ -f /etc/os-release ]; then
        grep PRETTY_NAME /etc/os-release | cut -d'"' -f2
    else
        uname -sr
    fi
    
    # Uptime
    echo "Uptime: $(uptime -p)"
    
    # Load Average
    echo "Load Average: $(cat /proc/loadavg | awk '{print $1, $2, $3}')"
    
    # Logged In Users
    echo "Logged In Users Count: $(who | wc -l)"
    echo "Logged In Users: $(who | awk '{print $1}' | sort | uniq | tr '\n' ' ')"
    echo ""
    
    # Failed Login Attempts
    # Note: Requires access to logs. Usually needs sudo.
    echo "Failed Login Attempts (may require sudo):"
    if [ -f /var/log/auth.log ]; then
        grep "Failed password" /var/log/auth.log | wc -l
    elif [ -f /var/log/secure ]; then
        grep "Failed password" /var/log/secure | wc -l
    else
        echo "Log file not found (checked /var/log/auth.log and /var/log/secure)"
    fi
    echo ""
}

# Execute Functions
calculate_cpu_usage
calculate_memory_usage
calculate_disk_usage
get_top_cpu_processes
get_top_mem_processes
get_system_info

echo "========================================================="
echo "Analysis Complete"
echo "========================================================="
