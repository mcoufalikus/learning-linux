## Домашнее задание

  

1) Создать свой RPM пакет (можно взять свое приложение, либо собрать, например, Apache с определенными опциями).
2) Создать свой репозиторий и разместить там ранее собранный RPM.


устанавливаю требуемые пакеты, скачиваю исходники nginx и nginx_brotli:
```
[cou@localhost ~]$ sudo yum install -y wget rpmdevtools rpm-build createrepo yum-utils cmake gcc git nano
...
Complete!

[cou@localhost ~]$ mkdir rpm
[cou@localhost ~]$ cd rpm/
[cou@localhost rpm]$ yumdownloader --source nginx

[root@localhost rpm]# ls
nginx-1.20.1-28.el9_8.6.alma.1.src.rpm
```

зависимости:
```
[root@localhost rpm]# rpm -Uvh nginx*.src.rpm
Updating / installing...
   1:nginx-2:1.20.1-28.el9_8.6.alma.1 

[root@localhost rpm]# yum-builddep nginx
...
Complete!
```

исходники ngx_brotli и его сборка:
```
[root@localhost rpm]# cd /root/
[root@localhost ~]# git clone --recurse-submodules -j8 https://github.com/google/ngx_brotli
Cloning into 'ngx_brotli'...

[root@localhost ~]# cd ngx_brotli/deps/brotli/
[root@localhost brotli]# mkdir out
[root@localhost brotli]# cd out/

[root@localhost out]# cmake -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DCMAKE_C_FLAGS="-Ofast -m64 -march=native -mtune=native -flto -funroll-loops -ffunction-sections -fdata-sections -Wl,--gc-sections" -DCMAKE_CXX_FLAGS="-Ofast -m64 -march=native -mtune=native -flto -funroll-loops -ffunction-sections -fdata-sections -Wl,--gc-sections" -DCMAKE_INSTALL_PREFIX=./installed ..
-- The C compiler identification is GNU 11.5.0
-- Detecting C compiler ABI info
-- Detecting C compiler ABI info - done
-- Check for working C compiler: /bin/cc - skipped
-- Detecting C compile features
-- Detecting C compile features - done
-- Build type is 'Release'
-- Performing Test BROTLI_EMSCRIPTEN
-- Performing Test BROTLI_EMSCRIPTEN - Failed
-- Compiler is not EMSCRIPTEN
-- Looking for log2 in m
-- Looking for log2 in m - found
-- Configuring done (0.8s)
-- Generating done (0.0s)
CMake Warning:
  Manually-specified variables were not used by the project:

    CMAKE_CXX_FLAGS


-- Build files have been written to: /root/ngx_brotli/deps/brotli/out

[root@localhost out]# cmake --build . --config Release -j 2 --target brotlienc
[  3%] Building C object CMakeFiles/brotlicommon.dir/c/common/constants.c.o
[  6%] Building C object CMakeFiles/brotlicommon.dir/c/common/context.c.o
...
[100%] Linking C static library libbrotlienc.a
[100%] Built target brotlienc
```

добавил в spec параметр "--add-module=/root/ngx_brotli \", собираю РПМ:
```
[root@localhost SPECS]# rpmbuild -ba nginx.spec -D 'debug_package %{nil}'
...
Wrote: /root/rpmbuild/RPMS/x86_64/nginx-mod-devel-1.20.1-28.el9.6.alma.1.x86_64.rpm
Executing(%clean): /bin/sh -e /var/tmp/rpm-tmp.AcdRDs
+ umask 022
+ cd /root/rpmbuild/BUILD
+ cd nginx-1.20.1
+ /usr/bin/rm -rf /root/rpmbuild/BUILDROOT/nginx-1.20.1-28.el9.6.alma.1.x86_64
+ RPM_EC=0
++ jobs -p
+ exit 0

[root@localhost SPECS]# ls -la /root/rpmbuild/RPMS/x86_64/
total 2040
drwxr-xr-x. 2 root root    4096 Nov  9 20:06 .
drwxr-xr-x. 4 root root      34 Nov  9 20:06 ..
-rw-r--r--. 1 root root   38643 Nov  9 20:06 nginx-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root 1045024 Nov  9 20:06 nginx-core-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root  764629 Nov  9 20:06 nginx-mod-devel-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root   21724 Nov  9 20:06 nginx-mod-http-image-filter-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root   33258 Nov  9 20:06 nginx-mod-http-perl-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root   20522 Nov  9 20:06 nginx-mod-http-xslt-filter-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root   56127 Nov  9 20:06 nginx-mod-mail-1.20.1-28.el9.6.alma.1.x86_64.rpm
-rw-r--r--. 1 root root   83456 Nov  9 20:06 nginx-mod-stream-1.20.1-28.el9.6.alma.1.x86_64.rpm
```

