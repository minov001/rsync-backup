#!/bin/bash

#Хеш-суммы sha1 файлов con_key.sh/con_kerberos.sh
hash_con_key="7fdc2801d60004d4d748a419a2f1da7b4e89129f"
hash_con_kerberos="678cc21c7f8f0fc956da178b968cbf5c379135cf"

#Условия для проверки
#Проверка по фильтру, что строка является числом
check_num='^[0-9]+$'

#Проверка имени пользователя и группы, что оно начинается с буквы, содержит допустимый набор символов и заканчиваетсся буквой или цифрой
check_login_or_group='^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9@._-]+[A-Za-zА-Яа-я0-9]$'

#Проверка пути на допустимые символы
check_path='^[A-Za-zА-Яа-я0-9(),./@_[:space:]-]+$'

#Проверка имени хоста, что оно начинается с буквы, содержит допустимый набор символов и заканчиваетсся буквой или цифрой
check_hostname='^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9.-]+[A-Za-zА-Яа-я0-9]$'

#Проверка ip4 адреса на корректность
check_ip4='^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)[.]){3}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)$'

#Проверка подсети ip4 на корректность
check_ip4_subnet='^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)[.]){2}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)$'

#Проверка ip6 адреса
#check_ip6='^(([0-9a-fA-F]{1,4}:){7,7}[0-9a-fA-F]{1,4}|([0-9a-fA-F]{1,4}:){1,7}:|([0-9a-fA-F]{1,4}:){1,6}:[0-9a-fA-F]{1,4}|([0-9a-fA-F]{1,4}:){1,5}(:[0-9a-fA-F]{1,4}){1,2}|([0-9a-fA-F]{1,4}:){1,4}(:[0-9a-fA-F]{1,4}){1,3}|([0-9a-fA-F]{1,4}:){1,3}(:[0-9a-fA-F]{1,4}){1,4}|([0-9a-fA-F]{1,4}:){1,2}(:[0-9a-fA-F]{1,4}){1,5}|[0-9a-fA-F]{1,4}:((:[0-9a-fA-F]{1,4}){1,6})|:((:[0-9a-fA-F]{1,4}){1,7}|:)|fe80:(:[0-9a-fA-F]{0,4}){0,4}%[0-9a-zA-Z]{1,}|::(ffff(:0{1,4}){0,1}:){0,1}((25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])\.){3,3}(25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])|([0-9a-fA-F]{1,4}:){1,4}:((25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9])\.){3,3}(25[0-5]|(2[0-4]|1{0,1}[0-9]){0,1}[0-9]))$'

#Переопределение разделителя полей
IFS=$'\n'

#Проверка полного пути запускаемого скрипта на допустимые символы
if ! [[ "$(realpath "$0")" =~ $check_path ]]; then
  echo -e "\nПуть к запускаемому скрипту содержит запрещенные символы." >&2
  exit 1
else
  #Запись пути к каталогу в переменную (каталог с файлом скрипта)
  dir_runscript="$(dirname "$(realpath "$0")")"
fi

cd "$dir_runscript"

#Проверка существования файлов
if ! [[ -f "con_kerberos.sh" && -f "con_key.sh" ]]; then
! [[ -f "con_key.sh" ]] && echo -e "\nНе найден файл con_key.sh" >&2
! [[ -f "con_kerberos.sh" ]] && echo -e "\nНе найден файл con_kerberos.sh" >&2
exit 1
else

#Проверка хеш-сумм файлов. Если не совпадает, выдать предупреждение.
! [[ "$(sha1sum "con_key.sh" | cut -d ' ' -f 1)" = "$hash_con_key" ]] && echo -e "\nХеш-сумма sha1 у файла con_key.sh не совпадает. Если вы изменили файл, то измените значение в переменной скрипта hash_con_key, иначе файл повреждён." >&2

! [[ "$(sha1sum "con_kerberos.sh" | cut -d ' ' -f 1)" = "$hash_con_kerberos" ]] && echo -e "\nХеш-сумма sha1 у файла con_kerberos.sh не совпадает. Если вы изменили файл, то измените значение в переменной скрипта hash_con_kerberos, иначе файл повреждён." >&2
fi

#Путь к каталогу файлов конфигурации
dir_file_conf="$dir_runscript/conf"

#Пользовательская директория, необходимая для выполнения
userdir_rsync_backup="$HOME/.rsync-backup/user"

#Вывод сообщения об ошибке и завершение скрипта
function exit_script {
  echo -e "\n${err_msg}Прекращение работы скрипта." >&2
  exit 1
}

err_msg="\nНе удалось создать каталог или нет полных прав на существующий ($userdir_rsync_backup). "
mkdir -p "$userdir_rsync_backup" 2>/dev/null && [[ -r "$userdir_rsync_backup" ]] && [[ -w "$userdir_rsync_backup" ]] && [[ -x "$userdir_rsync_backup" ]] || exit_script
unset err_msg

#Каталог log файлов
dir_logs="$userdir_rsync_backup/logs"

if [[ -f "$dir_file_conf/use_log_create" ]]; then
  #Создание каталога логов и назначение прав. Если будет ошибка, то отключаем создание логов
  mkdir -p "$dir_logs" && chmod 1700 "$dir_logs" && let log_create=1 || let log_create=0
else
  let log_create=0
fi

if [[ "$log_create" -eq "1" ]]; then
  echo -e "\nЛогирование синхронизации включено"

  if [[ "$(head -1 "$dir_file_conf/use_log_create" | grep -E '^[1-9][0-9]*$' | wc -l)" -eq "1" ]]; then

    max_log_files="$(head -1 "$dir_file_conf/use_log_create")"

    echo -e "\nМаксимальное количество log файлов ограничено: $max_log_files"

    cd "$dir_logs"

    for i in $(find . -maxdepth 1 -type f -print0 | xargs -0 ls --quoting-style=literal -1 -t | tail -n +$max_log_files); do
      rm -f "$i"
    done

    cd "$dir_runscript"
  else
    echo -e "\nМаксимальное количество log файлов не ограничено."
  fi
else
  echo -e "\nЛогирование синхронизации отключено"
fi

#Проверка значения по белому/черному списку перед выполнением скрипта. Код выхода 0, если проверка не была выполнена (файл не существует или в файле нет строк для проверки). Если в файле есть некорректные значения, то завершение работы скрипта. Код выхода из функции 1, если проверяемое значение не найдено в списках. Код выхода из функции 5, если значение найдено в списках.
function check_exec_start {

  #Если файл существует
  [[ -f "$check_file_rule" ]] || return 0

  #Если размер файла больше 0 и есть незакомментированные строки
  [[ "$(stat -c %s "$check_file_rule")" -gt "0" ]] && [[ "$(cat "$check_file_rule" | grep -iv '#' | wc -l)" -gt "0" ]] || return 0

  #Если все незакомментированные значения в файле соответствуют шаблону
  if [[ "$(cat "$check_file_rule" | grep -iv '#' | eval "grep -Ev '$check_rule'" | wc -l)" -eq "0" ]]; then

    for rule_value in $(cat "$check_file_rule" | grep -iv '#' | grep '[|]0$' | cut -d '|' -f1); do
      #Выполнить проверку значения check_value по частичному совпадению (строки с |0 в конце)
      [[ "$(grep -i "$rule_value" <<<"$check_value" | wc -l)" -eq "1" ]] && return 5
    done

    #Выполнить проверку значения check_value по полному совпадению (строки с |1 в конце стоки) сразу со всему строками
    [[ "$(cat "$check_file_rule" | grep -iv '#' | grep '[|]1$' | cut -d '|' -f1 | grep -ix "$check_value" | wc -l)" -gt "0" ]] && return 5

    #Выполнить выход из функции с кодом 1, если ранее не произошло выхода с кодом 5
    return 1
  else
    echo -e "\nФайл ($check_file_rule) содержит некорректные значения." >&2
    exit 1
  fi
}

#Путь к файлу
check_file_rule="$dir_file_conf/list_subnet_white.conf"

#Шаблон проверки значений в файле
check_rule='^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)[.]){2}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)[|]1$'

#Запись в переменную текущего ip адреса
cur_ipaddr="$(hostname -I 2>/dev/null || hostname -i 2>/dev/null)"

#Проверяемое значение. Записываем подсеть. Если адрес пуст, то запись в переменную подсети 127.0.0
check_value="$([[ -n "$cur_ipaddr" ]] && echo "$(echo "$cur_ipaddr" | awk '{print $1}' | awk -F"." '{print $1"."$2"."$3}')" || echo "127.0.0")"

check_exec_start
exit_code="$?"

err_msg="Используемая подсеть не указана в белом списке. "
[[ "$exit_code" -eq "1" ]] && exit_script

if [[ "$exit_code" -ne "5" ]]; then
  check_file_rule="$dir_file_conf/list_subnet_black.conf"

  check_exec_start
  exit_code="$?"

  err_msg="Используемая подсеть указана в черном списке. "
  [[ "$exit_code" -eq "5" ]] && exit_script
fi

#Путь к файлу
check_file_rule="$dir_file_conf/list_hostname_white.conf"

#Шаблон проверки значений в файле
check_rule='^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9.-]+[A-Za-zА-Яа-я0-9-][|][01]$'

#Проверяемое значение
check_value="$(hostname -f)"

check_exec_start
exit_code="$?"

err_msg="Хост $check_value не найден в белом списке. "
[[ "$exit_code" -eq "1" ]] && exit_script

