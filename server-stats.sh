#!/bin/bash

cpu_usage=$(top -b -n 1 | grep Cpu | awk -F ' ' '{print $2} {print $4} {print $8}' | tr ' ' '\n')
mem_usage=$(free -m | grep Mem: | awk -F ' ' '{print $2} {print $3} {print $7}')
disk_usage=$(df -h | head -n 2 | tail -n 1 | awk -F ' ' '{print $2} {print $3} {print $4}' | sed 's/G//g')
top_cpu=$(ps -eo %cpu,pid,user,comm --sort=-%cpu --no-headers | head -n 5)
top_mem=$(ps -eo %mem,pid,user,comm --sort=-%mem --no-headers | head -n 5)
linux_version=$(uname -r)
cpu_arch=$(uname -m)
distro_name=$(cat /etc/os-release | grep NAME | head -n 1 | awk -F '=' '{print $2}' | sed 's/\"//g')
uptime=$(uptime -p | sed 's/up //g')

mapfile -t cpu_array <<< "$cpu_usage"
mapfile -t mem_array <<< "$mem_usage"
mapfile -t disk_array <<< "$disk_usage"

echo "[-] System stats"

echo "Distribution: ${distro_name}"
echo "Linux version: ${linux_version}"
echo "CPU architecture: ${cpu_arch}"
echo "Uptime: ${uptime}"

echo -e "\n"
echo "[-] CPU usage"
echo "CPU: ${cpu_array[0]}% user: ${cpu_array[1]}% idle: ${cpu_array[2]}%"
pmem_used=$(echo "scale=2; (${mem_array[1]} / ${mem_array[0]}) * 100" | bc)
pmem_free=$(echo "scale=2; 100 - ${pmem_used}" | bc)

echo -e "\n"
echo "[-] Memory usage"
echo "Memory: ${pmem_used}% used, ${pmem_free}% free"

echo -e "\n"
echo "[-] Disk usage"
pdisk_used=$(echo "scale=2; (${disk_array[1]} / ${disk_array[0]}) * 100" | bc)
pdisk_free=$(echo "scale=2; 100 - ${pdisk_used}" | bc)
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
