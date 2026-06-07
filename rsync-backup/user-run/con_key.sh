#!/bin/bash

#В данном файле можно внести изменения в команду поключения ssh и rsync.
#Вносите изменения, только если понимаете что и для чего вы делаете.

#Команда подключения ssh
sshconcmd='ssh -F /dev/null -o LogLevel=ERROR -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=yes -o GSSAPIAuthentication=no -o PasswordAuthentication=no -o PreferredAuthentications=publickey -o IdentitiesOnly=yes -i "$ssh_auth_key" -o AddKeysToAgent=yes -t -t $ssh_auth_user@$server_name_or_adress -p $ssh_auth_port "${sshcmd[$sshcmdnum]}"'

#Команда подключения rsync
rsyncconcmd='-R -e "ssh -F /dev/null -o LogLevel=ERROR -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=yes -o GSSAPIAuthentication=no -o PasswordAuthentication=no -o PreferredAuthentications=publickey -o IdentitiesOnly=yes -i "$ssh_auth_key" -o AddKeysToAgent=yes -p $ssh_auth_port" --progress "$path_sync" $ssh_auth_user@$server_name_or_adress:"$sync_dir/"'
