#!/bin/bash

if [ "$1" = "1" ]; then

echo -e "pid\tstate\tppid\tcomm"


if [ -n "$2" ]; then
  targets="/proc/$2"
else
  targets="/proc/[0-9]*"
fi

for p in $targets; do

awk '{
    pid = $1
    comm = $0
    sub(/^[^(]*\(/, "", comm)
    sub(/\).*$/, "", comm)

    rest = $0
    sub(/^.*\) /, "", rest)
    split(rest, a, " ")

    state = a[1]
    ppid  = a[2]

    print  pid, "\t" state, "\t" ppid, "\t" comm
}' $p/stat
done

exit 1


elif [ "$1" = "2" ]; then

if [ -n "$2" ]; then
  targets="/proc/$2"
else
  targets="/proc/[0-9]*"
fi

for p in $targets; do
  pid=${p#/proc/}
  name=$(cat "$p/comm" 2>/dev/null) || continue
  echo "PID: $pid  NAME: $name"
  for f in "$p"/fd/*; do
    echo "    $(readlink "$f" 2>/dev/null)"
  done
done

elif [ "$1" = "3" ]; then


# Два процесса конкурируют за одно ядро CPU, разные nice, 10 секунд работы

taskset -c 0 nice -n 0  bash -c 'while :; do echo x|md5sum>/dev/null; done' & pid1=$!
taskset -c 0 nice -n 10 bash -c 'while :; do echo x|md5sum>/dev/null; done' & pid2=$!

sleep 10

for pid in $pid1 $pid2; do
    awk '{print "PID '$pid': nice="$19", CPU тиков="$14+$15}' /proc/$pid/stat
done

kill $pid1 $pid2 2>/dev/null

fi