if [[ "$exit_code" -ne "5" ]]; then
  check_file_rule="$dir_file_conf/list_hostname_black.conf"

  check_exec_start
  exit_code="$?"

  err_msg="Хост $check_value указан в черном списке. "
  [[ "$exit_code" -eq "5" ]] && exit_script
fi

#Путь к файлу
check_file_rule="$dir_file_conf/list_user_black.conf"

#Шаблон проверки значений в файле
check_rule='^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9@._-]+[A-Za-zА-Яа-я0-9][|][01]$'

#Проверяемое значение
check_value="$USER"

check_exec_start
exit_code="$?"

err_msg="Пользователь $check_value указан в чёрном списке. "
[[ "$exit_code" -eq "5" ]] && exit_script

check_file_rule="$dir_file_conf/list_user_white.conf"

check_exec_start
exit_code="$?"

#Если задан белый список пользователей, но пользователь в нём не найден, то будет код выхода 1. В этом случае дальнейшая проверка будет только по белому списку групп
if [[ "$exit_code" -eq "1" ]]; then

  check_file_rule="$dir_file_conf/list_group_white.conf"

  check_rule='^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9@._[:space:]-]+[A-Za-zА-Яа-я0-9][|][01]$'

  for check_value in $(LC_ALL=C id | egrep -o 'groups=.*' 2>/dev/null | sed 's/,/\n/g' | cut -d'(' -f2 | sed 's/)//'); do
    check_exec_start
    exit_code="$?"

    [[ "$exit_code" -ne "1" ]] && break
  done

  err_msg="Пользователь $USER не указан в белом списке пользователей и не является членом белого списка групп. "
  [[ "$exit_code" -ne "5" ]] && exit_script

#Если до этого не было совпадения с list_user_black.conf или list_user_black.conf и list_user_white.conf не существуют/значения не заданы, то будет проверка по чёрному/белому списку групп
elif [[ "$exit_code" -eq "0" ]]; then

  check_file_rule="$dir_file_conf/list_group_black.conf"

  check_rule='^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9@._[:space:]-]+[A-Za-zА-Яа-я0-9][|][01]$'

  for check_value in $(LC_ALL=C id | egrep -o 'groups=.*' 2>/dev/null | sed 's/,/\n/g' | cut -d'(' -f2 | sed 's/)//'); do
    check_exec_start
    exit_code="$?"

    [[ "$exit_code" -ne "1" ]] && break
  done

  err_msg="Пользователь $USER состоит в группе из чёрного списка. "
  [[ "$exit_code" -eq "5" ]] && exit_script

  check_file_rule="$dir_file_conf/list_group_white.conf"

  for check_value in $(LC_ALL=C id | egrep -o 'groups=.*' 2>/dev/null | sed 's/,/\n/g' | cut -d'(' -f2 | sed 's/)//'); do
    check_exec_start
    exit_code="$?"

    [[ "$exit_code" -ne "1" ]] && break
  done

  err_msg="Пользователь $USER не состоит в группах из белого списка. "
  [[ "$exit_code" -eq "1" ]] && exit_script
fi

#Файл конфигурации
file_conf="$userdir_rsync_backup/rsync-backup.conf"

#Проверка существования пользовательского файла конфигурации. Если не существует, то использовать основной файл.
[[ -f "$file_conf" ]] || file_conf="$dir_file_conf/rsync-backup.conf"

#Файл с дополнительными параметрами rsync
file_rsync_param="$dir_file_conf/rsync-param.conf"

#Файл с путями синхронизации
file_list_sync="$userdir_rsync_backup/rsync-list-sync.conf"

#Проверка существования пользовательского файла конфигурации. Если не существует, то использовать основной файл.
[[ -f "$file_list_sync" ]] || file_list_sync="$dir_file_conf/rsync-list-sync.conf"

#Файл белого списка
file_list_white="$dir_file_conf/rsync-list-white.conf"

#Файл черного списка
file_list_black="$dir_file_conf/rsync-list-black.conf"

#Если в каталоге конфигураций существует use_wait_del_block, то включить ожидание удаления файла блокировки. Может быть переопределено через переданный скрипту параметр. 0 - не ожидать (завершить скрипт). 1 - ожидать. 2 - игнорировать файл блокировки (данное значение доступно только через передачу параметра скрипту)
if [[ -f "$dir_file_conf/use_wait_del_block" ]]; then
  let wait_file_del=1
else
  let wait_file_del=0
fi

#Информационное сообщение с параметрами запуска
function help_run {
  echo -e "Параметры запуска:

-fc \"путь\" - Использовать указанный файл конфигурации скрипта вместо rsync-backup.conf

-fs \"путь\" - Использовать указанный файл путей синхронизации вместо rsync-list-sync.conf

-wdb \"число\" - Переопределить значение ожидания удаления файла блокировки: 0 - не ожидать (завершить скрипт); 1 - ожидать; 2 - игнорировать файл блокировки"
}

exit_code="0"

#Перебор переданных значений
while [[ -n "$1" ]]; do
  case "$1" in
  -fc)
    if [[ "$2" =~ $check_path ]] && [[ -f "$2" ]]; then
      file_conf="$2"
    else
      exit_code="1"
    fi
    shift
    ;;
  -fs)
    if [[ "$2" =~ $check_path ]] && [[ -f "$2" ]]; then
      file_list_sync="$2"
    else
      exit_code="1"
    fi
    shift
    ;;
  -wdb)
    if [[ "$2" =~ $check_num ]] && [[ "$(grep -E '^[012]$' <<<"$2" | wc -l)" -eq "1" ]]; then
      let wait_file_del="$2"
    else
      exit_code="1"
    fi
    shift
    ;;
  *)
    exit_code="1"
    ;;
  esac
  shift
done

if [[ "$exit_code" -eq "1" ]]; then
  help_run
  echo -e "\nПроверьте передаваемые скрипту параметры. Ошибка в параметрах/файл не существует или содержит запрещенные символы в пути." >&2
  exit 1
fi

#Список исполняемых файлов для проверки
list_exec_file=('ssh' 'rsync')

#Переменная для хранения статуса проверки.
let err_check_status=0

