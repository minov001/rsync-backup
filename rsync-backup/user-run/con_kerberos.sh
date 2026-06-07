#!/bin/bash

#В данном файле можно внести изменения в команду поключения ssh и rsync.
#Вносите изменения, только если понимаете что и для чего вы делаете.

#Команда подключения ssh
sshconcmd='ssh -F /dev/null -o LogLevel=ERROR -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=no -o PasswordAuthentication=no -o GSSAPIAuthentication=yes -o PreferredAuthentications=gssapi-with-mic -t -t $ssh_auth_user@$server_name_or_adress -p $ssh_auth_port "${sshcmd[$sshcmdnum]}"'

#Команда подключения rsync
rsyncconcmd='-R -e "ssh -F /dev/null -o LogLevel=ERROR -o ConnectTimeout=10 -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -o PubkeyAuthentication=no -o PasswordAuthentication=no -o GSSAPIAuthentication=yes -o PreferredAuthentications=gssapi-with-mic -p $ssh_auth_port" --progress "$path_sync" $ssh_auth_user@$server_name_or_adress:"$sync_dir/"'
