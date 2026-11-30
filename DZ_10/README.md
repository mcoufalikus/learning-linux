
для начала делаю скрипт имитирующий "живой" лог на основе лога из задания.
log_genrator.sh:
```
#!/bin/bash

LOG="/home/cou/downloads/access-4560-644067.log"
LOG2="/home/cou/downloads/access.log"

line=$(shuf -n 1 "$LOG") #взяли рандомную строку

ts=$(LC_ALL=C date +"[%d/%b/%Y:%H:%M:%S %z]") #сформировали таймстамп

new_line=$(printf '%s\n' "$line" | sed -E "s#\[[0-9]{2}/[A-Za-z]{3}/[0-9]{4}:[0-9]{2}:[0-9]{2}:[0-9]{2} [+-][0-9]{4}\]#$ts#") #подмена таймстампа на актуальный

echo "$new_line" >> "$LOG2" #пишем в лог
```

добавляю его в крон так чтобы каждую минуту он создавал новую запись:
```
* * * * * cou /home/cou/log_generator.sh
```

теперь файл скрипта который будет делать отчеты по этому логу.
report.sh:
```
#!/usr/bin/env bash

LOG="/home/cou/downloads/access.log"
REPORT="/home/cou/downloads/report.txt"
LOCK="/tmp/nginx-report.lock"
COUNT=10

#защита от параллельного запуска
exec {FD}>"$LOCK"
if ! flock -n "$FD"; then
    echo "Скрипт уже запущен"
    exit 1
fi

#проверка лога
if [ ! -f "$LOG" ]; then
    echo "Лог не найден: $LOG"
    exit 1
fi

#уборка старых временных файлов (их вроде как не должно быть при корректной работе, но просто на всякий случай, чтоб применить find в скрипте)
find /tmp -maxdepth 1 -name "nginx-report-*" -mmin +60 -delete 2>/dev/null

#трап (тоже очистка по завершении)
TMP=$(mktemp /tmp/nginx-report-data.XXXXXX)
cleanup() { rm -f "$TMP"; }
trap cleanup EXIT INT TERM

#последний таймстамп из прошлого отчёта + всё, что после него в логе → $TMP
if [ -f "$REPORT" ]; then
    #получаем таймстамп последней записи из предыдущего отчета
    LAST=$(head -1 "$REPORT" | sed 's/.* - //')
    #находим номер строки в логе с этим таймстампом
    LINE=$(grep -nF "$LAST" "$LOG" | tail -1 | cut -d: -f1)
    if [ -z "$LINE" ]; then
        cp "$LOG" "$TMP"           #таймстампа в логе нет — берём весь лог
    else
        tail -n +$((LINE + 1)) "$LOG" > "$TMP"
    fi
else
    cp "$LOG" "$TMP"               #первого отчёта нет — весь лог новый
fi

#если новых записей нет — старый отчёт не трогаем
if [ ! -s "$TMP" ]; then
    echo "Новых записей нет"
    exit 0
fi

#границы периода — первая и последняя строка в $TMP, поле 4 без "["
NEW_MIN=$(head -1 "$TMP" | awk '{print $4}' | tr -d '[')
NEW_MAX=$(tail -1 "$TMP" | awk '{print $4}' | tr -d '[')

#формируем отчёт:
{
    echo "Период: $NEW_MIN - $NEW_MAX"
    echo
    echo "=== Top $COUNT IP ==="
    awk '{print $1}' "$TMP" | sort | uniq -c | sort -rn | head -n "$COUNT"
    echo
    echo "=== Top $COUNT URL ==="
    awk '{print $7}' "$TMP" | sort | uniq -c | sort -rn | head -n "$COUNT"
    echo
    echo "=== HTTP коды ответов ==="
    awk '{print $9}' "$TMP" | sort | uniq -c | sort -rn
    echo
    echo "=== Ошибки сервера (5xx) ==="
    awk '$9 ~ /^5/' "$TMP" | awk '{print $7, $9}' | sort | uniq -c | sort -rn | head -n "$COUNT"
} > "$REPORT"

#шлем отчет себе на почту:
msmtp mcoufalikus@gmail.com < "$REPORT"
```

после запуска проверяю как выглядит отчет:

```
cou@cou-PC:~/downloads$ cat report.txt 
Период: 24/Nov/2026:16:53:14 - 30/Nov/2026:15:27:01

=== Top 10 IP ===
     79 109.236.252.130
     71 93.158.167.130
     70 188.43.241.106
     66 212.57.117.19
     51 62.75.198.172
     47 87.250.233.68
     41 148.251.223.21
     34 185.6.8.9
     32 95.108.181.93
     31 95.165.18.146

=== Top 10 URL ===
    268 /
    210 /wp-login.php
    109 /xmlrpc.php
     28 /robots.txt
     28 400
     18 /wp-content/uploads/2016/10/robo5.jpg
     17 /wp-includes/js/wp-embed.min.js?ver=5.0.4
     16 /favicon.ico
     15 /wp-content/uploads/2016/10/aoc-1.jpg
     14 /wp-content/uploads/2016/10/robo2.jpg

=== HTTP коды ответов ===
    894 200
    178 301
     77 404
     28 "-"
     12 500
      9 400
      5 499
      2 304
      1 403

=== Ошибки сервера (5xx) ===
      7 /wp-content/plugins/uploadify/includes/check.php 500
      5 /wp-includes/ID3/comay.php 500
```

добавляю его в крон для исполнения в начале каждого часа:

`0 * * * * cou /home/cou/report.sh`