В целом все как в методичке, из папки Ansible запустить:

vagrant up

ansible-playbook nginx.yml

поменял в вагрант файле IP на 192.168.56.150, с адресом старым жиртуалбокс не хотел сеть видеть. добавил в плейбук таск на изменение днс адреса не те которые у меня работают.


'''
cou@cou-PC:~/Ansible$ vagrant reload
==> nginx: Attempting graceful shutdown of VM...
==> nginx: Checking if box 'generic/ubuntu2204' version '4.3.12' is up to date...
==> nginx: There was a problem while downloading the metadata for your box
==> nginx: to check for updates. This is not an error, since it is usually due
==> nginx: to temporary network problems. This is just a warning. The problem
==> nginx: encountered was:
==> nginx: 
==> nginx: Recv failure: Время ожидания соединения истекло
==> nginx: 
==> nginx: If you want to check for box updates, verify your network connection
==> nginx: is valid and try again.
==> nginx: Clearing any previously set forwarded ports...
==> nginx: Clearing any previously set network interfaces...
==> nginx: Preparing network interfaces based on configuration...
    nginx: Adapter 1: nat
    nginx: Adapter 2: hostonly
==> nginx: Forwarding ports...
    nginx: 8080 (guest) => 8080 (host) (adapter 1)
    nginx: 22 (guest) => 2222 (host) (adapter 1)
==> nginx: Running 'pre-boot' VM customizations...
==> nginx: Booting VM...
==> nginx: Waiting for machine to boot. This may take a few minutes...
    nginx: SSH address: 127.0.0.1:2222
    nginx: SSH username: vagrant
    nginx: SSH auth method: private key
    nginx: Warning: Connection reset. Retrying...
    nginx: Warning: Remote connection disconnect. Retrying...
==> nginx: Machine booted and ready!
==> nginx: Checking for guest additions in VM...
    nginx: The guest additions on this VM do not match the installed version of
    nginx: VirtualBox! In most cases this is fine, but in rare cases it can
    nginx: prevent things such as shared folders from working properly. If you see
    nginx: shared folder errors, please make sure the guest additions within the
    nginx: virtual machine match the version of VirtualBox you have installed on
    nginx: your host and reload your VM.
    nginx: 
    nginx: Guest Additions Version: 6.1.38
    nginx: VirtualBox Version: 7.2
==> nginx: Setting hostname...
==> nginx: Configuring and enabling network interfaces...
==> nginx: Machine already provisioned. Run `vagrant provision` or use the `--provision`
==> nginx: flag to force provisioning. Provisioners marked to run always will still run.
cou@cou-PC:~/Ansible$ ansible-playbook nginx.yml

PLAY [NGINX | Install & configure nginx] **************************************************************************************************************************************************************************

TASK [Gathering Facts] ********************************************************************************************************************************************************************************************
[WARNING]: Host 'nginx' is using the discovered Python interpreter at '/usr/bin/python3.10', but future installation of another Python interpreter could cause a different interpreter to be discovered. See https://docs.ansible.com/ansible-core/2.19/reference_appendices/interpreter_discovery.html for more information.
ok: [nginx]

TASK [Set DNS and disable DNSSEC] *********************************************************************************************************************************************************************************
ok: [nginx] => (item={'regexp': '^#?DNS=', 'line': 'DNS=8.8.8.8 1.1.1.1'})
ok: [nginx] => (item={'regexp': '^#?DNSSEC=', 'line': 'DNSSEC=no'})

TASK [Restart systemd-resolved] ***********************************************************************************************************************************************************************************
changed: [nginx]

TASK [update] *****************************************************************************************************************************************************************************************************
changed: [nginx]

TASK [NGINX | Install NGINX] **************************************************************************************************************************************************************************************
ok: [nginx]

TASK [NGINX | Create NGINX config file from template] *************************************************************************************************************************************************************
ok: [nginx]

PLAY RECAP ********************************************************************************************************************************************************************************************************
nginx                      : ok=6    changed=2    unreachable=0    failed=0    skipped=0    rescued=0    ignored=0   

cou@cou-PC:~/Ansible$ curl http://192.168.56.150:8080
<!DOCTYPE html>
<html>
<head>
<title>Welcome to nginx!</title>
<style>
    body {
        width: 35em;
        margin: 0 auto;
        font-family: Tahoma, Verdana, Arial, sans-serif;
    }
</style>
</head>
<body>
<h1>Welcome to nginx!</h1>
<p>If you see this page, the nginx web server is successfully installed and
working. Further configuration is required.</p>

<p>For online documentation and support please refer to
<a href="http://nginx.org/">nginx.org</a>.<br/>
Commercial support is available at
<a href="http://nginx.com/">nginx.com</a>.</p>

<p><em>Thank you for using nginx.</em></p>
</body>
</html>

'''