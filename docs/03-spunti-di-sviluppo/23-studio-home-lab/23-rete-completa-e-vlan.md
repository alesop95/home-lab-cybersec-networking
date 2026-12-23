# La rete completa e le VLAN

Ritorno allo [studio](README.md). Punto unico del progetto di rete al 22/12/2026: che cosa si collega a che cosa, quali reti esistono, chi può parlare con chi, che cosa manca. È progettazione: switch, access point e firewall di casa non sono ancora in funzione. I dettagli restano nei documenti collegati in fondo.

## La topologia

```mermaid
flowchart TB
  NET[Internet] --> ONT[ONT Fastweb]
  ONT -->|2,5 Gbps| SEVEN[Modem Fastweb Seven]
  SEVEN -->|1 Gbps| PS5[PS5, fuori dal perimetro]
  SEVEN -.-> WIFI[Wi-Fi del Seven, fuori dal perimetro]
  SEVEN -->|LAN 4, 2,5 Gbps| FW[PC con OPNsense, preferito, acceso di giorno]
  FW -->|porta separata| DMZ[DMZ, vuota]
  FW -->|2,5 Gbps, tutte le VLAN| SW[Switch Zyxel XMG1915-10EP, da comprare]
  SW -->|porta 2| AP1[Access point piano 3]
  SW -->|porta 3| AP2[Access point piano 2]
  SW -->|porta 4| CAVO[PC via cavo, VLAN 10]
  SW -->|porta 5| NAS[NAS, VLAN 30]
  SW -->|porta 6| SRV[Server Proxmox, VLAN 30, 60 e 99]
  SW -->|porta 7| WS[Postazione principale, VLAN 10]
  SW -->|porta 8| REC[Porta di emergenza, VLAN 99]
```

Il modem dell'operatore non si può togliere né mettere in bridge, quindi il firewall sta dietro di lui. Tutto ciò che è collegato allo switch passa dal firewall quando cambia rete. La PS5 e la Wi-Fi del modem ne restano fuori: la prima per scelta, la seconda finché non si decide se spegnerla.

## Che cosa sono le VLAN

Una VLAN è una rete separata che usa gli stessi cavi delle altre. Lo switch e gli access point tengono distinto il traffico con un numero; il firewall è il solo punto in cui si passa da una rete all'altra, e decide se lasciar passare. Due apparati nella stessa VLAN si parlano invece direttamente, senza che il firewall li veda.

| VLAN | Nome | Rete | Chi ci sta | Wi-Fi |
|---|---|---|---|---|
| 10 | Casa | 10.61.10.0/24 | PC e telefoni di fiducia | CASA |
| 30 | Servizi | 10.61.30.0/24 | NAS e server | nessuna |
| 40 | IoT | 10.61.40.0/24 | TV e dispositivi smart o vecchi | IOT |
| 50 | Ospiti | 192.168.50.0/24 | chi viene a casa | OSPITI |
| 60 | Laboratorio | 192.168.60.0/24 | macchine di prova | nessuna |
| 99 | Gestione | 192.168.99.0/24 | pannelli di switch, access point, NAS e firewall | nessuna |
| porta fisica | DMZ | 10.61.20.0/24 | un eventuale servizio pubblico, oggi vuota | nessuna |

## Chi può parlare con chi

| Da | Internet | NAS | Pannelli di gestione | Altre reti di casa |
|---|---|---|---|---|
| Casa | sì | sì, solo i file | solo la postazione di amministrazione | no, salvo gli agenti di Wazuh verso il server |
| Servizi | sì | stessa rete | no, salvo la lettura dello stato degli apparati | no |
| IoT | sì | no | no | no |
| Ospiti | sì | no | no | no |
| Laboratorio | solo con apertura temporanea | no | no | no, salvo gli agenti di Wazuh se servono |
| Gestione | solo aggiornamenti | no | sì | no, salvo i registri verso Wazuh |
| DMZ | sì | no | no | no |
| Accesso da fuori, VPN | no | sì, solo i file | sì | no |

Le regole complete, porta per porta, stanno nelle [regole fra le zone](08-regole-fra-le-zone.md). Sono scritte nella forma di OPNsense; con un altro firewall cambia la forma e non il contenuto.

## Le velocità

La linea arriva fino a 2,5 Gbps in ricezione e a 1 Gbps in trasmissione, e il proprietario vuole usarla oltre 1 Gbps. Servono quindi porte da 2,5 Gbps su tutto il percorso: porta LAN 4 del modem, ingresso e uscita del firewall, switch, scheda di rete del PC. Una sola porta da 1 Gbps lungo la strada abbassa tutto a 1 Gbps. NAS e server hanno oggi schede da 1 Gbps, quindi le copie verso di loro si fermano lì.

## Il firewall: PC con OPNsense preferito, da confermare

Il firewall di casa deve avere almeno due porte da 2,5 Gbps, gestire le VLAN con regole fra una e l'altra, filtrare e registrare a quella velocità, offrire l'accesso da fuori e consumare poco. Il cloud può amministrarlo, ma non sostituirlo: il traffico fra due reti di casa non esce mai verso Internet.