#Перебор массива
for ((i = 0; i < ${#list_exec_file[@]}; i++)); do

  #Проверка существования исполняемого файла
  if [[ -z "$(which "${list_exec_file[$i]}" 2>/dev/null)" ]]; then
    echo -e "\nНе найден исполняемый файл ${list_exec_file[$i]}" >&2
    let err_check_status=1
  fi
done

#Список имен переменных для проверки существования файла
list_value_check=('file_conf' 'file_rsync_param' 'file_list_sync' 'file_list_white' 'file_list_black')

for ((i = 0; i < ${#list_value_check[@]}; i++)); do
  #Проверка существования файла конфигурации
  if ! [[ -f "${!list_value_check[$i]}" ]]; then
    echo -e "\nНе найден файл конфигурации ${!list_value_check[$i]}" >&2
    let err_check_status=1
  fi
done

#Если переменной присвоилось значение 1, то завершаем работу скрипта.
if [[ "$err_check_status" -eq "1" ]]; then
  exit 1
fi

echo -e "\nИспользуемый файл конфигурации: $file_conf"

echo -e "\nИспользуемый файл списка путей: $file_list_sync"

echo -e "\nДействие при существовании файла блокировки: $([[ "$wait_file_del" -eq "0" ]] && echo "0 - завершить скрипт")$([[ "$wait_file_del" -eq "1" ]] && echo "1 - ожидать")$([[ "$wait_file_del" -eq "2" ]] && echo "2 - игнорировать файл блокировки")"

if [[ "$wait_file_del" -ne "2" ]]; then
  #Если файл существует, то используется общий файл блокировки (нельзя запустить более 1 процесса выполнения). Если файл не существует, то используется пользовательский файл блокировки (нельзя запустить более 1 процесса выполнения от текущего пользователя)
  if [[ -f "$dir_file_conf/use_global_block" ]]; then
    file_block="/tmp/.rsync-backup.block"
    echo -e "\nИспользуется общий файл блокировки"
  else
    file_block="/tmp/.rsync-backup-user_$UID.block"
    echo -e "\nИспользуется пользовательский файл блокировки"
  fi

  if [[ -f "$file_block" ]]; then

    if [[ "$wait_file_del" -eq "1" ]]; then
      echo -e "\nСинхронизация уже выполняется. Ожидание удаления файла блокировки ($file_block)" >&2

      while [[ -f "$file_block" ]]; do
        sleep 15
      done
    else
      echo -e "\nСинхронизация уже выполняется. Файл блокировки ($file_block)" >&2

      exit 1
    fi
  fi
fi

#Имя группы в правах на конечный подкаталог для синхронизации в случае создания
server_subdir_group="$(sed -nr "{ :l /server_subdir_group[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

#Проверка значения на допустимые символы
if ! [[ "$server_subdir_group" =~ $check_login_or_group ]]; then
  echo -e "\nПараметр конфигурации server_subdir_group пуст или не соответствует условию проверки." >&2
  exit 1
fi

#Права на конечный подкаталог для синхронизации в случае создания
server_subdir_permissions="$(sed -nr "{ :l /server_subdir_permissions[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

check_perm='^7[0-7][0-7]$'

#Проверка, что значение является числом.
if ! [[ "$server_subdir_permissions" =~ $check_perm ]]; then
  echo -e "\nПараметр конфигурации server_subdir_permissions не соответствует условию проверки." >&2
  exit 1
fi

#Не создавать поддиректории "имя хоста" и "имя пользователя/имя хоста" в указанном пути local_path_sync или server_dir_sync
no_create_subdir="$(sed -nr "{ :l /no_create_subdir[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

#Проверка, что значение является числом.
if ! [[ "$no_create_subdir" =~ ^[01]$ ]]; then
  echo -e "\nПараметр конфигурации no_create_subdir не соответствует условию проверки." >&2
  exit 1
fi

#Количество сохраняемых резервных копий
num_save_sync="$(sed -nr "{ :l /num_save_sync[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

#Проверка, что значение является числом.
if ! [[ "$num_save_sync" =~ $check_num ]]; then
  echo -e "\nПараметр конфигурации num_save_sync не соответствует условию проверки." >&2
  exit 1
fi

#Файл с текущим именем хоста
file_curhostname="$userdir_rsync_backup/cur_hostname"

err_msg="\nНе удалось создать файл или у файла нет прав на чтение/запись ($file_curhostname). "
touch "$file_curhostname" 2>/dev/null && [[ -r "$file_curhostname" ]] && [[ -w "$file_curhostname" ]] || exit_script

[[ "$(head -1 "$file_curhostname")" =~ $check_hostname ]] || hostname >"$file_curhostname"
unset err_msg

#Файл с предыдущим именем хоста
file_prehostname="$userdir_rsync_backup/pre_hostname"

err_msg="\nНе удалось создать файл или у файла нет прав на чтение/запись ($file_prehostname). "
touch "$file_prehostname" 2>/dev/null && [[ -r "$file_prehostname" ]] && [[ -w "$file_prehostname" ]] || exit_script

[[ "$(stat -c %s "$file_prehostname")" -eq "0" || "$(cat "$file_prehostname" | grep -Ev '^[A-Za-zА-Яа-я][A-Za-zА-Яа-я0-9.-]+[A-Za-zА-Яа-я0-9]$' | wc -l)" -gt "0" ]] && hostname >"$file_prehostname"
unset err_msg

dt_name="$(date +"%Y%m%d-%H%M%S.%3N")"

#Использовать локальную синхронизацию
use_local_sync="$(sed -nr "{ :l /use_local_sync[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

#Если включена локальная синхронизация
if [[ "$use_local_sync" =~ $check_num ]] && [[ "$use_local_sync" -eq "1" ]]; then
  #Путь к каталогу, куда необходимо выполнить синхронизацию
  local_path_sync="$(sed -nr "{ :l /local_path_sync[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Проверка пути на допустимые символы и существование
  if [[ "$local_path_sync" =~ $check_path ]] && [[ -d "$local_path_sync" ]]; then

    #Формируется строка пути с учетом параметров no_create_subdir и num_save_sync
    sync_dir="$local_path_sync$([[ "$no_create_subdir" -eq "0" ]] && echo "/$USER/$(hostname)")$([[ "$num_save_sync" -gt "0" ]] && echo "/$([[ "$no_create_subdir" -eq "1" ]] && echo "$USER-$(hostname)-")$dt_name")"

    let status_local_path=0

    temp_file="$sync_dir/temp-$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 5)"

    #Если sync_dir равен local_path_sync, то попытка создать и удалить временный файл
    if [[ "$sync_dir" = "$local_path_sync" ]]; then
      touch "$temp_file" 2>/dev/null && rm -f "$temp_file" 2>/dev/null && status_local_path="1"
      err_msg="\nНе удалось создать/удалить проверочный файл в каталоге ($sync_dir). Проверьте права доступа к каталогу для пользователя ($USER). "
    else
      #Если подкаталог с именем хоста не создается, а sync_dir не равен local_path_sync, то значит num_save_sync больше 0. Конечным каталогом будет часть пути в sync_dir для num_save_sync. Попытка создать конечный каталог и назначить ему права.
      if [[ "$no_create_subdir" -eq "1" ]]; then

        mkdir -p "$sync_dir" 2>/dev/null && chmod 1$server_subdir_permissions "$sync_dir" 2>/dev/null && (chown :$server_subdir_group "$sync_dir" 2>/dev/null || (
          setfacl -m group:$server_subdir_group:$(cut -b 5-7 < <(stat --format '%A' "$sync_dir")) -m m::rwx "$sync_dir" 2>/dev/null
          setfacl -m g::--- "$sync_dir" 2>/dev/null
        )) && status_local_path="1"
        err_msg="\nНе удалось создать/назначить права на конечный каталог ($sync_dir). Проверьте права доступа к каталогу ($local_path_sync) для пользователя ($USER). "
      else
        #Если каталог с именем хоста создается.
        #Если имя хоста не совпадает с первой строкой в файле $file_curhostname, то перенос значения из файла $file_curhostname в $file_prehostname, а в $file_curhostname запись текущего имени хоста
        [[ "$(hostname)" != "$(head -1 "$file_curhostname")" ]] && head -1 "$file_curhostname" >"$file_prehostname" && hostname >"$file_curhostname"

        #Путь к каталогу с предыдущим именем хоста
        old_sync_dir="$local_path_sync/$USER/$(head -1 "$file_prehostname")"

        #Если num_save_sync равен 0, старый путь не совпадает с текущим и каталог по старому пути существует
        if [[ "$num_save_sync" -eq "0" ]] && [[ "$old_sync_dir" != "$sync_dir" ]] && [[ -d "$old_sync_dir" ]]; then

          #Если каталог из текущего пути существует, то вывести сообщение с ошибкой и завершить скрипт.
          if [[ -d "$sync_dir" ]]; then
            echo -e "\nНевозможно выполнить переименование каталога со старым именем хоста в новое, т.к каталог с новым именем уже существует. Старое имя ($old_sync_dir)." >&2
            exit 1
          else
            #Попытка переименовать каталог с именем хоста, создать и удалить временный файл
            mv "$old_sync_dir" "$sync_dir" && touch "$temp_file" 2>/dev/null && rm -f "$temp_file" 2>/dev/null && status_local_path="1"
            err_msg="\nПроизошла одна из ошибок: 1.Не удалось переименовать каталог со старым именем хоста ($old_sync_dir); 2.Не удалось создать/удалить проверочный файл в каталоге ($sync_dir). Проверьте права доступа для пользователя ($USER). "
          fi
        #Если num_save_sync больше 0, старый путь не совпадает с текущим и каталог по старому пути существует
        elif [[ "$num_save_sync" -gt "0" ]] && [[ "$old_sync_dir" != "$(dirname "$sync_dir")" ]] && [[ -d "$old_sync_dir" ]]; then

          #Если каталог из текущего пути существует, то вывести сообщение с ошибкой и завершить скрипт.
          if [[ -d "$(dirname "$sync_dir")" ]]; then
            echo -e "\nНевозможно выполнить переименование каталога со старым именем хоста в новое, т.к каталог с новым именем уже существует. Старое имя ($old_sync_dir)." >&2
            exit 1
          else
            #Попытка переименовать каталог с именем хоста, создать и назначить права конечному каталогу
            mv "$old_sync_dir" "$(dirname "$sync_dir")" && mkdir -p "$sync_dir" 2>/dev/null && chmod 1$server_subdir_permissions "$sync_dir" 2>/dev/null && (chown :$server_subdir_group "$sync_dir" 2>/dev/null || (
              setfacl -m group:$server_subdir_group:$(cut -b 5-7 < <(stat --format '%A' "$sync_dir")) -m m::rwx "$sync_dir" 2>/dev/null
              setfacl -m g::--- "$sync_dir" 2>/dev/null
            )) && status_local_path="1"
            err_msg="\nПроизошла одна из ошибок: 1.Не удалось переименовать каталог со старым именем хоста ($old_sync_dir); 2.Не удалось создать/назначить права конечному каталогу ($sync_dir). Проверьте права доступа для пользователя ($USER). "
          fi
        #Если конечный каталог существует, то попытка создать и удалить временный файл
        elif [[ -d "$sync_dir" ]]; then
          touch "$temp_file" 2>/dev/null && rm -f "$temp_file" 2>/dev/null && status_local_path="1"
          err_msg="\nНе удалось создать/удалить проверочный файл в каталоге ($sync_dir). Проверьте права доступа к каталогу для пользователя ($USER). "
        else
          #При несоответствии всем предыдущи условиям, попытаться создать и назначить права каталогу.
          mkdir -p "$sync_dir" 2>/dev/null && chmod 1$server_subdir_permissions "$sync_dir" 2>/dev/null && (chown :$server_subdir_group "$sync_dir" 2>/dev/null || (
            setfacl -m group:$server_subdir_group:$(cut -b 5-7 < <(stat --format '%A' "$sync_dir")) -m m::rwx "$sync_dir" 2>/dev/null
            setfacl -m g::--- "$sync_dir" 2>/dev/null
          )) && status_local_path="1"
          err_msg="\nНе удалось создать/назначить права конечному каталогу ($sync_dir). Проверьте права доступа для пользователя ($USER). "
        fi
      fi
    fi

    if [[ "$status_local_path" -eq "1" ]]; then
      rsyncconcmd='--progress "$path_sync" "$sync_dir/"'
    else
      [[ "$num_save_sync" -gt "0" ]] && rm -fR "$sync_dir"
      exit_script
    fi
  else
    echo -e "\nПуть не существует или содержит недопустимые символы (параметр local_path_sync)." >&2
    exit 1
  fi
else
  #Имя/Адрес сервера для передачи
  server_name_or_adress="$(sed -nr "{ :l /server_name_or_adress[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Если значение не проходит проверку по фильтру, то вывод сообщения и завершение работы скрипта с кодом 1
  if ! [[ "$server_name_or_adress" =~ $check_hostname || "$server_name_or_adress" =~ $check_ip4 ]]; then
    echo -e "\nЗначение параметра server_name_or_adress пустое или содержит недопустимые символы" >&2
    exit 1
  else
    #Проверка доступности сервера. Если недоступен, то присваиваем значение 1 переменной
    ping -c 2 $server_name_or_adress &>/dev/null || let err_check_status=1

    #Завершаем работу скрипта, если сервер недоступен
    if [[ "$err_check_status" -eq "1" ]]; then
      echo -e "\nСервер $server_name_or_adress недоступен" >&2
      exit 1
    fi

    #Адрес подсети сервера
    server_subnet_adress="$(sed -nr "{ :l /server_subnet_adress[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

    #Проверка, что сервер находится в указанной подсети (если в конфигурации указан server_subnet_adress, а в server_name_or_adress указано имя сервера)
    #Продолжаем, если адрес подсети соответствует проверке (должен состоять из 3 разделов xxx.xxx.xxx)
    if [[ "$(grep -Eo '^((25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)[.]){2}(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]?|0)$' <<<"$server_subnet_adress" | wc -l)" -eq "1" ]]; then

      #Продолжаем, если адрес сервера не является ip-адресом
      if ! [[ "$server_name_or_adress" =~ $check_ip4 ]]; then

        #Проверка, что сервер находится в указанной подсети
        if [[ "$(host $server_name_or_adress | rev | cut -d ' ' -f 1 | rev | grep "^$server_subnet_adress[.]" | wc -l)" -eq "0" ]]; then
          echo -e "\nСервер не находится в указанной подсети" >&2
          exit 1
        fi
      else
        echo -e "\nВ server_name_or_adress указан ip адрес. Пропуск проверки подсети сервера" >&2
      fi
    else
      echo -e "\nАдрес подсети сервера не указан или указан некорректно. Пропуск проверки подсети сервера" >&2
    fi
  fi

  #Метод авторизации
  ssh_auth_type="$(sed -nr "{ :l /ssh_auth_type[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Если значение параметра не соответствует key или kerberos, то присваиваем err_check_status значение 1
  if [[ "$ssh_auth_type" != "key" ]] && [[ "$ssh_auth_type" != "kerberos" ]]; then
    echo -e "\nПараметр конфигурации ssh_auth_type не соответствует условию" >&2
    let err_check_status=1
  elif [[ "$ssh_auth_type" = "kerberos" ]]; then
    #Если метод авторизации kerberos, то проверяем наличие необходимых исполняемых файлов
    list_exec_file=('kinit' 'klist')

    #Перебор массива исполняемых файлов
    for ((i = 0; i < ${#list_exec_file[@]}; i++)); do

      #Проверка
      if [[ -z "$(which "${list_exec_file[$i]}" 2>/dev/null)" ]]; then
        echo -e "\nНе найден исполняемый файл ${list_exec_file[$i]} для использования kerberos авторизации." >&2
        let err_check_status=1
      fi
    done

    if [[ "$err_check_status" -eq "0" ]]; then

      #Если исполняемые файлы найдены, то проверяем наличие действующего kerberos билета у пользователя
      if [[ "$(klist -A -s && echo 0 || echo 1)" -eq "1" ]]; then
        echo -e "\nНе найден действующий kerberos билет для пользователя: $USER" >&2
        let err_check_status=1
      fi
    fi
  elif [[ "$ssh_auth_type" = "key" ]]; then
    #Путь к ssh ключу, если метод авторизации key
    ssh_auth_key="$(sed -nr "{ :l /ssh_auth_key[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

    #Проверка пути на допустимые символы
    if ! [[ "$ssh_auth_key" =~ $check_path ]]; then
      echo -e "\nПуть к ssh ключу пуст или содержит недопустимые символы." >&2
      let err_check_status=1

    #Проверка существования файла
    elif ! [[ -f "$ssh_auth_key" ]]; then
      echo -e "\nУказанный закрытый ssh ключ не найден или к нему нет доступа ($ssh_auth_key)" >&2
      let err_check_status=1
    #Если скрипт запущен от root, то проверка, что файл имеет права 400 и владельца root. Если это не так, то создается копия файла ключа, назначаются права и переопределяется ssh_auth_key
    elif [[ "$(id -u)" -eq 0 ]]; then

      let err_satus_perm_key=0

      if [[ "$(stat --format '%a' "$ssh_auth_key")" -ne "400" ]]; then
        let err_satus_perm_key=1
      fi

      if [[ "$(stat --format '%U' "$ssh_auth_key")" != "root" ]]; then
        let err_satus_perm_key=1
      fi

      if [[ "$err_satus_perm_key" -eq "1" ]]; then
        new_path_key="$(dirname "$ssh_auth_key")/root-$(basename "$ssh_auth_key")"

        cp -f "$ssh_auth_key" "$new_path_key" && chmod 400 "$new_path_key" && ssh_auth_key="$new_path_key" || let err_check_status=1
      fi
    #Проверка прав доступа
    elif ! [[ -r "$ssh_auth_key" ]]; then
      echo -e "\nНет доступа на чтение ssh ключа ($ssh_auth_key) у пользователя $USER" >&2
      let err_check_status=1
    fi
  fi

  #Если при проверке были ошибки, то завершаем работу скрипта
  if [[ "$err_check_status" -eq "1" ]]; then
    exit 1
  fi

  #Пользователь для авторизации
  ssh_auth_user="$(sed -nr "{ :l /ssh_auth_user[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Проверка значения на допустимые символы
  if ! [[ "$ssh_auth_user" =~ $check_login_or_group ]]; then
    echo -e "\nПараметр конфигурации ssh_auth_user пуст или не соответствует условию проверки. Будет использовано имя текущего пользователя: $USER" >&2
    ssh_auth_user="$USER"
  fi

  #Порт для авторизации
  ssh_auth_port="$(sed -nr "{ :l /ssh_auth_port[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Проверка, что значение является числом. Если не соответствует условию, то значение переопределяется на 22
  if ! [[ "$ssh_auth_port" =~ $check_num ]]; then
    echo -e "\nПараметр конфигурации ssh_auth_port пуст или не соответствует условию проверки. Будет использован порт по умолчанию: 22" >&2
    ssh_auth_port="22"
  fi

  #Путь на сервере, куда будет произведена синхронизация
  server_dir_sync="$(sed -nr "{ :l /server_dir_sync[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Проверка пути на допустимые символы
  if ! [[ "$server_dir_sync" =~ $check_path ]]; then
    echo -e "\nПуть на сервере, куда будет произведена синхронизация, содержит недопустимые символы (параметр server_dir_sync)." >&2
    exit 1
  fi

  #Присвоение значения командам, в зависимости от метода авторизации
  if [[ "$ssh_auth_type" = "key" ]]; then
    source con_key.sh
  elif [[ "$ssh_auth_type" = "kerberos" ]]; then
    source con_kerberos.sh
  fi

  #Функция вызова выполнения ssh команды и получение значений переменных из нее.
  function exec_ssh_cmd {
    echo ""

    #Выполнение команды через ssh
    remhostcmd="$(eval "$sshconcmd")"

    #Выполняем строку из полученного вывода. Если подключение было успешно, то в строке будут значения переменных
    eval "$(echo $remhostcmd | tr -d '\r|\n' 2>/dev/null)"
    unset remhostcmd
  }

  remhost=""
  let remdir_status=0
  let rsync_status=0
  let group_status=0
  let err_check_status=0

  #Команда для получения значения переменных remhost (имя хоста), remdir_status (статус существования каталога), rsync_status (статус установки rsync), group_status (Статус существования группы)
  sshcmd[0]="export HISTFILE=/dev/null; remote_dir=\"$server_dir_sync\"; echo \"remhost=\\\"\$(hostname)\\\";\"; echo \"remdir_status=\\\"\$([[ -d \"\$remote_dir\" ]] && echo 1 || echo 0)\\\";\"; echo \"rsync_status=\\\"\$([[ -n \"\$(which rsync 2>/dev/null)\" ]] && echo 1 || echo 0)\\\";\"; echo \"group_status=\\\"\$([[ \"\$(getent group \"$server_subdir_group\" | wc -l)\" -eq \"1\" ]] && echo 1 || echo 0)\\\";\""

  #Номер выполняемой команды в массиве
  let sshcmdnum=0
  exec_ssh_cmd

  if [[ -z "$remhost" ]]; then
    echo -e "\nНе удалось подключиться к серверу $server_name_or_adress" >&2
    exit 1
  fi

  if [[ "$remdir_status" -eq "0" ]]; then
    echo -e "\nУказанный каталог ($server_dir_sync) не существует или к нему нет доступа у указанного пользователя ($ssh_auth_user). Сервер: $server_name_or_adress" >&2
    let err_check_status=1
  fi

  if [[ "$rsync_status" -eq "0" ]]; then
    echo -e "\nrsync не установлен на указанном сервере. Сервер: $server_name_or_adress" >&2
    let err_check_status=1
  fi

  if [[ "$group_status" -eq "0" ]]; then
    echo -e "\nУказанная группа ($server_subdir_group) не найдена на указанном сервере. Сервер: $server_name_or_adress" >&2
  fi

  #Если при проверке были ошибки, то завершаем работу скрипта
  if [[ "$err_check_status" -eq "1" ]]; then
    exit 1
  fi

  let remdir_status=0

  #Формируется строка пути с учетом параметров no_create_subdir и num_save_sync
  sync_dir="$server_dir_sync$([[ "$no_create_subdir" -eq "0" ]] && echo "/$USER/$(hostname)")$([[ "$num_save_sync" -gt "0" ]] && echo "/$([[ "$no_create_subdir" -eq "1" ]] && echo "$USER-$(hostname)-")$dt_name")"

  temp_file="temp-$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 5)"

  #Если sync_dir равен server_dir_sync, то попытка создать и удалить временный файл
  if [[ "$sync_dir" = "$server_dir_sync" ]]; then
    sshcmd[1]="export HISTFILE=/dev/null; echo \"remdir_status=\\\"\$(cd \"$sync_dir\" 2>/dev/null && touch \"$temp_file\" 2>/dev/null && rm -f \"$temp_file\" 2>/dev/null && echo 1 || echo 0)\\\";\""

    let sshcmdnum=1
    exec_ssh_cmd
    err_msg="\nНе удалось создать/удалить проверочный файл в каталоге ($sync_dir). Проверьте права доступа к каталогу для пользователя ($ssh_auth_user). "
  else

    #Если подкаталог с именем хоста не создается, а sync_dir не равен server_dir_sync, то значит num_save_sync больше 0. Конечным каталогом будет часть пути в sync_dir для num_save_sync. Попытка создать конечный каталог и назначить ему права.
    if [[ "$no_create_subdir" -eq "1" ]]; then
      sshcmd[1]="export HISTFILE=/dev/null; remote_dir=\"$sync_dir\"; echo \"remdir_status=\\\"\$(mkdir -p \"\$remote_dir\" 2>/dev/null && chmod 1$server_subdir_permissions \"\$remote_dir\" 2>/dev/null && (chown :$server_subdir_group \"\$remote_dir\" 2>/dev/null || (setfacl -m group:$server_subdir_group:\$(cut -b 5-7 < <(stat --format '%A' \"\$remote_dir\")) -m m::rwx \"\$remote_dir\" 2>/dev/null; setfacl -m g::--- \"\$remote_dir\" 2>/dev/null)) && echo 1 || echo 0)\\\";\""

      let sshcmdnum=1
      exec_ssh_cmd
      err_msg="\nНе удалось создать/назначить права на конечный каталог ($sync_dir). Проверьте права доступа к каталогу ($server_dir_sync) для пользователя ($ssh_auth_user). "
    else
      #Если каталог с именем хоста создается.
      #Если имя хоста не совпадает с первой строкой в файле $file_curhostname, то перенос значения из файла $file_curhostname в $file_prehostname, а в $file_curhostname запись текущего имени хоста
      [[ "$(hostname)" != "$(head -1 "$file_curhostname")" ]] && head -1 "$file_curhostname" >"$file_prehostname" && hostname >"$file_curhostname"

      #Путь к каталогу с предыдущим именем хоста
      old_sync_dir="$server_dir_sync/$USER/$(head -1 "$file_prehostname")"
      let old_remdir_status=0

      #Если текущее и предыдущее имя хоста не совпадают, то проверка существования на сервере каталога со старым и новым именем хоста, иначе проверка существования конечного каталога синхронизации.
      if [[ "$(head -1 "$file_curhostname")" != "$(head -1 "$file_prehostname")" ]]; then
        sshcmd[1]="export HISTFILE=/dev/null; remote_dir=\"$server_dir_sync/$USER\"; echo \"remdir_status=\\\"\$([[ -d \"\$remote_dir/$(head -1 "$file_curhostname")\" ]] && echo 1 || echo 0)\\\";\"; echo \"old_remdir_status=\\\"\$([[ -d \"\$remote_dir/$(head -1 "$file_prehostname")\" ]] && echo 1 || echo 0)\\\";\""

        let sshcmdnum=1
        exec_ssh_cmd

        #Если каталоги со старым и новым именем хоста существуют, то вывести сообщение с ошибкой и завершить скрипт
        if [[ "$old_remdir_status" -eq "1" ]] && [[ "$remdir_status" -eq "1" ]]; then
          echo -e "\nНевозможно выполнить переименование каталога со старым именем хоста в новое, т.к каталог с новым именем уже существует. Старое имя ($old_sync_dir)." >&2
          exit 1
        fi
      else
        sshcmd[1]="export HISTFILE=/dev/null; echo \"remdir_status=\\\"\$([[ -d \"$sync_dir\" ]] && echo 1 || echo 0)\\\";\""

        let sshcmdnum=1
        exec_ssh_cmd
      fi

      #Если старый каталог существует и num_save_sync равен 0
      if [[ "$old_remdir_status" -eq "1" ]] && [[ "$num_save_sync" -eq "0" ]]; then

        #Иначе попытка переименовать каталог, создать и удалить временный файл.
        let remdir_status=0
        sshcmd[1]="export HISTFILE=/dev/null; remote_dir=\"$sync_dir\"; echo \"remdir_status=\\\"\$(mv \"$old_sync_dir\" \"\$remote_dir\" 2>/dev/null && cd \"\$remote_dir\" 2>/dev/null && touch \"$temp_file\" 2>/dev/null && rm -f \"$temp_file\" 2>/dev/null && echo 1 || echo 0)\\\";\""

        let sshcmdnum=1
        exec_ssh_cmd
        err_msg="\nПроизошла одна из ошибок: 1.Не удалось переименовать каталог со старым именем хоста ($old_sync_dir); 2.Не удалось создать/удалить проверочный файл в каталоге ($sync_dir). Проверьте права доступа для пользователя ($ssh_auth_user). "
      #Если старый каталог существует и num_save_sync больше 0
      elif [[ "$old_remdir_status" -eq "1" ]] && [[ "$num_save_sync" -gt "0" ]]; then

        #Иначе попытка переименовать каталог со старым именем хоста, создать конечный каталог и назначить ему права.
        let remdir_status=0
        sshcmd[1]="export HISTFILE=/dev/null; remote_dir=\"$sync_dir\"; echo \"remdir_status=\\\"\$(mv \"\$(dirname \"\$(dirname \"\$remote_dir\")\")/$(head -1 "$file_prehostname")\" \"\$(dirname \"\$remote_dir\")\" 2>/dev/null && mkdir -p \"\$remote_dir\" 2>/dev/null && chmod 1$server_subdir_permissions \"\$remote_dir\" 2>/dev/null && (chown :$server_subdir_group \"\$remote_dir\" 2>/dev/null || (setfacl -m group:$server_subdir_group:\$(cut -b 5-7 < <(stat --format '%A' \"\$remote_dir\")) -m m::rwx \"\$remote_dir\" 2>/dev/null; setfacl -m g::--- \"\$remote_dir\" 2>/dev/null)) && echo 1 || echo 0)\\\";\""

        let sshcmdnum=1
        exec_ssh_cmd
        err_msg="\nПроизошла одна из ошибок: 1.Не удалось переименовать каталог со старым именем хоста ($old_sync_dir); 2.Не удалось создать/назначить права конечному каталогу ($sync_dir). Проверьте права доступа для пользователя ($ssh_auth_user). "
      elif [[ "$remdir_status" -eq "1" ]] && [[ "$num_save_sync" -eq "0" ]]; then
        #Если конечный каталог существует, то перейти в него, создать и удалить временный файл
        let remdir_status=0
        sshcmd[1]="export HISTFILE=/dev/null; echo \"remdir_status=\\\"\$(cd \"$sync_dir\" 2>/dev/null && touch \"$temp_file\" 2>/dev/null && rm -f \"$temp_file\" 2>/dev/null && echo 1 || echo 0)\\\";\""

        let sshcmdnum=1
        exec_ssh_cmd
        err_msg="\nНе удалось создать/удалить проверочный файл в каталоге ($sync_dir). Проверьте права доступа к каталогу для пользователя ($ssh_auth_user). "
      else
        #Если предыдущие условия не подошли, то попытка создать конечный каталог и назначить ему права.
        sshcmd[1]="export HISTFILE=/dev/null; remote_dir=\"$sync_dir\"; echo \"remdir_status=\\\"\$(mkdir -p \"\$remote_dir\" 2>/dev/null && chmod 1$server_subdir_permissions \"\$remote_dir\" 2>/dev/null && (chown :$server_subdir_group \"\$remote_dir\" 2>/dev/null || (setfacl -m group:$server_subdir_group:\$(cut -b 5-7 < <(stat --format '%A' \"\$remote_dir\")) -m m::rwx \"\$remote_dir\" 2>/dev/null; setfacl -m g::--- \"\$remote_dir\" 2>/dev/null)) && echo 1 || echo 0)\\\";\""

        let sshcmdnum=1
        exec_ssh_cmd
        err_msg="\nНе удалось создать/назначить права конечному каталогу ($sync_dir). Проверьте права доступа для пользователя ($ssh_auth_user). "
      fi
    fi
  fi

  [[ "$remdir_status" -eq "0" ]] && exit_script
fi

unset local_path_sync
unset server_dir_sync
unset old_sync_dir
unset temp_file
unset err_msg

#Белый список синхронизации
if [[ "$(cat "$file_list_white" | grep -Ev '^.+[:][01]$' | wc -l)" -eq "0" ]]; then
  #Формируем белый список синхронизации (если файл пуст, то получится пустой массив)
  list_path_white=($(cat "$file_list_white"))
else
  echo -e "\nФайл белого списка синхронизации содержит некорректные значения. Прекращение работы скрипта." >&2
  exit 1
fi

#printf '%s\n' "${list_path_white[@]}"

#Чёрный список синхронизации
if [[ "$(cat "$file_list_black" | grep -Ev '^.+[:][01]$' | wc -l)" -eq "0" ]]; then
  #Формируем чёрный список синхронизации (если файл пуст, то получится пустой массив)
  list_path_black=($(cat "$file_list_black"))
else
  echo -e "\nФайл чёрного списка синхронизации содержит некорректные значения. Прекращение работы скрипта." >&2
  exit 1
fi

#printf '%s\n' "${list_path_black[@]}"

#Список путей и параметров синхронизации. Проверка, что в файле нет некорректных значений
if [[ "$(cat "$file_list_sync" | grep -iv '^#' | grep -Ev '^[/][A-Za-zА-Яа-я0-9#%&()*+,./?@_[:space:]-]+[|][0-2][|][01][|](([0]|[1-9][0-9]*|([1-9][0-9]*[,])+[0-9]+)[|]){3}(([0]|[1-9][0-9]*)[|]){2}[afd]$' | wc -l)" -eq "0" ]]; then
  #Формируем список путей с параметрами (если файл пуст, то получится пустой массив)
  list_path_sync=($(cat "$file_list_sync" | grep -iv '^#'))
else
  echo -e "\nФайл списка путей синхронизации содержит некорректные значения. Прекращение работы скрипта." >&2
  exit 1
fi

#Продолжаем, если массив не пуст
if [[ "${#list_path_sync[@]}" -gt "0" ]]; then

  #Инициализация пустого массива для хранения путей синхронизации
  list_sync=()

  #Перебор значений массива
  for ((i = 0; i < ${#list_path_sync[@]}; i++)); do

    #Удаляем массив
    unset temp_list_path_sync
    unset list_num_string_ignore

    readarray -d '|' -t temp_list_path_sync < <(echo "${list_path_sync[$i]}" | tr -d '\n')

    #Вывод всех элементов массива
    #echo ""
    #printf '%s\n' "${temp_list_path_sync[@]}"

    #Если значение не состоит из одного знака /
    if [[ "$(grep '^/$' <<<"${temp_list_path_sync[0]}" | wc -l)" -eq "0" ]]; then

      #Если путь заканчивается на /, то перезаписываем значение в массиве удаляя последний символ
      if [[ "$(grep '/$' <<<"${temp_list_path_sync[0]}" | wc -l)" -eq "1" ]]; then
        temp_list_path_sync[0]="$(sed -e 's/.$//g' <<<"${temp_list_path_sync[0]}")"
      fi
    fi

    #Если тип синхронизации имеет значение 0, то проверяем на существование указанный путь
    if [[ "${temp_list_path_sync[1]}" -eq "0" ]]; then

      #Если путь не существует, то вывод сообщения об ошибке и переход к следующей итерации цикла
      if ! [[ -e "$HOME${temp_list_path_sync[0]}" ]]; then
        echo -e "\nФайл/Каталог по указанному пути не существует или к нему нет доступа. Значение № $(expr $i + 1) параметра list_path_sync: $HOME${temp_list_path_sync[0]}" >&2
        continue
      else
        #Если путь существует, то добавляем его в массив путей для синхронизации
        list_sync[${#list_sync[@]}]="$HOME/.${temp_list_path_sync[0]}|${temp_list_path_sync[3]}"
        continue
      fi
    else
      #Если тип синхронизации имеет другое значение, то проверяем, что указанный путь является каталогом и он сущестивует. Если условие не удовлетворяется, то вывод сообщения об ошибке и переход к следующей итерации цикла
      if ! [[ -d "$HOME${temp_list_path_sync[0]}" ]]; then
        echo -e "\nКаталог по указанному пути не существует или к нему нет доступа. Значение № $(expr $i + 1) параметра list_path_sync: $HOME${temp_list_path_sync[0]}" >&2
        continue
      fi
    fi

    #Если тип синхронизации имеет значение 1, то записываем в массив содержимое каталога (если указано, то с учетом скрытых файлов/каталогов)
    if [[ "${temp_list_path_sync[1]}" -eq "1" ]]; then
      temp_sync_list=($(eval $([[ "${temp_list_path_sync[2]}" -eq "1" ]] && echo "ls -A " || echo "ls ")-1 --quoting-style=literal \"$HOME${temp_list_path_sync[0]}\"))

      #Продолжаем, если массив не пуст
      if [[ "${#temp_sync_list[@]}" -gt "0" ]]; then

        #Выполнить, если белый список не пуст и список значений в 5 разделе списка путей не содержит 0
        if [[ "${#list_path_white[@]}" -gt "0" ]] && [[ "$(echo "${temp_list_path_sync[4]}" | tr ',' '\n' | grep -x '0' | wc -l)" -eq "0" ]]; then

          list_num_string_ignore=($(echo "${temp_list_path_sync[4]}" | tr ',' '\n'))

          #Минусуем от всех значений 1, т.к. значение указывает на номера строк, которые начинаются с 1, а массив начинается с 0
          for ((e = 0; e < ${#list_num_string_ignore[@]}; e++)); do
            list_num_string_ignore[$e]="$(expr ${list_num_string_ignore[$e]} - 1)"
          done

          #Перебор массива
          for ((w = 0; w < ${#list_num_string_ignore[@]}; w++)); do

            if [[ "${list_num_string_ignore[$w]}" -lt "${#list_path_white[@]}" ]]; then
              #Удаляем массив
              unset temp_massive

              #Фильтруем массив temp_sync_list и записываем в новый массив
              temp_massive=($(printf '%s\n' "${temp_sync_list[@]}" | eval $([[ "$(cut -d ":" -f2 <<<"${list_path_white[${list_num_string_ignore[$w]}]}")" -eq "1" ]] && echo "grep -E -w " || echo "grep -E ")\"$(cut -d ":" -f1 <<<"${list_path_white[${list_num_string_ignore[$w]}]}")\"))

              #Если массив не пуст
              if [[ "${#temp_massive[@]}" -gt "0" ]]; then

                #Перезаписываем каждый элемент массива для формирования полного пути
                for ((t = 0; t < ${#temp_massive[@]}; t++)); do
                  temp_massive[$t]="$HOME/.${temp_list_path_sync[0]}/${temp_massive[$t]}|${temp_list_path_sync[3]}"
                done

                #Объединяем массивы
                list_sync=("${list_sync[@]}" "${temp_massive[@]}")
              fi
            fi
          done

        #Выполнить, если фильтрация по белому списку не выполнялась, черный список не пуст и список значений в 6 разделе списка путей не содержит 0
        elif [[ "${#list_path_black[@]}" -gt "0" ]] && [[ "$(echo "${temp_list_path_sync[5]}" | tr ',' '\n' | grep -x '0' | wc -l)" -eq "0" ]]; then
          list_num_string_ignore=($(echo "${temp_list_path_sync[5]}" | tr ',' '\n'))

          #Минусуем от всех значений 1, т.к. значение указывает на номера строк, которые начинаются с 1, а массив начинается с 0
          for ((e = 0; e < ${#list_num_string_ignore[@]}; e++)); do
            list_num_string_ignore[$e]="$(expr ${list_num_string_ignore[$e]} - 1)"
          done

          #Перебор массива
          for ((w = 0; w < ${#list_num_string_ignore[@]}; w++)); do

            if [[ "${list_num_string_ignore[$w]}" -lt "${#list_path_black[@]}" ]]; then

              #Если в массиве temp_sync_list есть элементы подходящие под фильтр
              if [[ "$(printf '%s\n' "${temp_sync_list[@]}" | eval $([[ "$(cut -d ":" -f2 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")" -eq "1" ]] && echo "grep -E -w " || echo "grep -E ")\"$(cut -d ":" -f1 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")\" | wc -l)" -gt "0" ]]; then

                #Перезаписываем массив отфильтрованным списком
                temp_sync_list=($(printf '%s\n' "${temp_sync_list[@]}" | eval $([[ "$(cut -d ":" -f2 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")" -eq "1" ]] && echo "grep -E -v -w " || echo "grep -E -v ")\"$(cut -d ":" -f1 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")\"))
              fi
            fi
          done

          #Перезаписываем каждый элемент массива для формирования полного пути
          for ((t = 0; t < ${#temp_sync_list[@]}; t++)); do
            temp_sync_list[$t]="$HOME/.${temp_list_path_sync[0]}/${temp_sync_list[$t]}|${temp_list_path_sync[3]}"
          done

          #Объединяем массивы
          list_sync=("${list_sync[@]}" "${temp_sync_list[@]}")
        else
          #Если белый и черный список были пусты
          #Перезаписываем каждый элемент массива для формирования полного пути
          for ((t = 0; t < ${#temp_sync_list[@]}; t++)); do
            temp_sync_list[$t]="$HOME/.${temp_list_path_sync[0]}/${temp_sync_list[$t]}|${temp_list_path_sync[3]}"
          done

          #Объединяем массивы
          list_sync=("${list_sync[@]}" "${temp_sync_list[@]}")
        fi
      fi
    elif [[ "${temp_list_path_sync[1]}" -eq "2" ]]; then
      #Если тип синхронизации 2, переходим по указанному пути и записываем в массив список согласно команде
      cd "$HOME${temp_list_path_sync[0]}"

      temp_subdir_sync_list=($(eval "find$([[ "${temp_list_path_sync[6]}" -gt "0" ]] && echo " -mindepth ${temp_list_path_sync[6]}")$([[ "${temp_list_path_sync[7]}" -gt "0" ]] && echo " -maxdepth ${temp_list_path_sync[7]}")$([[ "${temp_list_path_sync[8]}" != "a" ]] && echo " -type ${temp_list_path_sync[8]}") -! \( -path '.' \)$([[ "${temp_list_path_sync[2]}" -eq "0" ]] && echo " \( ! -regex '.*/\..*' \)") | sed -e \"s/^..//\" | sort | grep -Ev '^$'"))

      cd "$dir_runscript"

      #         echo ""
      #         printf '%s\n' "${temp_subdir_sync_list[@]}"
      #         echo ""

      if [[ "${#temp_subdir_sync_list[@]}" -gt "0" ]]; then

        #Выполнить, если белый список не пуст и список значений в 5 разделе списка путей не содержит 0
        if [[ "${#list_path_white[@]}" -gt "0" ]] && [[ "$(echo "${temp_list_path_sync[4]}" | tr ',' '\n' | grep -x '0' | wc -l)" -eq "0" ]]; then

          list_num_string_ignore=($(echo "${temp_list_path_sync[4]}" | tr ',' '\n'))

          #Минусуем от всех значений 1, т.к. значение указывает на номера строк, которые начинаются с 1, а массив начинается с 0
          for ((e = 0; e < ${#list_num_string_ignore[@]}; e++)); do
            list_num_string_ignore[$e]="$(expr ${list_num_string_ignore[$e]} - 1)"
          done

          for ((s = 0; s < ${#temp_subdir_sync_list[@]}; s++)); do
            #Перебор массива
            for ((w = 0; w < ${#list_num_string_ignore[@]}; w++)); do

              if [[ "${list_num_string_ignore[$w]}" -lt "${#list_path_white[@]}" ]]; then

                #Если проверяемый элемент остался
                if [[ "$(printf '%s\n' "${temp_subdir_sync_list[$s]}" | eval $([[ "$(cut -d ":" -f2 <<<"${list_path_white[${list_num_string_ignore[$w]}]}")" -eq "1" ]] && echo "grep -E -w " || echo "grep -E ")\"$(cut -d ":" -f1 <<<"${list_path_white[${list_num_string_ignore[$w]}]}")\" | wc -l)" -eq "1" ]]; then

                  #Добавляем элемент в массив
                  list_sync=("${list_sync[@]}" "$HOME/.${temp_list_path_sync[0]}/${temp_subdir_sync_list[$s]}|${temp_list_path_sync[3]}")
                  break
                fi
              fi
            done
          done

          #Выполнить, если фильтрация по белому списку не выполнялась, черный список не пуст и список значений в 6 разделе списка путей не содержит 0
        elif [[ "${#list_path_black[@]}" -gt "0" ]] && [[ "$(echo "${temp_list_path_sync[5]}" | tr ',' '\n' | grep -x '0' | wc -l)" -eq "0" ]]; then
          list_num_string_ignore=($(echo "${temp_list_path_sync[5]}" | tr ',' '\n'))

          #Минусуем от всех значений 1, т.к. значение указывает на номера строк, которые начинаются с 1, а массив начинается с 0
          for ((e = 0; e < ${#list_num_string_ignore[@]}; e++)); do
            list_num_string_ignore[$e]="$(expr ${list_num_string_ignore[$e]} - 1)"
          done

          #Перебор массива
          for ((w = 0; w < ${#list_num_string_ignore[@]}; w++)); do

            if [[ "${#temp_subdir_sync_list[@]}" -gt "0" ]]; then
              if [[ "${list_num_string_ignore[$w]}" -lt "${#list_path_black[@]}" ]]; then

                #Если в массиве temp_subdir_sync_list есть элементы подходящие под фильтр
                if [[ "$(printf '%s\n' "${temp_subdir_sync_list[@]}" | eval $([[ "$(cut -d ":" -f2 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")" -eq "1" ]] && echo "grep -E -w " || echo "grep -E ")\"$(cut -d ":" -f1 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")\" | wc -l)" -gt "0" ]]; then

                  #Перезаписываем массив отфильтрованным списком
                  temp_subdir_sync_list=($(printf '%s\n' "${temp_subdir_sync_list[@]}" | eval $([[ "$(cut -d ":" -f2 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")" -eq "1" ]] && echo "grep -E -v -w " || echo "grep -E -v ")\"$(cut -d ":" -f1 <<<"${list_path_black[${list_num_string_ignore[$w]}]}")\"))
                fi
              fi
            else
              break
            fi
          done

          #Перезаписываем каждый элемент массива для формирования полного пути
          for ((t = 0; t < ${#temp_subdir_sync_list[@]}; t++)); do
            temp_subdir_sync_list[$t]="$HOME/.${temp_list_path_sync[0]}/${temp_subdir_sync_list[$t]}|${temp_list_path_sync[3]}"
          done

          #Объединяем массивы
          list_sync=("${list_sync[@]}" "${temp_subdir_sync_list[@]}")
        else
          #Если белый и черный список были пусты
          #Перезаписываем каждый элемент массива для формирования полного пути
          for ((t = 0; t < ${#temp_subdir_sync_list[@]}; t++)); do
            temp_subdir_sync_list[$t]="$HOME/.${temp_list_path_sync[0]}/${temp_subdir_sync_list[$t]}|${temp_list_path_sync[3]}"
          done

          #Объединяем массивы
          list_sync=("${list_sync[@]}" "${temp_subdir_sync_list[@]}")
        fi
      fi
    fi
  done

  if [[ "${#list_sync[@]}" -eq "0" ]]; then
    echo -e "\nСписок путей для синхронизации пуст" >&2
    exit 1
  fi

else
  echo -e "\nФайл rsync-list-sync.conf пуст." >&2
  exit 1
fi

unset temp_list_path_sync
unset list_num_string_ignore
unset list_path_white
unset list_path_black
unset temp_sync_list
unset temp_massive
unset temp_subdir_sync_list

# echo ""
# echo "${#list_sync[@]}"
# printf '%s\n' "${list_sync[@]}"

#Сортировка значений массива с удалением дубликатов по значению пути до разделителя. Преобразование нескольких слэшей в один.
list_sync=($(printf '%s\n' "${list_sync[@]}" | sort -u -t '|' -k1,1 | sed 's/\/\{1,\}/\//g' | grep -v '^$'))

echo ""
echo "Количество путей для синхронизации: ${#list_sync[@]}"
printf '%s\n' "${list_sync[@]}" | cut -d '|' -f1

#Если список синхронизации не пуст
if [[ "${#list_sync[@]}" -gt "0" ]]; then

  #Функция вывода сообщения текущему пользователю
  function send_msg_current_user {

    headertext="Уведомление $(date +"%d.%m.%Y-%H:%M")"

    if [[ "$send_notifysend" -eq "1" ]]; then
      (notify-send -t $(expr $notifysend_expiretime \* 1000) "$headertext" "$msgtext" 2>/dev/null) &
    fi

    if [[ "$send_yad" -eq "1" ]]; then
      (yad --timeout=$notifysend_expiretime --no-escape --on-top --center --button=OK:0 --text="$msgtext" --title="$headertext" --wrap --width 350 --height 300 --show-uri --window-icon='' 2>/dev/null) &
    fi

    if [[ "$send_flydialog" -eq "1" ]]; then
      (timeout ${notifysend_expiretime}s fly-dialog --caption "$headertext" --msgbox "$msgtext" 2>/dev/null) &
    fi

    if [[ "$send_zenity" -eq "1" ]]; then
      (zenity --timeout $notifysend_expiretime --info --text="$msgtext" --title="$headertext" 2>/dev/null) &
    fi
  }

  #Инициализация переменных вывода сообщения со значением 0
  let send_msg=0
  let send_notifysend=0
  let send_yad=0
  let send_flydialog=0
  let send_zenity=0

  #Считывание значения send_msg
  send_msg="$(sed -nr "{ :l /send_msg[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  #Если send_msg не является числом или DISPLAY пуст, то присвоить 0
  if ! [[ "$send_msg" =~ $check_num ]] || [[ -z "$DISPLAY" ]]; then
    let send_msg=0
    echo "send_msg=0"
  fi

  if [[ "$send_msg" -eq "1" ]]; then

    list_name_param=('send_notifysend' 'notifysend_expiretime' 'send_first_found_dialog' 'send_yad' 'send_flydialog' 'send_zenity')

    for ((n = 0; n < ${#list_name_param[@]}; n++)); do

      eval ${list_name_param[$n]}="\"$(sed -nr "{ :l /${list_name_param[$n]}[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")\""

      if ! [[ "${!list_name_param[$n]}" =~ $check_num ]]; then
        eval "let ${list_name_param[$n]}=0"

        echo ""
        echo "Переопределено значение: ${list_name_param[$n]}=${!list_name_param[$n]}"
      fi
    done

    list_dialog_sendmsg=('notify-send;send_notifysend' 'yad;send_yad' 'fly-dialog;send_flydialog' 'zenity;send_zenity')

    for ((num_lds = 0; num_lds < ${#list_dialog_sendmsg[@]}; num_lds++)); do

      #Если исполняемый файл не найден в системе, то присваиваем значение 0 соответствующей переменной
      if [[ -z "$(which "$(echo "${list_dialog_sendmsg[$num_lds]}" | cut -d ';' -f 1)" 2>/dev/null)" ]]; then
        eval "let $(echo "${list_dialog_sendmsg[$num_lds]}" | cut -d ';' -f 2)=0"
      fi
    done

    #Выполнить, если задано использование первого найденного диалогового окна для вывода сообщения
    if [[ "$send_first_found_dialog" -eq "1" ]]; then
      let send_yad=0
      let send_flydialog=0
      let send_zenity=0

      #Список значений для проверки в формате (имя-исполняемого-файла;имя-переменной)
      list_dialog_sendmsg=('yad;send_yad' 'fly-dialog;send_flydialog' 'zenity;send_zenity')

      for ((num_lds = 0; num_lds < ${#list_dialog_sendmsg[@]}; num_lds++)); do

        #Если исполняемый файл найден в системе, то присваиваем значение 1 соответствующей переменной и выходим из цикла
        if [[ -n "$(which "$(echo "${list_dialog_sendmsg[$num_lds]}" | cut -d ';' -f 1)" 2>/dev/null)" ]]; then
          eval "let $(echo "${list_dialog_sendmsg[$num_lds]}" | cut -d ';' -f 2)=1"
          break
        fi
      done
    fi
  fi

  #Если сохранение логов включено, то генерируем имя файла и создаем его. Если будет ошибка, например нет прав, то выключаем сохранение лога
  if [[ "$log_create" -eq "1" ]]; then
    log_file="$dir_logs/sync-$dt_name.log"
    echo -n '' >"$log_file" && chmod 700 "$log_file" && let log_create=1 || let log_create=0
  fi

  #Если сохранение лога включено, выводим сообщение и записываем список путей синхронизации в лог файл.
  if [[ "$log_create" -eq "1" ]]; then
    echo -e "\nВключено сохранение log файла: $log_file\n"

    echo "Количество путей для синхронизации: ${#list_sync[@]}" >>"$log_file"

    printf '%s\n' "${list_sync[@]}" | cut -d '|' -f1 >>"$log_file"
  else
    echo -e "\nСохранение log файла отключено\n"
  fi

  #Параметры синхронизации rsync
  rsync_param_list=($(cat "$file_rsync_param"))

  #Текст сообщения для показа
  msgtext='Запущено выполнение резервного копирования. Не выключайте устройство.'

  send_msg_current_user

  if [[ "$wait_file_del" -ne "2" ]]; then
    if [[ -f "$file_block" ]]; then

      if [[ "$wait_file_del" -eq "1" ]]; then
        echo -e "\nСинхронизация уже выполняется. Ожидание удаления файла блокировки ($file_block)" >&2

        while [[ -f "$file_block" ]]; do
          sleep 15
        done
      else
        echo -e "\nСинхронизация уже выполняется. Файл блокировки ($file_block)" >&2
        exit 1
      fi
    else
      touch "$file_block"
    fi
  fi

  #Выход при ошибке синхронизации
  exit_on_err_sync="$(sed -nr "{ :l /exit_on_err_sync[ ]*=/ { s/[^=]*=[ ]*//; p; q;}; n; b l;}" "$file_conf")"

  [[ "$exit_on_err_sync" =~ ^[1]$ ]] || exit_on_err_sync="0"

  #Каталог с файлами ошибок синхронизации
  dir_err_sync="$userdir_rsync_backup/err_sync"

  #Путь к файлу с ошибками синхронизации
  file_err_sync="$dir_err_sync/$dt_name.log"

  #Функция синхронизации
  function run_sync {
    #Выполнение команды синхронизации
    eval "rsync "$(echo "${rsync_recursive}${rsync_param_custom[@]}")" $rsyncconcmd || err_sync=\"\$?\""

    #Если код завершения rsync не равен 0
    if [[ "$err_sync" -ne "0" ]]; then

      #Если файл существует, то добавление строки в файл
      if [[ -f "$file_err_sync" ]]; then
        echo "$(date +"%Y%m%d-%H%M%S.%3N")|$sync_dir|$path_sync|$err_sync" >>"$file_err_sync"
      else
        #Если файл не существует, то создаем каталог, т.к. его может не быть и добавляем в файл строки.
        mkdir -p "$dir_err_sync" && echo "Дата-Время|Каталог для синхронизации|Синхронизируемый путь|Код выхода rsync
$(date +"%Y%m%d-%H%M%S.%3N")|$sync_dir|$path_sync|$err_sync$([[ "$exit_on_err_sync" = "1" ]] && echo -e "\nПринудительное завершение при ошибке сихронизации")" >>"$file_err_sync"
      fi

      #Завершить после первой ошибки, если указано в настройках.
      if [[ "$exit_on_err_sync" -eq "1" ]]; then

        if [[ "$wait_file_del" -ne "2" ]]; then
          rm -f "$file_block"
        fi

        #Текст сообщения для показа
        msgtext="Произошла ошибка при синхронизации. Лог в файле: $file_err_sync"

        send_msg_current_user
        sleep 5

        err_msg="$msgtext. "
        exit_script
      fi
    fi
  }

  for ((s = 0; s < ${#list_sync[@]}; s++)); do

    path_sync="$(cut -d '|' -f1 <<<"${list_sync[$s]}")"

    rsync_param_custom=()

    list_num_string_param=()

    if [[ "${#rsync_param_list[@]}" -gt "0" ]]; then

      if [[ "$(cut -d '|' -f2 <<<"${list_sync[$s]}" | tr ',' '\n' | grep -x '0' | wc -l)" -eq "0" ]]; then

        list_num_string_param=($(cut -d '|' -f2 <<<"${list_sync[$s]}" | tr ',' '\n' | grep -Ev '^$'))

        #Минусуем от всех значений 1, т.к. значение указывает на номера строк, которые начинаются с 1, а массив начинается с 0
        for ((e = 0; e < ${#list_num_string_param[@]}; e++)); do
          list_num_string_param[$e]="$(expr ${list_num_string_param[$e]} - 1)"
        done

        for ((w = 0; w < ${#list_num_string_param[@]}; w++)); do

          if [[ "${list_num_string_param[$w]}" -lt "${#rsync_param_list[@]}" ]]; then
            rsync_param_custom[${#rsync_param_custom[@]}]="${rsync_param_list[${list_num_string_param[$w]}]}"
          fi
        done
      else
        rsync_param_custom[0]="-avczhlptx --delete --force --timeout=60"
      fi
    else
      rsync_param_custom[0]="-avczhlptx --delete --force --timeout=60"
    fi

    if [[ -d "$path_sync" ]]; then
      rsync_recursive='-r '
    else
      rsync_recursive=''
    fi

    err_sync="0"
    echo -e "\nСинхронизация ($(expr $s + 1) из ${#list_sync[@]}): $path_sync"
    echo -e "\nПараметры синхронизации: ${rsync_param_custom[@]}"

    #Вызов функции с логированием, если оно включено. Иначе просто вызов функции.
    if [[ "$log_create" -eq "1" ]]; then
      echo -e "\nСинхронизация ($(expr $s + 1) из ${#list_sync[@]}): $path_sync" >>"$log_file"
      echo -e "\nПараметры синхронизации: ${rsync_param_custom[@]}" >>"$log_file"
      run_sync > >(tee -a "$log_file")
    else
      run_sync
    fi
  done

  #Оставляем записи о 30 последних синхронизациях.
  #Старая реализация удаления строк при хранении записей в 1 файле. Не используется (не подходит при выполнении нескольких копий скрипта).
  #eval "sed -i -n '$(grep -n "^Раздел ошибок синхронизации$" "$file_err_sync" | sort -r -V | head -n 30 | tail -1 | cut -d ":" -f 1),\$p' \"$file_err_sync\""

  cd "$dir_err_sync" 2>/dev/null

  #Если переход в каталог успешен, то оставить 100 последних по дате файлов
  if [[ "$?" -eq "0" ]]; then
    for del_file in $(find . -maxdepth 1 -type f -print0 | xargs -0 ls --quoting-style=literal -1 -t | tail -n +101); do
      rm -f "$del_file"
    done
  fi

  cd "$dir_runscript"

  #Если num_save_sync больше 0. Оставить указанное в переменной количество резервных копий (сортировка по дате от новых к старым), остальные удалить.
  if [[ "$num_save_sync" -gt "0" ]]; then

    #Если используется локальная синхронизация
    if [[ "$use_local_sync" -eq "1" ]]; then
      cd "$(dirname "$sync_dir")"

      #Если поддиректория с именем хоста не создается
      if [[ "$no_create_subdir" -eq "1" ]]; then

        #Поиск (отсеивание каталогов по фильтру) и удаление лишних директорий
        for del_dir_name in $(ls --quoting-style=literal -1 -t -d */ | grep "^$USER-$(hostname)-" | tail -n +$(expr $num_save_sync + 1)); do
          rm -fR "$del_dir_name"
        done
      else
        #Если поддиректория с именем хоста создается
        for del_dir_name in $(ls --quoting-style=literal -1 -t -d */ | tail -n +$(expr $num_save_sync + 1)); do
          rm -fR "$del_dir_name"
        done
      fi

      cd "$dir_runscript"
    else
      #Если выполняется синхронизация по сети
      #Выполняем команду удаления лишних каталогов на сервере
      sshcmd[2]="export HISTFILE=/dev/null; cd \"$(dirname "$sync_dir")\"; for del_dir_name in \$(ls --quoting-style=literal -1 -t -d */ |$([[ "$no_create_subdir" -eq "1" ]] && echo " grep \"^$USER-$(hostname)-\" |") tail -n +$(expr $num_save_sync + 1)); do rm -fR \"\$del_dir_name\"; done"

      let sshcmdnum=2
      eval "$sshconcmd"
    fi
  fi

  #Удаление файла блокировки, если запуск скрипта выполнялся без игнорирования файла
  if [[ "$wait_file_del" -ne "2" ]]; then
    rm -f "$file_block"
  fi

  #Текст сообщения для показа
  msgtext='Резервное копирование завершено.'

  send_msg_current_user
  sleep 5
fi

echo -e "\nЗавершено"
