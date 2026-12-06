Домашнее задание "управление процессами"

Вариант 1. Реализация аналога ps ax

    Создайте скрипт, который получает информацию о процессах через файловую систему /proc.
    Реализуйте вывод не менее следующих полей: PID, PPID, состояние процесса, имя или команда запуска.
    Проверьте работу скрипта на запущенной системе.
    Зафиксируйте пример результата работы.

🟡 Ожидаемый результат:

рабочий скрипт, выводящий список процессов по данным из /proc.


Вариант 2. Реализация аналога lsof

    Создайте скрипт, который определяет открытые файлы процессов через /proc.
    Реализуйте вывод минимум следующих данных: PID процесса, имя процесса, путь к открытому файлу
    Проверьте работу скрипта на запущенной системе.
    Зафиксируйте пример результата работы.

🟡 Ожидаемый результат:

рабочий скрипт, отображающий открытые файлы процессов.


Вариант 3. Конкурирующие процессы по CPU и nice

    Создайте скрипт, запускающий два процесса, конкурирующих за процессорное время.
    Назначьте процессам разные значения nice.
    Выполните несколько запусков с разными параметрами приоритета.
    Зафиксируйте время выполнения и сравните результаты.

🟡 Ожидаемый результат:

рабочий скрипт, демонстрирующий влияние nice на выполнение CPU-нагрузки.

скрипт ждет при запуске параметр 1,2 или 3 - соответствует варианту.

варианты 1,2 можно запускать с указанием конкретного PID-a, иначе будет весь список.

пример результатов работы скрипта:
cou@cou-PC:~$ bash dz_proc.sh 1 1
pid	state	ppid	comm
1 	S 	0 	systemd
cou@cou-PC:~$ bash dz_proc.sh 2 1
PID: 1  NAME: systemd
    
cou@cou-PC:~$ bash dz_proc.sh 2 123
PID: 123  NAME: migration/17

cou@cou-PC:~$ pgrep firefox
4184
cou@cou-PC:~$ bash dz_proc.sh 2 4184
PID: 4184  NAME: firefox-esr
    /dev/null
    socket:[48421]
    socket:[76019]
    anon_inode:[eventpoll]
    anon_inode:[eventfd]
    anon_inode:[eventpoll]
    anon_inode:[eventfd]
    anon_inode:[eventpoll]
    socket:[57827]
    anon_inode:[eventfd]
    /home/cou/.mozilla/firefox/41zzjfe0.default-esr/storage/default/https+++chat.deepseek.com/ls/data.sqlite
    /usr/lib/firefox-esr/browser/extensions/langpack-ru@firefox-esr.mozilla.org.xpi
    /home/cou/.cache/nvidia/GLCache/63665667c3d49162abb8dab95e2ccaa9/d73092a6415b0ad8/f35e6a48c63c96b3.bin
    anon_inode:[eventfd]
    /home/cou/.mozilla/firefox/41zzjfe0.default-esr/places.sqlite-wal
    /home/cou/.mozilla/firefox/41zzjfe0.default-esr/extensions/firefox@tampermonkey.net.xpi
...

cou@cou-PC:~$ bash dz_proc.sh 3
PID 461795: nice=0, CPU тиков=89
PID 461797: nice=10, CPU тиков=16
