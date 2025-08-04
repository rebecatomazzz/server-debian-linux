#!/bin/bash

# Função para configurar o DNS

configure_dns() {
echo "Configurando DNS..."
echo "Configuração de IP"
read -p "Informe o endereço IP: " ip
read -p "Informe a máscara de sub-rede: " netmask
# Configure o IP e a máscara de sub-rede
ifconfig eth0 "$ip" netmask "$netmask"
echo "IP configurado com sucesso."
read -s -n 1 -p "Pressione qualquer tecla para continuar..."
echo "Configuração da Sources.list"
# Configure a Sources.list (por exemplo, usando nano)
nano /etc/apt/sources.list
echo "Sources.list configurada com sucesso."
read -s -n 1 -p "Pressione qualquer tecla para continuar..."
echo "Instalando servidor DNS (BIND9)"
apt-get update
apt-get install bind9 -y
systemctl enable bind9
systemctl start bind9
echo "Servidor DNS (BIND9) instalado e iniciado com sucesso."
read -s -n 1 -p "Pressione qualquer tecla para continuar..."
echo "Criando zona DNS"
read -p "Informe o nome da zona (exemplo.com): " zona
read -p "Informe o arquivo de zona (exemplo.zone): " arquivo_zone

# Criar o arquivo de zona
echo "\\$TTL 86400" > /etc/bind/$arquivo_zone
echo "@   IN  SOA ns1.$zona. admin.$zona. (" >> /etc/bind/$arquivo_zone
echo "                  1         ; Serial" >> /etc/bind/$arquivo_zone
echo "             604800         ; Refresh" >> /etc/bind/$arquivo_zone
echo "              86400         ; Retry" >> /etc/bind/$arquivo_zone
echo "            2419200         ; Expire" >> /etc/bind/$arquivo_zone
echo "             604800 )       ; Negative Cache TTL" >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "; Name servers" >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "      IN      NS      ns1.$zona." >> /etc/bind/$arquivo_zone
echo "      IN      NS      ns2.$zona." >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "; Name servers IPs" >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "ns1       IN      A       SEU_IP1" >> /etc/bind/$arquivo_zone
echo "ns2       IN      A       SEU_IP2" >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "; Mail exchanger" >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "@         IN      MX      10      mail.$zona." >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "; Addresses" >> /etc/bind/$arquivo_zone
echo ";" >> /etc/bind/$arquivo_zone
echo "www       IN      A       SEU_IP3" >> /etc/bind/$arquivo_zone
echo "mail      IN      A       SEU_IP4" >> /etc/bind/$arquivo_zone

# Adicionar a zona ao arquivo named.conf.local
echo "zone \\"$zona\\" {" >> /etc/bind/named.conf.local
echo "    type master;" >> /etc/bind/named.conf.local
echo "    file \\"/etc/bind/$arquivo_zone\\";" >> /etc/bind/named.conf.local
echo "};" >> /etc/bind/named.conf.local

systemctl reload bind9

echo "Zona DNS criada com sucesso."
read -s -n 1 -p "Pressione qualquer tecla para continuar..."
echo "Editando arquivo de zona DNS"
read -p "Informe o nome da zona (exemplo.com): " zona
arquivo_zone="$zona.zone"

# Abra o arquivo de zona para edição (por exemplo, usando nano)
nano "/etc/bind/$arquivo_zone"

systemctl reload bind9

echo "Arquivo de zona DNS editado com sucesso."
read -s -n 1 -p "Pressione qualquer tecla para continuar..."
echo "Informações do servidor DNS (BIND9)"
named -v
systemctl status bind9
read -s -n 1 -p "Pressione qualquer tecla para continuar..."
}

# Função para configurar o DHCP

configure_dhcp() {
echo "Configurando DHCP..."
echo "Configurando Server DHCP..."

sleep 2

# Configuração de ip estatico - 2 NIC - VM

sed -i '12c\iface enp0s3 inet static' /etc/network/interfaces

sed -i '13c\address 192.168.0.3/24' /etc/network/interfaces

#Reiniciar a placa de Rede

systemctl restart networking.service

# Criando bkp do arquivo dhcp.conf

mv -f /etc/dhcp/dhcpd.conf /etc/dhcp/dhcpd-bkpconf

# Criar novo arquivo

touch /etc/dhcp/dhcpd.conf

cat <<conf >> "/etc/dhcp/dhcpd.conf"

option domain-name "senai.local";

option domain-name-serverS 8.8.8.8,192.168.0.50;

default-lease-time 86400;

authoritative;

subnet 192.168.0.0 netmask 255.255.255.0 {

range 192.168.0.10 192.168.0.252;

option subnet-mask 255.255.255.0;

option routers 192.168.0.3;

}

conf

# Indicar a placa de Rede

echo -e "INTERFACESv4=\"enp0s3\"\nINTERFACESv6=\"\"" > /etc/default/isc-dhcp-server

echo "DHCP configurado com sucesso !!"

sleep 2

echo "Agora é importante desligar a maquina"

echo "Ao inicia-la açtere a configuração de placa de rede..."

echo "Bye Bye ..."

sleep 3

init 0

;;
}

# Função para configurar o servidor web

configure_web_server() {
echo "Configurando servidor web..."
server_root="/var/www/html"
server_port="80"
index_page="index.html"

#titulo

echo "Iniciando servidor Nginx"

#validar permissão

if ["$EUID" -ne 0]; then
echo "Necessario permissão elevada"
sleep 4
exit 1
fi

#update

echo "atualizando apt-get"
apt-get  update -y && apt-get upgrade -y
sleep 3

#VERIFICAR SE O APACHE EXISTE

if ! command -v nginx;then
echo  "o servidor não está instalado"
echo "instalando servidor..."

```
    apt-get install nginx -y
    sleep 4

```

else
echo "nginx ja esta instalado"
fi

#validar se o diretorio existe

if [[ ! -d "$server_root"   ]];then
echo " criando diretorio do servidor"
mkdir -p "$server_root"
sleep 3
fi

#valida arquivo index.html

if [[ ! -f "$server_root/$index_page"   ]];then

```
    echo "criando a pagina de inicial"
    sleep 3
    echo "<hmtl><body><h1> bem vindos </h1></body></html>" >"$server_root/$index_page"
    sleep 3

```

fi

#iniciar o servidor

echo "iniciando o servidor $server_port "
systemctl start nginx
sleep 3

#exibir informações

echo "o servidor web esta em excução."
echo "diretorio raiz do server: $server_root"
echo "porta do server: $server_port"
echo "pagina raiz padrao: $index_page"

sleep 3

rm "$0"
}

# Função principal do menu

main_menu() {
clear
echo "Menu de Automação de Serviços"
echo "1. Configurar DNS"
echo "2. Configurar DHCP"
echo "3. Configurar Servidor Web"
echo "4. Reiniciar Serviços"
echo "5. Sair"

```
read -p "Escolha uma opção (1-5): " choice

case $choice in
    1) configure_dns ;;
    2) configure_dhcp ;;
    3) configure_web_server ;;
    4) restart_services ;;
    5) exit ;;
    *) echo "Opção inválida. Tente novamente." ;;
esac

# Chama o menu novamente após a execução da opção escolhida
main_menu

```

}

# Função para reiniciar os serviços

restart_services() {
echo "Reiniciando serviços..."
sudo systemctl restart named
sudo systemctl restart isc-dhcp-server
sudo systemctl restart apache2
echo "Serviços reiniciados com sucesso."
}

# Chama o menu principal

main_menu
