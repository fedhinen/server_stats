#!/bin/bash

cpu_idle=$(top -b -n 1 | grep "Cpu(s)" | awk -F',' '{print $4}' | awk '{print $1}')
cpu_usage=$(echo "100 - $cpu_idle" | bc)
mem_info=$(free -m | grep Mem)
mem_total=$(echo "$mem_info" | awk '{print $2}')
mem_used=$(echo "$mem_info" | awk '{print $3}')
mem_free=$(echo "$mem_info" | awk '{print $7}')
pmem_used=$(echo "scale=2; ($mem_used / $mem_total) * 100" | bc)
pmem_free=$(echo "scale=2; 100 - $pmem_used" | bc)

disk_info=$(df -h / | tail -n 1)
disk_total=$(echo "$disk_info" | awk '{print $2}' | sed 's/G//')
disk_used=$(echo "$disk_info" | awk '{print $3}' | sed 's/G//')
pdisk_used=$(echo "scale=2; ($disk_used / $disk_total) * 100" | bc)
pdisk_free=$(echo "scale=2; 100 - $pdisk_used" | bc)

top_cpu=$(ps -eo pcpu,pid,user,comm --no-headers | sort -rn | head -n 5)
top_mem=$(ps -eo pmem,pid,user,comm --no-headers | sort -rn | head -n 5)

linux_version=$(uname -r)
cpu_arch=$(uname -m)
distro_name=$(cat /etc/os-release | grep ^NAME | awk -F '=' '{print $2}' | sed 's/\"//g')
uptime=$(uptime -p | sed 's/up //g')

echo "[-] System stats"

echo "Distribution: ${distro_name}"
echo "Linux version: ${linux_version}"
echo "CPU architecture: ${cpu_arch}"
echo "Uptime: ${uptime}"

echo -e "\n"
echo "[-] CPU usage"
echo "Total CPU usage: ${cpu_usage}%"

echo -e "\n"
echo "[-] Memory usage"
echo "Memory: ${pmem_used}% used, ${pmem_free}% free"

echo -e "\n"
echo "[-] Disk usage"
echo "Disk: ${pdisk_used}% used, ${pdisk_free}% free"

echo -e "\n"
echo "[-] Top CPU usage"
while read line; do
    proc_pcpu=$(echo "$line" | awk '{print $1}')
    proc_pid=$(echo "$line" | awk '{print $2}')
    proc_user=$(echo "$line" | awk '{print $3}')
    proc_info=$(echo "$line" | awk '{print $4}')

    echo "[+] Process: ${proc_info} (pid: ${proc_pid}) (user: ${proc_user}) (cpu: ${proc_pcpu}%)"
done <<< "$top_cpu"

echo -e "\n"
echo "[-] Top memory usage"
while read line; do
    proc_pmem=$(echo "$line" | awk '{print $1}')
    proc_pid=$(echo "$line" | awk '{print $2}')
    proc_user=$(echo "$line" | awk '{print $3}')
    proc_info=$(echo "$line" | awk '{print $4}')

    echo "[+] Process: ${proc_info} (pid: ${proc_pid}) (user: ${proc_user}) (mem: ${proc_pmem}%)"
done <<< "$top_mem"
