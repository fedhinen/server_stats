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
mapfile -t top_cpu_arr <<< "$top_cpu"
mapfile -t top_mem_arr <<< "$top_mem"