| Strada | Oltre 1 Gbps | Spesa iniziale | Corrente all'anno | Esito |
|---|---|---|---|---|
| UniFi Cloud Gateway Ultra | no, 1 Gbps verso lo switch | circa 119 euro | 13-15 euro al massimo dichiarato | escluso per la velocità |
| UniFi Cloud Gateway Max | sì, cinque porte da 2,5 Gbps | 316-342 euro nei negozi italiani | 34-38 euro al massimo dichiarato | escluso per il prezzo |
| MikroTik hEX S 2025 | no, una sola porta da 2,5 Gbps su SFP | 69 dollari di listino | 11-12 euro | escluso per la velocità |
| PC con OPNsense già pronto | da provare | nessuna | 58-64 euro dalle 7 alle 24, 81-89 sempre acceso, su 38 W stimati | preferito dal 23/12/2026, se si riesce ad accenderlo da solo |
| OPNsense come macchina virtuale sul server | da provare | nessuna, se le schede bastano | si aggiunge al server, non misurato | possibile, solo se il server resta acceso |
| Mini PC con Intel N100 e quattro porte da 2,5 Gbps | sì senza blocco attacchi; con il blocco un utente misura circa 500 Mbps | 216 dollari senza RAM e disco, 332 completo, prezzi del 2023; nessun prezzo italiano letto | 26-28 euro a riposo, su 12 W | possibile, ma OPNsense resta da gestire |
| TP-Link Omada ER707-M2 | sì: 2,3 Gbps instradando, 1,5 Gbps in TCP e 1,2 in UDP con il blocco attacchi, dichiarati | circa 188 euro con IVA, più spedizione | 15-17 euro al massimo dichiarato senza USB, 7,1 W | riserva |

I costi elettrici vengono dal motore delle bollette; quelli delle ultime due righe sono stati ricalcolati il 23/12/2026 e confermati. I conti del PC firewall sono in [Quanto costa il PC firewall acceso a orario](24-costi-del-pc-firewall-a-orario.md).

Dal 23/12/2026 la strada preferita è il PC con OPNsense già pronto, acceso dalle 7 alle 24: è la più completa e non richiede acquisti. Di notte la rete dietro il firewall si ferma. Resta da verificare che il PC si possa accendere da solo la mattina, con la [procedura sul BIOS](25-verifica-bios-del-pc-firewall.md).

La riserva è l'ER707-M2. Ha una porta da 2,5 Gbps verso il modem e una verso lo switch, più porte da 1 Gbps di cui una può servire alla DMZ. È senza ventola e si amministra da una pagina web propria. La guida del produttore descrive, anche senza controller, regole fra LAN e LAN che distinguono le connessioni nuove da quelle già aperte: è ciò che serve perché la casa raggiunga il NAS e il NAS non raggiunga la casa. La gestione cloud gratuita esiste, ma la sua tabella non comprende il blocco attacchi.

Prima dell'acquisto restano da chiarire quattro punti: se senza controller una regola può indicare anche la porta, come chiedono le regole fra le zone; se il blocco attacchi guarda anche il traffico fra le VLAN; se i registri si possono inviare a Wazuh; se il blocco attacchi richiede una licenza. Il collegamento con uno switch Zyxel usa lo standard 802.1Q, ma il produttore non dichiara la prova con altre marche. WireGuard è dichiarato a 343 Mbps. Rispetto a OPNsense si perdono Suricata e la libertà di configurazione.

Le due strade con OPNsense sulle macchine esistenti usano le due schede TX201, che il proprietario vorrebbe invece montare in un PC fisso: scegliere una strada decide anche dove finiscono le schede.

## Che cosa si compra e in che ordine

| Oggetto | Stato | Prezzo letto |
|---|---|---|
| Switch Zyxel XMG1915-10EP | scelto, da comprare | circa 291 euro, ottobre 2026 |
| Due access point Zyxel NWA130BE | scelti, da comprare | 188,62-213,99 euro l'uno, ottobre 2026 |
| Firewall da 2,5 Gbps | nessun acquisto se il PC con OPNsense si accende da solo; altrimenti Omada ER707-M2 | circa 188 euro la riserva |
| Cavi verso i due access point | già posati | nessuno |

Switch e access point insieme fanno circa 668-719 euro ai prezzi di ottobre, da riverificare prima dell'ordine. L'ordine dei lavori resta quello del [piano](04-piano-di-lavoro.md): Windows sul nuovo SSD, NAS, firewall, switch e access point, server.

## Che cosa non è ancora provato

La rete non è mai stata collaudata. Restano da misurare la velocità reale oltre 1 Gbps attraverso il firewall, la copertura Wi-Fi del piano terra, che non ha un access point, e il passaggio dei telefoni da un access point all'altro. Il censimento dei dispositivi dirà se le otto porte dello switch bastano.

## Dove approfondire

| Domanda | Documento |
|---|---|
| Perché il firewall sta dietro il modem | [Doppio NAT](07-doppio-nat-dietro-modem-in-comodato.md) |
| Regole porta per porta e collaudo | [Regole fra le zone](08-regole-fra-le-zone.md) |
| Chi amministra che cosa | [Accesso amministrativo](09-accesso-amministrativo.md) |
| Specifiche di switch e access point | [Switch e access point Zyxel](03-switch-e-access-point-zyxel.md) |
| Quale PC fa che cosa | [Allocazione dell'hardware](12-allocazione-dell-hardware.md) |
| Costi del firewall e servizi cloud | [Alternative cloud al firewall fisico](22-alternative-cloud-al-firewall-fisico.md) |
