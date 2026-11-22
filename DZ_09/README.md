- Написать service, который будет раз в 30 секунд мониторить лог на предмет наличия ключевого слова (файл лога и ключевое слово должны задаваться в /etc/default).
- Установить spawn-fcgi и создать unit-файл (spawn-fcgi.sevice) с помощью переделки init-скрипта ([https://gist.github.com/cea2k/1318020](https://gist.github.com/cea2k/1318020 "https://gist.github.com/cea2k/1318020")).
- Доработать unit-файл Nginx (nginx.service) для запуска нескольких инстансов сервера с разными конфигурационными файлами одновременно.


создаю файл: 
```
root@nfsc:~# vi /etc/default/my_watchlog


WORD="ALERT"
LOG=/var/log/watchlog.log
```

создаю файл: root@nfsc:~# vi /var/log/watchlog.log
заполнил текстом, добавил в текст 'ALERT'

создаю файл: root@nfsc:~# vi /opt/watchlog.sh
```
root@nfsc:~# cat /opt/watchlog.sh 
#!/bin/bash

WORD=$1
LOG=$2
DATE=`date`

if grep $WORD $LOG &> /dev/null
	then
		logger "$DATE: I found word $WORD in $LOG"
	else
		
		exit 0
fi
```

юнит сервиса и юнит таймера:
```
root@nfsc:~# vi /etc/systemd/system/watchlog.service
root@nfsc:~# vi /etc/systemd/system/watchlog.timer

root@nfsc:~# cat /etc/systemd/system/watchlog.service
[Unit]
Description=My watchlog service
[Service]
Type=oneshot
EnvironmentFile=/etc/default/my_watchlog
ExecStart=/opt/watchlog.sh $WORD $LOG

root@nfsc:~# cat /etc/systemd/system/watchlog.timer
[Unit]
Description=Запускаем скрипт поиска в логе ключевого слова, каждые 30 секунд
[Timer]
OnUnitActiveSec=30
Unit=watchlog.service
[Install]
WantedBy=multy-user.target

root@nfsc:~# systemctl enable watchlog.timer 
Created symlink '/etc/systemd/system/multy-user.target.wants/watchlog.timer' → '/etc/systemd/system/watchlog.timer'.
Unit /etc/systemd/system/watchlog.timer is added as a dependency to a non-existent unit multy-user.target.

root@nfsc:~# systemctl start watchlog.timer 

root@nfsc:~# systemctl status watchlog.timer 
● watchlog.timer - Запускаем скрипт поиска в логе ключевого слова, каждые 30 секунд
     Loaded: loaded (/etc/systemd/system/watchlog.timer; enabled; preset: enabled)
     Active: active (elapsed) since Wed 2026-11-18 19:21:55 MSK; 7s ago
 Invocation: f8ac66933c9d47e2b885eed548735009
    Trigger: n/a
   Triggers: ● watchlog.service

Nov 18 19:21:55 nfsc systemd[1]: Started watchlog.timer - Запускаем скрипт поиска в логе ключевого слова, каждые 30 секунд.
```

проверка что работает:
```
root@nfsc:~# journalctl -u watchlog.service -n 20 --no-pager

Nov 18 19:59:10 nfsc systemd[1]: Starting watchlog.service - My watchlog service...
Nov 18 19:59:10 nfsc root[2336]: Wed Nov 18 19:59:10 MSK 2026: I found word ALERT in /var/log/watchlog.log
Nov 18 19:59:10 nfsc systemd[1]: watchlog.service: Deactivated successfully.
Nov 18 19:59:10 nfsc systemd[1]: Finished watchlog.service - My watchlog service.
Nov 18 20:00:03 nfsc systemd[1]: Starting watchlog.service - My watchlog service...
Nov 18 20:00:03 nfsc root[2345]: Wed Nov 18 20:00:03 MSK 2026: I found word ALERT in /var/log/watchlog.log
Nov 18 20:00:03 nfsc systemd[1]: watchlog.service: Deactivated successfully.
Nov 18 20:00:03 nfsc systemd[1]: Finished watchlog.service - My watchlog service.
```


ставлю spawn-fcgi и его зависимости:
```
root@nfsc:~# apt install spawn-fcgi php php-cgi php-cli apache2 libapache2-mod-fcgid -y  
```

качаю Init скрипт:
```
root@nfsc:~# wget -P /usr/bin/ https://gist.githubusercontent.com/cea2k/1318020/raw/6563444afbaa82c75019023162afce3368f02f29/php_cgi
--2026-11-19 16:24:19--  https://gist.githubusercontent.com/cea2k/1318020/raw/6563444afbaa82c75019023162afce3368f02f29/php_cgi
Resolving gist.githubusercontent.com (gist.githubusercontent.com)... 185.199.109.133, 185.199.110.133, 185.199.111.133, ...
Connecting to gist.githubusercontent.com (gist.githubusercontent.com)|185.199.109.133|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 1629 (1.6K) [text/plain]
Saving to: ‘/usr/bin/php_cgi’

php_cgi             100%[===================>]   1.59K  --.-KB/s    in 0s      

2026-11-19 16:24:20 (22.8 MB/s) - ‘/usr/bin/php_cgi’ saved [1629/1629]
```

файл настроек для юнита:
```
root@nfsc:~# cat > /etc/spawn-fcgi/fcgi.conf
SOCKET=/var/run/php-fcgi.sock
OPTIONS="-u www-data -g www-data -s $SOCKET -S -M 0600 -C 32 -F 1 -- /usr/bin/php-cgi"
```

сам юнит:
```
root@nfsc:~# cat > /etc/systemd/system/spawn-fcgi.service
[Unit]
Description=Spawn-fcgi startup service by Otus
After=network.target

[Service]
Type=simple
PIDFile=/var/run/spawn-fcgi.pid
EnvironmentFile=/etc/spawn-fcgi/fcgi.conf
ExecStart=/usr/bin/spawn-fcgi -n $OPTIONS
KillMode=process

[Install]
WantedBy=multi-user.target
```

запуск, проверка:
```
root@nfsc:~# systemctl start spawn-fcgi.service 
root@nfsc:~# systemctl status spawn-fcgi.service 
● spawn-fcgi.service - Spawn-fcgi startup service by Otus
     Loaded: loaded (/etc/systemd/system/spawn-fcgi.service; disabled; preset: enabled)
     Active: active (running) since Thu 2026-11-19 16:43:28 MSK; 8s ago
 Invocation: e0f2e10fe7ad462db536b8edd91324fd
   Main PID: 28602 (php-cgi)
      Tasks: 33 (limit: 1892)
     Memory: 15.3M (peak: 15.3M)
        CPU: 50ms
     CGroup: /system.slice/spawn-fcgi.service
             ├─28602 /usr/bin/php-cgi
...
             └─28635 /usr/bin/php-cgi

Nov 19 16:43:28 nfsc systemd[1]: Started spawn-fcgi.service - Spawn-fcgi startup service by Otus.
```

ставлю nginx:
```
root@nfsc:~# apt install nginx -y
...
root@nfsc:~# systemctl status nginx.service 
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
     Active: active (running) since Thu 2026-11-19 16:52:33 MSK; 6min ago
 Invocation: 70f8a30da0114770a7bd64a663dc0f94
       Docs: man:nginx(8)
    Process: 29506 ExecStartPre=/usr/sbin/nginx -t -q -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
    Process: 29507 ExecStart=/usr/sbin/nginx -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
   Main PID: 29509 (nginx)
      Tasks: 3 (limit: 1892)
     Memory: 3M (peak: 3.3M)
        CPU: 38ms
     CGroup: /system.slice/nginx.service
             ├─29509 "nginx: master process /usr/sbin/nginx -g daemon on; master_process on;"
             ├─29510 "nginx: worker process"
             └─29511 "nginx: worker process"

Nov 19 16:52:33 nfsc systemd[1]: Starting nginx.service - A high performance web server and a reverse proxy server...
Nov 19 16:52:33 nfsc systemd[1]: Started nginx.service - A high performance web server and a reverse proxy server.
```
юнит:
```
root@nfsc:~# cat > /etc/systemd/system/nginx@.service
[Unit]
Description=A high performance web server and a reverse proxy server
Documentation=man:nginx(8)
After=network.target nss-lookup.target

[Service]
Type=forking
PIDFile=/run/nginx-%I.pid
ExecStartPre=/usr/sbin/nginx -t -c /etc/nginx/nginx-%I.conf -q -g 'daemon on; master_process on;'
ExecStart=/usr/sbin/nginx -c /etc/nginx/nginx-%I.conf -g 'daemon on; master_process on;'
ExecReload=/usr/sbin/nginx -c /etc/nginx/nginx-%I.conf -g 'daemon on; master_process on;' -s reload
ExecStop=-/sbin/start-stop-daemon --quiet --stop --retry QUIT/5 --pidfile /run/nginx-%I.pid
TimeoutStopSec=5
KillMode=mixed

[Install]
WantedBy=multi-user.target
```

копии дефолтного конфига и их правки:
```
root@nfsc:~# cp /etc/nginx/nginx.conf /etc/nginx/nginx-first.conf 
root@nfsc:~# cp /etc/nginx/nginx.conf /etc/nginx/nginx-second.conf 

root@nfsc:~# sed -i 's/nginx.pid/nginx-first.pid/' /etc/nginx/nginx-first.conf

root@nfsc:~# sed -i 's|include /etc/nginx/sites-enabled|#include /etc/nginx/sites-enabled|' /etc/nginx/nginx-first.conf

root@nfsc:~# sed -i '/http {/{n;a\
    server {\
        listen 9000;\
    }
}' /etc/nginx/nginx-first.conf


root@nfsc:~# sed -i 's/nginx.pid/nginx-first.pid/' /etc/nginx/nginx-second.conf 

root@nfsc:~# sed -i 's|include /etc/nginx/sites-enabled|#include /etc/nginx/sites-enabled|' /etc/nginx/nginx-second.conf  

root@nfsc:~# sed -i '/http {/{n;a\
    server {\
        listen 9001;\
    }
}' /etc/nginx/nginx-second.conf
```

запускаю, проверяю:
```
root@nfsc:~# systemctl start nginx@first
root@nfsc:~# systemctl start nginx@second
root@nfsc:~# ss -tnulp | grep nginx
tcp   LISTEN 0      511                              0.0.0.0:9000       0.0.0.0:*    users:(("nginx",pid=31365,fd=5),("nginx",pid=31364,fd=5),("nginx",pid=31363,fd=5))
tcp   LISTEN 0      511                              0.0.0.0:9001       0.0.0.0:*    users:(("nginx",pid=31377,fd=5),("nginx",pid=31376,fd=5),("nginx",pid=31375,fd=5))
root@nfsc:~# systemctl status nginx
nginx.service         nginx@first.service   nginx@second.service  
root@nfsc:~# systemctl status nginx@second.service 
● nginx@second.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/etc/systemd/system/nginx@.service; disabled; preset: enabled)
     Active: activating (start) since Thu 2026-11-19 19:08:42 MSK; 58s ago
        Job: 66839
 Invocation: 12d393c054fd41f98db2276d2d9d6906
       Docs: man:nginx(8)
    Process: 31372 ExecStartPre=/usr/sbin/nginx -t -c /etc/nginx/nginx-second.conf -q -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
    Process: 31374 ExecStart=/usr/sbin/nginx -c /etc/nginx/nginx-second.conf -g daemon on; master_process on; (code=exited, status=0/SUCCESS)
      Tasks: 3 (limit: 1892)
     Memory: 2.9M (peak: 3.4M)
        CPU: 37ms
     CGroup: /system.slice/system-nginx.slice/nginx@second.service
             ├─31375 "nginx: master process /usr/sbin/nginx -c /etc/nginx/nginx-second.conf -g daemon on; master_process on;"
             ├─31376 "nginx: worker process"
             └─31377 "nginx: worker process"

Nov 19 19:08:42 nfsc systemd[1]: Starting nginx@second.service - A high performance web server and a reverse proxy server...
Nov 19 19:08:42 nfsc systemd[1]: nginx@second.service: Can't open PID file '/run/nginx-second.pid' (yet?) after start: No such file or directory
root@nfsc:~# ps afx | grep nginx
  31495 pts/1    S+     0:00                          \_ grep --color=auto nginx
  31363 ?        Ss     0:00 nginx: master process /usr/sbin/nginx -c /etc/nginx/nginx-first.conf -g daemon on; master_process on;
  31364 ?        S      0:00  \_ nginx: worker process
  31365 ?        S      0:00  \_ nginx: worker process

```