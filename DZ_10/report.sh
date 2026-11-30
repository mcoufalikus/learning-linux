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

