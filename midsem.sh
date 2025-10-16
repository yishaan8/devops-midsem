#!/bin/bash


add_users(){
file="$1"

if [[ ! -f "$file" ]]; 
then
       	echo "error,file not found"
        exit 1
fi

echo "adding users from file: $file"

while read username; do
        
	[[ -z "$username" ]] && continue

        if id "$username" &>/dev/null; then
            echo "$username already exists."
        else
            sudo useradd -m "$username"
            echo "$username created."
        fi
    done < "$file"
}

setup_projects(){
 user="$1"
 num="$2"

 if [[ -z "$user" || -z "$num" ]]; 
 then
        echo "usage:./sys_manager.sh setup_projects <username> <number>"
        exit 1
 fi

 home="/home/$user"
 projectdir="$home/projects"

 if [[ ! -d "$home" ]] 
 then
	 echo "error,home directory not found."
	 exit 1
fi

sudo mkdir -p "$projectdir"

for ((i=1; i<=num; i++)); do
    mkdir -p "/home/$user/projects/project$i"
    echo "project$i created by $user" on "$date" > "/home/$user/projects/project$i/README.txt"
done

chmod 755 "$dir"
chmod 640 "$dir/README.txt"

}

sys_report(){

outputfile="$1"

if [[ -z "$outputfile" ]];
then
	echo"Usage:./sys_manager.sh sys_report <output_file>"
	exit 1
fi

echo "System report">"$outputfile"

echo -e "\nDisk usage:">> "$outputfile"
df -h >> "$outputfile"

echo -e "\nMemory Info:" >> "$outputfile"
free -h >> "$outputfile"

echo -e "\nCPU info:">> "$outputfile"
lscpu | head -10 >> "$outputfile"

echo -e "\ntop 5 memory processes:" >> "$outputfile"
ps aux --sort=-%mem | head -6 >> "$outputfile"

echo -e "\ntop 5 CPU processes:" >> "$outputfile"
ps aux --sort=-%cpu | head -6 >> "$outputfile"

echo "system report saved successfully"
}

process_manage(){
username="$1"
action="$2"

 if [[ -z "$username" || -z "$action" ]];
 then
        echo "./sys_manager.sh process_manage <username> <action>"
        exit 1
 fi

if [[ "$action" == "list_zombies" ]];
then
	echo "Zombie processes are:"
	ps aux | grep "Z"

elif [[ "$action" == "list_stopped" ]];
then
	echo "Stopped processes are:"
	ps aux | grep "T"

elif [[ "$action" == "kill_zombies" ]];
then
	echo "warning , cannot kill zombies process directly."

elif [[ "$action" == "kill_stopped" ]];
then
	echo"killing stopped processes"
	kill $(ps -eo stat,pid | grep "^T" | awk '{print $2}')

else
	echo"invalid try:list_zombies,list_stopped,kill_zombies,kill_stopped"
fi
}

perm_owner(){
user="$1"
path="$2"
permission="$3"
owner="$4"
group="$5"

if [[ -z "$user" || -z "$path" || -z "$permission" || -z "$owner" || -z "$group" ]]; then
        echo "Usage:./sys_manager.sh perm_owner <username> <path> <permissions> <owner> <group>"
        exit 1
fi

sudo chmod -R "$permission" "$path"
sudo chown -R "$owner:$group" "$path"

echo "permissions and ownership changed of this $path"
}

help() {
echo "usage: ./sys_manager.sh <mode> [arguments]"
echo ""
echo "modes:"
echo "add_users <file>                - add  users"
echo "setup_projects <user> <num>     - create project folders"
echo "sys_report <outputfile>               - gives system report"
echo "process_manage <username> <action>  - manage processes"
echo "perm_owner <user> <path> <permission> <owner> <group> - chnage permissions and ownership"
echo "help                            - show help"
echo ""
echo "examples:"
echo "./sys_manager.sh add_users users.txt"
echo "./sys_manager.sh setup_projects alice 3"
echo "./sys_manager.sh sys_report report.txt"
echo "./sys_manager.sh process_manage bob list_zombies"
echo "./sys_manager.sh perm_owner alice /home/alice/projects 755 alice alice"
}
case "$1" in
    add_users) add_users "$2" ;;
    setup_projects) setup_projects "$2" "$3" ;;
    sys_report) sys_report "$2" ;;
    process_manage) process_manage "$2" "$3" ;;
    perm_owner) perm_owner "$2" "$3" "$4" "$5" "$6" ;;
    help) help ;;
    *) echo "Invalid  use ./sys_manager.sh help" ;;
esac