копия пакетов в общий каталог, установка nginx:
```
[root@localhost SPECS]# cp ~/rpmbuild/RPMS/noarch/* ~/rpmbuild/RPMS/x86_64/
[root@localhost SPECS]# cd ~/rpmbuild/RPMS/x86_64
[root@localhost x86_64]# ls
nginx-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-all-modules-1.20.1-28.el9.6.alma.1.noarch.rpm
nginx-core-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-filesystem-1.20.1-28.el9.6.alma.1.noarch.rpm
nginx-mod-devel-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-mod-http-image-filter-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-mod-http-perl-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-mod-http-xslt-filter-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-mod-mail-1.20.1-28.el9.6.alma.1.x86_64.rpm
nginx-mod-stream-1.20.1-28.el9.6.alma.1.x86_64.rpm
[root@localhost x86_64]# yum localinstall *.rpm


[root@localhost x86_64]# systemctl start nginx
[root@localhost x86_64]# systemctl status nginx
● nginx.service - The nginx HTTP and reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; disabled; preset: disabled)
     Active: active (running) since Mon 2026-11-09 20:09:33 MSK; 10s ago
    Process: 46441 ExecStartPre=/usr/bin/rm -f /run/nginx.pid (code=exited, status=0/SUCCESS)
    Process: 46442 ExecStartPre=/usr/sbin/nginx -t (code=exited, status=0/SUCCESS)
    Process: 46443 ExecStart=/usr/sbin/nginx (code=exited, status=0/SUCCESS)
   Main PID: 46444 (nginx)
      Tasks: 5 (limit: 22977)
     Memory: 7.7M (peak: 8.4M)
        CPU: 65ms
     CGroup: /system.slice/nginx.service
             ├─46444 "nginx: master process /usr/sbin/nginx"
             ├─46445 "nginx: worker process"
             ├─46446 "nginx: worker process"
             ├─46447 "nginx: worker process"
             └─46448 "nginx: worker process"

Nov 09 20:09:33 localhost.localdomain systemd[1]: Starting The nginx HTTP and reverse proxy server...
Nov 09 20:09:33 localhost.localdomain nginx[46442]: nginx: the configuration file /etc/nginx/nginx.conf>
Nov 09 20:09:33 localhost.localdomain nginx[46442]: nginx: configuration file /etc/nginx/nginx.conf tes>
Nov 09 20:09:33 localhost.localdomain systemd[1]: Started The nginx HTTP and reverse proxy server.
```

делаем свой репозиторий в /usr/share/nginx/html/repo:
```
[root@localhost ~]# mkdir /usr/share/nginx/html/repo
[root@localhost ~]# cp ~/rpmbuild/RPMS/x86_64/*.rpm /usr/share/nginx/html/repo/
[root@localhost ~]# createrepo /usr/share/nginx/html/repo/
Directory walk started
Directory walk done - 10 packages
Temporary output repo path: /usr/share/nginx/html/repo/.repodata/
Preparing sqlite DBs
Pool started (with 5 workers)
Pool finished
```


добавил в nginx.conf "index index.html index.htm; autoindex on;", проверка синтаксиса, перезапуск:
```
[root@localhost ~]# nginx -t
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
[root@localhost ~]# nginx -s reload
```

```
[root@localhost ~]# curl -a http://localhost/repo/
```

