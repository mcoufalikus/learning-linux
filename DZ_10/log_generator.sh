#!/bin/bash

LOG="/home/cou/downloads/access-4560-644067.log"
LOG2="/home/cou/downloads/access.log"

line=$(shuf -n 1 "$LOG") #взяли рандомную строку

ts=$(LC_ALL=C date +"[%d/%b/%Y:%H:%M:%S %z]") #сформировали таймстамп

new_line=$(printf '%s\n' "$line" | sed -E "s#\[[0-9]{2}/[A-Za-z]{3}/[0-9]{4}:[0-9]{2}:[0-9]{2}:[0-9]{2} [+-][0-9]{4}\]#$ts#") #подмена таймстампа на актуальный

echo "$new_line" >> "$LOG2" #пишем в лог