<html>
<head><title>Index of /repo/</title></head>
<body>
<h1>Index of /repo/</h1><hr><pre><a href="../">../</a>
<a href="repodata/">repodata/</a>                                          09-Nov-2026 18:54                   -
<a href="nginx-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-1.20.1-28.el9.6.alma.1.x86_64.rpm</a>            09-Nov-2026 18:49               38643
<a href="nginx-all-modules-1.20.1-28.el9.6.alma.1.noarch.rpm">nginx-all-modules-1.20.1-28.el9.6.alma.1.noarch..&gt;</a> 09-Nov-2026 18:49                9737
<a href="nginx-core-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-core-1.20.1-28.el9.6.alma.1.x86_64.rpm</a>       09-Nov-2026 18:49             1045024
<a href="nginx-filesystem-1.20.1-28.el9.6.alma.1.noarch.rpm">nginx-filesystem-1.20.1-28.el9.6.alma.1.noarch.rpm</a> 09-Nov-2026 18:49               11339
<a href="nginx-mod-devel-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-mod-devel-1.20.1-28.el9.6.alma.1.x86_64.rpm</a>  09-Nov-2026 18:49              764629
<a href="nginx-mod-http-image-filter-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-mod-http-image-filter-1.20.1-28.el9.6.alm..&gt;</a> 09-Nov-2026 18:49               21724
<a href="nginx-mod-http-perl-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-mod-http-perl-1.20.1-28.el9.6.alma.1.x86_..&gt;</a> 09-Nov-2026 18:49               33258
<a href="nginx-mod-http-xslt-filter-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-mod-http-xslt-filter-1.20.1-28.el9.6.alma..&gt;</a> 09-Nov-2026 18:49               20522
<a href="nginx-mod-mail-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-mod-mail-1.20.1-28.el9.6.alma.1.x86_64.rpm</a>   09-Nov-2026 18:49               56127
<a href="nginx-mod-stream-1.20.1-28.el9.6.alma.1.x86_64.rpm">nginx-mod-stream-1.20.1-28.el9.6.alma.1.x86_64.rpm</a> 09-Nov-2026 18:49               83456
</pre><hr></body>
</html>

добавляю репозиторий в /etc/yum.repos.d:
```
[root@localhost ~]# cat >> /etc/yum.repos.d/otus.repo << EOF
> [otus]
name=otus-linux
baseurl=http://localhost/repo
gpgcheck=0
enabled=1
EOF
[root@localhost ~]# cat /etc/yum.repos.d/otus.repo 

[otus]
name=otus-linux
baseurl=http://localhost/repo
gpgcheck=0
enabled=1
[root@localhost ~]# yum repolist enabled | grep otus
otus                             otus-linux
```

добавляю percona-release в репозиторий:
```
[root@localhost ~]# cd /usr/share/nginx/html/repo/
[root@localhost repo]# wget https://repo.percona.com/yum/percona-release-latest.noarch.rpm
--2026-11-09 22:15:53--  https://repo.percona.com/yum/percona-release-latest.noarch.rpm
Resolving repo.percona.com (repo.percona.com)... 49.12.125.205, 2a01:4f8:242:5792::2
Connecting to repo.percona.com (repo.percona.com)|49.12.125.205|:443... connected.
HTTP request sent, awaiting response... 200 OK
Length: 29844 (29K) [application/x-redhat-package-manager]
Saving to: ‘percona-release-latest.noarch.rpm’

percona-release-latest.no 100%[=====================================>]  29.14K  --.-KB/s    in 0.06s   

2026-11-09 22:15:54 (508 KB/s) - ‘percona-release-latest.noarch.rpm’ saved [29844/29844]
```

обновление списка пакетов репозитория:
```
[root@localhost repo]# createrepo /usr/share/nginx/html/repo/
Directory walk started
Directory walk done - 11 packages
Temporary output repo path: /usr/share/nginx/html/repo/.repodata/
Preparing sqlite DBs
Pool started (with 5 workers)
Pool finished
[root@localhost repo]# yum makecache
AlmaLinux 9 - AppStream                                                 7.4 kB/s | 4.2 kB     00:00    
AlmaLinux 9 - AppStream                                                 3.8 MB/s |  33 MB     00:08    
AlmaLinux 9 - BaseOS                                                    7.3 kB/s | 3.8 kB     00:00    
AlmaLinux 9 - Extras                                                    6.4 kB/s | 3.3 kB     00:00    
otus-linux                                                              1.8 MB/s | 3.0 kB     00:00    
otus-linux                                                              353 kB/s | 7.2 kB     00:00    
Metadata cache created.
[root@localhost repo]# yum list | grep otus
percona-release.noarch                               1.0-34                                otus  
```

и установка:
```
[root@localhost repo]# yum install -y percona-release.noarch
Last metadata expiration check: 0:00:51 ago on Mon Nov  9 22:18:39 2026.
Dependencies resolved.
========================================================================================================
 Package                        Architecture          Version                 Repository           Size
========================================================================================================
Installing:
 percona-release                noarch                1.0-34                  otus                 29 k
...
Installed:
  percona-release-1.0-34.noarch                                                                         

Complete!
```
