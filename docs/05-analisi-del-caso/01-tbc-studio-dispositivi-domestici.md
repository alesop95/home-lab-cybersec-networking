# [TBC] Studio dispositivi domestici

> CENSIMENTO INCOMPLETO E ANONIMIZZATO. Diverse voci hanno solo l'intestazione; i nomi macchina, gli identificativi di dispositivo e i numeri di serie sono segnaposto secondo `.claude/rules/anonymization.md` e i valori reali vivono in `_notes/.anonymization-map.md`, non versionato. Vedi `../pendenze-aperte.md` per l'elenco delle voci da completare.

Riscritto l'8/10/2026 come documento di progetto (ADR-020, ADR-021): le descrizioni storiche restano, e sotto ciascun dispositivo c'è la sua scheda a campi fissi, secondo il modello di [Scheda dispositivo](02-scheda-dispositivo.md). Le schede riportano i dati già presenti nel testo con la loro fonte e lasciano "da compilare" ciò che solo una raccolta o una decisione può dire. La tabella dell'inventario è aggiornata alle decisioni del 07/10/2026.

## Inventario operativo documentale, ricognizione del 22/09/2026

Questa tabella è il punto canonico per l'inventario del filone rete; le descrizioni storiche sotto restano materiale da verificare. Un apparato citato non è stato osservato online in questa sessione. Caratteristiche generiche dei prodotti e versioni OS del vecchio testo non sono automaticamente stato attuale. Nessuna scansione della rete è stata eseguita.

Gli ID sono etichette documentali, non hostname reali. La fonte `storico` è questo stesso documento; `verbale` è il [verbale firewall](../verbale-installazione-opnsense.md); `topologia` è la [scheda di rete](../../.claude/context/diagrams/topologia-di-rete.md); `NAS` è il [sottoprogetto storage](../03-spunti-di-sviluppo/02-storage-di-rete-nas/README.md). Il [nuovo studio](../03-spunti-di-sviluppo/23-studio-home-lab/README.md) usa questa tabella senza creare un secondo inventario.

| ID | Apparato / dato documentato | Stato dell'evidenza | Ruolo proposto e dati da raccogliere |
|---|---|---|---|
| NET-01 | ONT Zyxel PM5100-T1 | topologia, non rilevato ora | frontiera operatore; confermare cablaggio, nessuna modifica |
| NET-02 | modem operatore Seven | topologia e storico | transito WAN e fonia; rilevare porte occupate e client Wi-Fi da migrare |
| NET-03 | Seven Booster dell'operatore, con canone mensile del servizio di estensione del segnale | presente, confermato dall'utente l'8/10/2026 | non entra nel progetto: la copertura la danno due AP dentro il perimetro (ADR-017); dopo il collaudo degli AP si disattiva il servizio e si chiarisce con l'operatore se il Booster va restituito, secondo le pendenze |
| NET-04 | firewall i3 settima generazione, 8 GB, SSD 120 GB; 1 GbE + due TX201 2,5 GbE | verbale 16/01/2026; coincide con PC fisso 5 | OPNsense; rilevare corrispondenza NIC-porta, versione corrente, consumi e throughput |
| NET-05 | switch Zyxel XMG1915-10EP | deciso il 07/10/2026 (ADR-017), da acquistare | piano più alto; trunk verso il firewall, PoE verso i due AP; budget delle porte dal censimento |
| NET-06 | AP 1 Zyxel NWA130BE | deciso (ADR-017, ADR-018, ADR-024), da acquistare | terzo piano, cavo posato, PoE dallo switch; trunk con gli SSID CASA, IOT e OSPITI |
| NET-07 | AP 2 Zyxel NWA130BE | deciso (ADR-017, ADR-018, ADR-024), da acquistare | secondo piano, cavo posato; come AP 1; misurare la copertura del piano terra |
| NET-08 | AP 3 Zyxel | non previsto dal 07/10/2026 (ADR-017) | torna in discussione solo se la misura del piano terra lo giustifica |
| STO-01 | NAS da quattro desktop dismessi | assemblaggio nell'altra sessione | VLAN 30, a orario; ricevere configurazione e collaudo finali, non ricensire donatori |
| SRV-01 | host servizi sempre acceso, server Proxmox | proposto l'8/10/2026: `linux-desktop-A` del lotto del NAS, i7-7700, 16 GB, rete Intel; serve un SSD | trunk 30, 60, 99; Wazuh, AdGuard Home e laboratorio, secondo il piano unificato |
| PC-01 | PC fisso 1, Windows 11 Pro indicato come forzato | storico, incompleto | confermare modello, NIC, supporto aggiornamenti e uso prima di VLAN fidata |
| PC-02 | PC fisso 2, Xubuntu | svuotato e smaltito il 09/10/2026 (ADR-031) | esce dal parco macchine; resta la sigla del processore da leggere prima del conferimento |
| PC-03 | PC fisso 3, anduinOS | hardware letto dalle foto del 09/10/2026, rete da raccogliere | disponibile per la riorganizzazione, seconda Z97-P; processore, versione e NIC |
| PC-04 | PC conversione VHS, i7-6700, 16 GB | storico, distinto dal lotto NAS | postazione specializzata; NIC, dischi, periferiche e supporto OS |
| PC-06 | PC fisso 6, Ubuntu Studio, è `linux-desktop-C` | raccolto via SSH il 09/10/2026 | postazione di produzione musicale in Wi-Fi con adattatore USB da scegliere |
| LAP-01 | ASUS X513EAN/K513EA, i5-1135G7, 8 GB | DxDiag storico gennaio 2026 | client; adattatori reali, link e aggiornamenti |
| LAP-02 | ASUS F550CC-XX698H, Ubuntu 24.04 indicato | storico; Intel N2230 2,4 GHz riportata | confermare Wi-Fi, Ethernet e supporto OS |
| LAP-03 | MacBook Air 13 pollici 2017, Monterey 12.7.6 indicato | storico; descrizione generica non verificata | legacy fino a verifica aggiornamenti; modello da sistema e adattatori |
| LAP-04 | portatile Lenovo | storico, solo voce | identificare modello, OS e interfacce |
| GAME-01 | PS5, variante non Pro indicata | storico, da confermare | cablata sulla LAN da 1 GbE del Seven, fuori perimetro (ADR-018); tipo di NAT da verificare |
| IOT-01 | TV | storico, nessun modello | VLAN 40; modello, rete e dipendenze casting |
| MOB-01 | Samsung Galaxy S25 Ultra | confermato dall'utente l'8/10/2026 | client fidato, Wi-Fi 7 a tre bande; versione e aggiornamenti da leggere |
| MOB-02 | Sony Xperia III, variante incompleta | storico, da identificare | modello preciso, aggiornamenti e uso |
| MOB-03 | Samsung Galaxy S20 FE 5G | confermato dall'utente l'8/10/2026 | Wi-Fi 6 dual band; aggiornamenti da verificare prima di assegnare la VLAN |
| TAB-01 | Samsung Galaxy Tab S6 Lite (2022), LTE, tablet di casa | confermato dall'utente l'8/10/2026, attribuzione confermata il 09/10/2026 | Wi-Fi 5 dual band; aggiornamenti da verificare |
| TAB-02 | Samsung Galaxy Tab S6 Lite (2024), SM-P620 solo Wi-Fi, di Persona-B | modello letto dalla schermata Informazioni sul tablet del 26/10/2026 | Wi-Fi 5 dual band; versione Android e aggiornamenti da leggere |

Le intestazioni relative a persone e i segnaposto senza modello non identificano un dispositivo: non si creano apparati per riempire le righe. Telecamere, stampanti, domotica, UPS e ulteriori console restano categorie da rilevare, non beni già posseduti. I quattro desktop del consolidamento non si identificano con i PC domestici numerati: la documentazione li descrive come lotto distinto. Il firewall compare una sola volta, come NET-04.

## Scheda minima e livello privato

Dall'8/10/2026 la scheda di ogni dispositivo segue il modello a campi fissi di [Scheda dispositivo](02-scheda-dispositivo.md) (ADR-021), che sostituisce questa descrizione a parole; il paragrafo resta per l'elenco dei dati di inventario che il modello non copre. Per ogni asset si tengono ID documentale, categoria, produttore/modello, ruolo, stato (citato/confermato/acquisto/ritirato), fonte e data, OS/firmware, interfacce, VLAN, alimentazione, dipendenze, backup e ultima prova. Nella copia pubblica si usano segnaposto per hostname, seriali, MAC, SSID, credenziali e indirizzi pubblici; i valori reali restano nella mappa privata. Posizione dettagliata e planimetria non si pubblicano. Il MAC non è un'identità univoca stabile sui client che lo randomizzano.

La verifica parte dai dispositivi fisici e dagli elenchi lease/client del router: questi non trovano necessariamente apparati spenti o statici. Sui computer si raccolgono modello, OS e adattatori in sola lettura, mantenendo gli output completi sotto `_notes/`. Per il NAS si riceve il riepilogo della sessione responsabile. GLPI, NetBox e NovaSCM sono confrontati nello [studio servizi](../03-spunti-di-sviluppo/23-studio-home-lab/02-servizi-gratuiti.md); scegliere un software non colma i dati mancanti.

Il primo passaggio deve produrre due conteggi: apparati cablati contemporaneamente e client Wi-Fi per area. Sono i numeri che decidono se otto porte e due AP bastano. Descrizioni commerciali, velocità negoziata e velocità massima della radio non sono misure di prestazioni. Il censimento è completo rispetto alle voci documentali riportate, non rispetto all'intera abitazione.

## Descrizioni storiche da riverificare

### Introduzione

Innanzitutto, anche se *Seven* supporta Wi-Fi 7 e teoricamente velocità wireless elevate, le velocità effettive sul Wi-Fi sono inferiori alla porta cablata 2,5 Gbit/s per via di limiti dei client e delle condizioni RF.

Con Fastweb Wi-Fi 7 dual band con tecnologia Multi-Link Operation (MLO): combina le bande 2.4GHz e 5GHz per darti connessioni più stabili e veloci, anche in condizioni estreme. Copertura estesa, segnale costante in ogni angolo della casa [https://www.fastweb.it/myfastweb/seven/](https://www.fastweb.it/myfastweb/seven/).

Sul link dicono esplicitamente che “il livello massimo della velocità e segnale wireless è dato dalle specifiche dello standard IEEE 802.11. La velocità effettiva e la copertura wireless potrebbero variare e subire rallentamenti a causa di condizioni della rete e fattori ambientali, tra cui il volume del traffico di rete, limitazioni dei dispositivi collegati (es. numero di antenne), e struttura del fabbricato.”.

### PC (Windows, Linux)

Una domanda naturale è come si fa a vedere dentro Ubuntu o Windows la velocità massima di scambio della scheda di rete. In Windows basta andare nel Task Manager (CTRL + SHIFT + ESC) e selezionare la scheda Ethernet:

![](assets/img-0072.png)

A quel punto in alto a destra c’è scritto esplicitamente (es. in questo caso Realtek Gaming 2.5GbE Family Controller[^1]). Altrimenti c’è un comando powershell:

**Get**-NetAdapter | **Select** Name, LinkSpeed

Questa è la velocità di link negoziata tra la scheda e lo switch/router. In Ubuntu / Linux basta andare nel terminale (CTRL+ALT+T) e, se non si sa l’interfaccia, alternativamente *uno dei due* comandi:

**ip link nmcli device show**

una volta letta qual è l’interfaccia:

ethtool eth0 | grep Speed

La “velocità massima” è *la velocità negoziata dal PHY*; quindi, la combinazione porta del router / switch, cavo e scheda di rete. Chiaramente se si collega un PC con NIC 2.5G alla porta 1G del Seven, la velocità negoziata sarà sempre 1 Gbps, anche se la scheda supporta 2.5G.

#### PC fisso 1 - Windows 11 Pro (forced)

##### Scheda(e) di rete

##### Scheda PC-01

**Identità.** categoria PC fisso; produttore e modello da compilare; proprietario per ruolo da compilare

**Sistema.** Windows 11 Pro, indicato come installato forzando i requisiti; processore e memoria da compilare; supporto da compilare, da verificare per un'installazione fuori requisiti

**Rete cablata.** da compilare

**Wi-Fi.** da compilare

**Collocazione.** client fidato nella VLAN 10 se il supporto agli aggiornamenti è confermato; cablato o Wi-Fi da compilare

**Esposizione.** nessun servizio previsto

**Fonte.** descrizione storica di questo documento; dati di rete da raccogliere con `tools/raccolta-dispositivo.ps1` o `.sh`

#### PC fisso 2 - Xubuntu

##### Scheda(e) di rete

##### Scheda PC-02

**Identità.** categoria PC fisso assemblato; scheda madre ASUS serie P55, socket LGA1156, modello esatto da leggere; alimentatore Tecnoware FAL550FS12 da 550 W; proprietario per ruolo da compilare

**Sistema.** Xubuntu, versione da compilare; processore Core di prima generazione, modello da leggere; memoria DDR3-1333 Kingston, due moduli da 2 GB e due da 4 GB, 12 GB in tutto, letti il 15/10/2026; scheda grafica dedicata NVIDIA GeForce 210 da 1 GB; SSD SATA Kingston V300 da 240 GB e disco meccanico Samsung HD502HJ da 500 GB

**Rete cablata.** da compilare

**Wi-Fi.** da compilare

**Collocazione.** nessuna: il 09/10/2026 l'utente ha deciso di svuotarlo e smaltirlo (ADR-031); i pezzi prelevati sono nell'[inventario delle scorte](../03-spunti-di-sviluppo/02-storage-di-rete-nas/06-inventario-delle-scorte-dopo-il-consolidamento.md)

**Esposizione.** da compilare

**Fonte.** foto dell'interno del 09/10/2026, private; dati di rete, processore e memoria totale da raccogliere con `tools/raccolta-dispositivo.sh`

#### PC fisso 3 - anduinOS

##### Scheda(e) di rete

##### Scheda PC-03

**Identità.** categoria PC fisso assemblato; scheda madre ASUS Z97-P revisione 2.02, socket LGA1150, la stessa di `linux-desktop-B` ma un esemplare diverso; alimentatore Atlantis P016-MPW-6000-W, 600 W massimi dichiarati dalla targa letta il 17/10/2026; proprietario per ruolo da compilare

**Sistema.** AnduinOS nella rilevazione storica, versione da compilare; processore LGA1150, modello da leggere; kit Corsair ValueSelect CMV16GX3M2A1600C11,2 × 8 GB DDR3 recuperato dalla macchina smembrata il 16/11. Samsung 850 EVO M.2 SATA 250 GB, modello MZ-N5E250, ritrovato il 18/11 e candidato al Windows quotidiano secondo ADR-050; ubicazione chiusa, salute e collegamento ancora da verificare

**Rete cablata.** da compilare

**Wi-Fi.** da compilare

**Collocazione.** PC-03 smembrato dal 16/11; precedente nodo di laboratorio 32 GB da rivalutare con ADR-050. Stato e proposte nell’[allocazione hardware](../03-spunti-di-sviluppo/23-studio-home-lab/12-allocazione-dell-hardware.md)

**Esposizione.** da compilare

**Fonte.** foto dell'interno del 09/10/2026, private; dati di rete, processore e memoria totale da raccogliere con `tools/raccolta-dispositivo.sh`

#### PC fisso 4 - Windows 11 Pro (forced) - VHS converter

Riconsideriamo le specifiche hardware del PC, ovvero il processore i7-6700@3.40GHz, 16GB RAM, SSD 233GB (85% buono con report da CrystalDisk Info) di marca: Samsung850EvoM.2) e HDD 298GB - marca: Samsung HD322GJ.

Si può vedere inoltre da Impostazioni > sistema > Informazioni sul sistema si possono avere informazioni come:

- Nome dispositivo: DESKTOP-XXXXXXX
- Processore: Intel(R) Core(TM) i7-6700 CPU @ 3.40GHz 3.41 GHz
- RAM installata: 16,0 GB (15,9 GB utilizzabile)
- ID dispositivo: 00000000-0000-0000-0000-000000000000
- ID prodotto: XXXXX-XXXXX-XXXXX-XXXXX
- Tipo sistema: Sistema operativo a 64 bit, processore basato su x64

E per le specifiche Windows l’edizione è Windows 11 Pro - Versione: 24H2 - Data installazione: 26/09/2025 - Build sistema operativo: 26100.1742 - Esperienza: Windows Feature Experience Pack 1000.26100.18.0.

##### Scheda(e) di rete

##### Scheda PC-04

**Identità.** categoria PC fisso, postazione per la conversione VHS; produttore e modello da compilare; proprietario per ruolo da compilare

**Sistema.** Windows 11 Pro 24H2, build 26100.1742, indicato come installato forzando i requisiti; Intel Core i7-6700 a 3,4 GHz; 16 GB; SSD da 233 GB e disco da 298 GB; supporto da compilare

**Rete cablata.** da compilare

**Wi-Fi.** da compilare

**Collocazione.** postazione specializzata, cablata; VLAN da compilare

**Esposizione.** nessun servizio previsto; è la postazione per la conversione delle videocassette, e la sensibilità dei dati che contiene è da valutare

**Fonte.** descrizione storica di questo documento, impostazioni di sistema; dati di rete da raccogliere con `tools/raccolta-dispositivo.ps1`

#### PC fisso 5 - Firewall OPNsense

##### Scheda(e) di rete

##### Scheda NET-04

**Identità.** categoria firewall; PC x86 assemblato; amministrato dall'utente

**Sistema.** OPNsense 25.7, installato il 16/01/2026 e non configurato; Intel Core i3 di settima generazione, modello da leggere; piattaforma Intel serie 100, letta dal log di avvio; scheda madre e alimentatore da leggere; 8 GB, tipo e numero di moduli da leggere; SSD Kingston SA400S37120G da 120 GB; masterizzatore HL-DT-ST GH24NSD1

**Rete cablata.** scheda integrata da 1 GbE e due TP-Link TX201 da 2,5 GbE con chip Realtek RTL8125B; corrispondenza fra schede e porte da identificare dalla console

**Wi-Fi.** nessuna radio

**Collocazione.** piano più alto, accanto al Seven e allo switch, da confermare; WAN sulla LAN 4 del Seven, LAN in trunk verso lo switch, DMZ sulla scheda da 1 GbE

**Esposizione.** è il perimetro: unico inoltro in ingresso la porta UDP di WireGuard

**Fonte.** [verbale dell'installazione](../verbale-installazione-opnsense.md) e topologia

#### PC fisso 6 - Ubuntu Studio

##### Scheda(e) di rete

##### Scheda PC-06

**Identità.** categoria PC fisso assemblato; è la macchina che l'inventario delle scorte chiama `linux-desktop-C`; scheda madre ASUS H170-PRO, gemella di quella del NAS, firmware 3805 del 16/05/2018; proprietario per ruolo da compilare

**Sistema.** Ubuntu 26.04.1 LTS con kernel 7.0, cioè Ubuntu Studio aggiornato e non più la versione 25 della descrizione storica; Intel i7-6700, 4 core e 8 thread; 16 GB; NVMe Crucial P2 da 500 GB; grafica integrata HD 530; masterizzatore DVD SATA

**Rete cablata.** Realtek RTL8111/8168, driver r8169, collegata a 1 Gbps al momento della raccolta

**Wi-Fi.** nessuna scheda integrata; l'utente prevede un adattatore USB, sufficiente per produzione musicale e registrazione, modello da scegliere

**Collocazione.** client multimediale nella VLAN 10, in Wi-Fi

**Esposizione.** nessun servizio previsto; SSH attivo al 09/10/2026, da rivalutare quando la macchina entra nella VLAN 10

**Fonte.** raccolta in sola lettura via SSH del 09/10/2026, uscita grezza in `_notes/`, non versionata

#### PC portatile 1 - Windows 11 Home (asus X513EAN)

##### Output di dxdiag windows

###### [TBC] System information

La prima parte dell’output del comando  è:

------------------
System Information
------------------
      Time of this report: 1/19/2026, 15:11:03
             Machine name: LAPTOP-XXXXXXX
               Machine Id: {00000000-0000-0000-0000-000000000000}
         Operating System: Windows 11 Home 64-bit (10.0, Build 26200) (26100.ge_release.240331-1435)
                 Language: English (Regional Setting: English)
      System Manufacturer: ASUSTeK COMPUTER INC.
             System Model: VivoBook_ASUSLaptop X513EAN_K513EA
                     BIOS: X513EAN.307 (type: UEFI)
                Processor: 11th Gen Intel(R) Core(TM) i5-1135G7 @ 2.40GHz (8 CPUs), ~2.4GHz
                   Memory: 8192MB RAM
      Available OS Memory: 7886MB RAM
                Page File: 10597MB used, 6505MB available
              Windows Dir: C:\WINDOWS
          DirectX Version: DirectX 12
      DX Setup Parameters: **Not** found
         User DPI Setting: 120 DPI (125 percent)
       System DPI Setting: 120 DPI (125 percent)
          DWM DPI Scaling: UnKnown
                 Miracast: Available, with HDCP
Microsoft Graphics Hybrid: **Not** Supported DirectX Database Version: 1.7.7 Auto Super Res Version: Unknown System Mux Support: Mux Support Inactive - Ok Mux Target GPU: dGPU Mux Incompatible List: DxDiag Version: 10.00.26100.7309 64bit Unicode

###### Pulizia dei “problemi”

Lanciato in data 19/01/2025, L’output WER9 indica che Windows ha registrato un errore appartenente alla categoria WindowsWcpOtherFailure3, ossia un problema interno al Windows Component Platform (WCP) legato alla manutenzione e alla gestione del Component Store (il repository WinSxS da cui Windows recupera file di sistema, aggiornamenti e componenti durante operazioni come installazioni, riparazioni o aggiornamenti), e nello specifico il modulo che fallisce è la funzione ComponentStore::CRawStoreLayout::OpenComponentFile, richiamata nel file sorgente storelayout.cpp alla riga 2204, la quale tenta di aprire un file essenziale di un componente del sistema operativo ma non riesce a farlo, generando il codice d’errore 0x800F0983 (che indica file o payload mancanti, danneggiati o incoerenti all’interno del Component Store) e lasciando come informazione aggiuntiva il valore 0xADF53FDF, interpretabile come hash o riferimento interno associato al file o al componente coinvolto; l’insieme di queste condizioni suggerisce che Windows Update, DISM o altre operazioni di gestione dei componenti stessero accedendo a un file che non è più presente, è corrotto o non corrisponde alla struttura attesa, causando un fallimento non bloccante ma comunque anomalo che Windows registra come evento diagnostico di tipo 0 senza associare un fault bucket definitivo, mostrando che il problema è reale ma non classificato in un gruppo di errori noto.

Per risolvere in modo concreto e definitivo il problema segnalato da WindowsWcpOtherFailure3 con errore 0x800F0983, devi intervenire sul Component Store (WinSxS) perché l’errore indica chiaramente che Windows non riesce ad aprire uno dei file interni dei componenti di sistema, molto probabilmente perché è corrotto, mancante o incoerente rispetto alla struttura prevista. In ordine logico e con la procedura più efficace possibile, aprire Prompt dei comandi come amministratore ed eseguire questi tre comandi nell’ordine esatto:

DISM /Online /Cleanup-Image /CheckHealth DISM /Online /Cleanup-Image /ScanHealth DISM /Online /Cleanup-Image /RestoreHealth

Il terzo comando è quello che effettivamente ripara i file corrotti mancanti nel WinSxS usando copie locali oppure Windows Update. Inoltre, il classico comando:

sfc /scannow

corregge file di sistema che DISM ha reso nuovamente ripristinabili. Se il problema persiste c’è un comando per il controllo integrità WinSxS avanzato:

DISM /Online /Cleanup-Image /StartComponentCleanup

Questo elimina componenti obsoleti che possono creare incoerenze nei metadati del Component Store. L’errore 0x800F0983 può indicare che un aggiornamento cumulativo è incompleto, quindi si scarica l’update corrispondente alla build dal catalogo Microsoft e si installa manualmente.

##### Scheda(e) di rete

##### Scheda LAP-01

**Identità.** categoria portatile; ASUS VivoBook X513EAN/K513EA; proprietario per ruolo da compilare

**Sistema.** Windows 11 Home, build 26200; Intel Core i5-1135G7; 8 GB

**Rete cablata.** da compilare, da verificare se il modello ha una porta Ethernet

**Wi-Fi.** da compilare

**Collocazione.** client fidato nella VLAN 10, via Wi-Fi

**Esposizione.** nessun servizio previsto

**Fonte.** diagnostica DxDiag del 19/01/2026, riportata qui sopra; schede di rete da raccogliere con `tools/raccolta-dispositivo.ps1`; la pulizia degli errori qui sopra è datata 19/01/2025, mentre il rapporto è del 19/01/2026, ed è con ogni probabilità un refuso dell'anno

#### PC portatile 2 - Ubuntu 24.04 LTS (asus)

Il PC è il vecchio PC Asus F550CC-XX698H (SN: <sn-portatile-2>, CN: <cn-portatile-2>). Il PC Asus F550CC-XX698H è un laptop consumer di fascia media, caratterizzato da un design standard in plastica con finitura opaca, uno schermo da 15,6 pollici con risoluzione HD 1366x768, processore Intel Core i3 di terza generazione, 4 GB di RAM DDR3 espandibili e un disco rigido da 500 GB a 5400 RPM. Il sistema operativo originale è Windows 8, aggiornabile a versioni successive di Windows, e la macchina dispone di un insieme di porte sufficienti per uso quotidiano: USB 2.0 e 3.0, HDMI, VGA, lettore schede SD e jack audio combinato. La batteria è integrata agli ioni di litio da circa 37 Wh, con autonomia ridotta se sottoposta a carichi elevati o multitasking intensivo. Il raffreddamento è affidato a un singolo heatpipe con ventola e il case presenta un layout tipico Asus, con tasti isolati e touchpad multitouch. Il peso si aggira attorno ai 2,3 kg, rendendolo portabile ma non leggerissimo. Il notebook supporta connettività wireless standard e Bluetooth integrato per periferiche. La scheda grafica dedicata è una NVIDIA GeForce GT 720M con 2 GB di VRAM DDR3, adatta a carichi grafici leggeri e giochi datati.

##### Scheda(e) di rete

La scheda di rete wireless integrata è una Intel Centrino Wireless-N 2230, che supporta standard 802.11b/g/n con banda a 2,4 GHz e velocità fino a 300 Mbps, compatibile con WEP, WPA e WPA2. Non è presente supporto nativo per Wi-Fi a 5 GHz.

Il dispositivo dispone anche di una scheda Ethernet Realtek PCIe GBE Family Controller, che consente connessioni cablate fino a 1 Gbps, con funzionalità di Wake-on-LAN e gestione avanzata del traffico tramite driver Realtek. La gestione delle interfacce di rete è affidabile e stabile, con latenze ridotte su LAN cablata e buona sensibilità del modulo Wi-Fi su segnali standard indoor.

##### Scheda LAP-02

**Identità.** categoria portatile; ASUS F550CC-XX698H; proprietario per ruolo da compilare

**Sistema.** Ubuntu 24.04 LTS; Intel Core i3 di terza generazione; 4 GB

**Rete cablata.** Realtek PCIe GBE Family Controller, massima 1 Gbps

**Wi-Fi.** Intel Centrino Wireless-N 2230; 802.11b/g/n, solo 2,4 GHz; WPA2, nessun WPA3; 802.1X da compilare

**Collocazione.** non può associarsi a un SSID solo WPA3: va cablato nella VLAN 10, oppure nella rete legacy della VLAN 40 se resta in Wi-Fi

**Esposizione.** nessun servizio previsto

**Fonte.** descrizione storica di questo documento; da confermare con `tools/raccolta-dispositivo.sh`

#### PC portatile 3 - macOS

Il PC è il vecchio macOS Monterey versione 12.7.6, quindi un MacBook Air (13-inch, 2017) con:

- Processore: 1,8 GHz Intel Core i5 dual-core
- Memoria: 8GB 1600 MHz DDR3
- Scheda grafica: Intel HD Graphics 6000 1536 MC
- Numero di serie: <sn-macbook>

Come si può vedere dall’interno del sistema operativo:

![](assets/img-0073.png)

Il MacBook Air 13-inch del 2017 con macOS Monterey 12.7.6 è un laptop ultrasottile orientato alla mobilità e all’efficienza energetica, con chassis unibody in alluminio spazzolato.

Il processore Intel Core i5 dual-core a 1,8 GHz, supportato da 8 GB di RAM DDR3 a 1600 MHz, garantisce prestazioni adeguate per attività quotidiane, navigazione, produttività e multitasking leggero, mentre la Intel HD Graphics 6000 con 1536 MB di memoria condivisa gestisce elaborazioni grafiche di base, rendering video leggero e output su display esterni fino a risoluzioni 2560x1600.

Il dispositivo integra un SSD da 128 o 256 GB NVMe, offrendo tempi di accesso rapidi e avvio immediato del sistema operativo. Lo schermo da 13,3 pollici con retroilluminazione LED presenta un’ottima resa cromatica e angoli di visione ampi. La batteria integrata da 54 Wh assicura autonomie superiori alle 10 ore in uso standard. Il layout della tastiera è a farfalla con tasti retroilluminati, il trackpad è Force Touch con rilevamento della pressione, e la connettività fisica è limitata a due porte USB 3.0, Thunderbolt 2 e jack audio combinato. Il sistema è complessivamente leggero, con peso di circa 1,35 kg, e garantisce un’esperienza macOS fluida e coerente.

##### Scheda(e) di rete

La scheda di rete wireless integrata è una Broadcom BCM4360 802.11ac che supporta dual-band a 2,4 e 5 GHz, velocità fino a 867 Mbps e protocolli WPA/WPA2. Il modulo Wi-Fi garantisce latenza contenuta e ottima stabilità in ambienti con più reti vicine, con roaming fluido tra access point compatibili.

La scheda Ethernet non è presente, ma la connettività cablata è ottenibile tramite adattatori Thunderbolt a Gigabit Ethernet, consentendo collegamenti stabili fino a 1 Gbps. Il Bluetooth integrato 4.0 gestisce periferiche wireless con basso consumo energetico e bassa latenza.

##### Scheda LAP-03

**Identità.** categoria portatile; Apple MacBook Air 13 pollici del 2017; proprietario per ruolo da compilare

**Sistema.** macOS Monterey 12.7.6; Intel Core i5 dual-core a 1,8 GHz; 8 GB; supporto agli aggiornamenti da verificare sulla pagina del produttore, perché Monterey è una versione non più recente

**Rete cablata.** nessuna porta Ethernet; 1 Gbps con adattatore Thunderbolt

**Wi-Fi.** Broadcom BCM4360; Wi-Fi 5, 802.11ac dual-band; WPA2 dichiarato, WPA3 da verificare; 802.1X da compilare

**Collocazione.** legacy fino alla verifica degli aggiornamenti e del WPA3; VLAN 10 o 40 di conseguenza

**Esposizione.** nessun servizio previsto

**Fonte.** descrizione storica di questo documento e schermata di sistema

#### PC portatile 4 - …………… (Lenovo)

……………………………….

##### Scheda(e) di rete

La scheda di rete wireless

##### Scheda LAP-04

**Identità.** categoria portatile; Lenovo, modello da compilare; proprietario per ruolo da compilare

**Sistema.** da compilare

**Rete cablata.** da compilare

**Wi-Fi.** da compilare

**Collocazione.** da compilare

**Esposizione.** da compilare

**Fonte.** solo voce nella descrizione storica

### PS5

La PlayStation 5 standard è una console di gioco di nuova generazione progettata per offrire prestazioni elevate in ambito gaming, con supporto per risoluzioni fino a 4K nativo e frequenze di aggiornamento fino a 120 Hz, ray tracing hardware, e architettura basata su CPU AMD Ryzen Zen 2 a 8 core da 3,5 GHz con GPU AMD RDNA 2 personalizzata da 10,28 TFLOPS.

Il sistema include 16 GB di RAM GDDR6 a 448 GB/s e un SSD NVMe da 825 GB con velocità di lettura sequenziale fino a 5,5 GB/s, garantendo caricamenti quasi istantanei. La console integra un sistema di raffreddamento ibrido con ventola radiale e dissipatore a liquido, e l’alimentatore interno gestisce picchi di potenza elevati senza degradazione delle prestazioni. Il lettore ottico UHD Blu-ray 4K consente la riproduzione di giochi fisici e film ad alta definizione.

Il design esterno è asimmetrico, con carenatura bianca e inserti neri, e la console supporta l’output audio 3D tramite Tempest Engine, fornendo immersione acustica avanzata. L’interfaccia utente è basata su un sistema operativo PlayStation OS ottimizzato, con aggiornamenti regolari per stabilità e compatibilità.

#### Scheda(e) di rete

Nello specifico, la PlayStation 5 (non Pro) ha queste specifiche di rete:

- Wi-Fi 6 (IEEE 802.11 a/b/g/n/ac/ax)
   - Frequenze: 2,4 GHz e 5 GHz
   - Velocità teorica massima Wi-Fi 6: oltre 1 Gbps (ma realisticamente, molto meno, soprattutto su 5 GHz a distanza o con muri)
- Porta Ethernet
   - Standard: 10/100/1000BASE-T (Gigabit Ethernet)
   - Velocità massima cablata: 1 Gbps (≈1000 Mbps)

Quindi la PS5 può sfruttare al massimo una connessione da 1 Gbps, sia via cavo sia (potenzialmente) via Wi-Fi, se il router è vicino e supporta Wi-Fi 6.

Quindi la scheda di rete wireless integrata è una soluzione Wi-Fi 6 (802.11ax) dual-band che supporta velocità teoriche fino a 1,2 Gbps, gestione avanzata di MU-MIMO e OFDMA per ridurre la latenza in ambienti congestionati, garantendo streaming stabile di giochi e download rapidi.

La console dispone anche di una porta Ethernet Gigabit RJ-45, utilizzabile per connessioni cablate a bassa latenza e massima stabilità, essenziale per sessioni multiplayer competitive e trasferimenti di dati ad alta velocità. Il Bluetooth 5.1 integrato consente l’uso di controller DualSense e periferiche wireless con latenza ridotta, gestione simultanea di più dispositivi e basso consumo energetico.

Per la PS5 per il gaming online 3-10 Mbps in download e 1-3 Mbps in upload bastano. Per il download giochi (molto pesanti, anche 100-150 GB) chiaramente più uno ha banda, meglio è. Per lo streaming o remote Play, 15-50 Mbps sono consigliati. Quindi, anche 100 Mbps sono più che sufficienti per giocare. Oltre 300-500 Mbps è utile solo se si scaricano giochi enormi frequentemente.

#### Scheda GAME-01

**Identità.** categoria console; Sony PlayStation 5 standard, variante non Pro indicata; proprietario per ruolo da compilare

**Sistema.** sistema della console, aggiornato dal produttore

**Rete cablata.** Gigabit Ethernet, massima 1 Gbps

**Wi-Fi.** Wi-Fi 6, 802.11a/b/g/n/ac/ax, 2,4 e 5 GHz; WPA3 da compilare

**Collocazione.** cablata su una porta LAN da 1 GbE del Seven, fuori dal perimetro di OPNsense, con un NAT solo (ADR-018)

**Esposizione.** nessun servizio; richiede gli inoltri statici o UPnP sul Seven per il tipo di NAT, da preferire i primi

**Fonte.** descrizione storica di questo documento; tipo di NAT da leggere nelle impostazioni di rete della console

### TV

#### Analisi specifiche

#### aaaaaaaaaaa

#### Scheda IOT-01

**Identità.** categoria televisore; produttore e modello da compilare; proprietario per ruolo da compilare

**Sistema.** sistema e supporto agli aggiornamenti da compilare

**Rete cablata.** da compilare

**Wi-Fi.** da compilare

**Collocazione.** VLAN 40 IoT, con le eccezioni per il casting da decidere caso per caso

**Esposizione.** da compilare

**Fonte.** solo voce nella descrizione storica

### Persona-A

#### Analisi specifiche

### Samsung S25 Ultra

#### Analisi specifiche

#### …………

……….

#### …………

……….

#### Scheda MOB-01

**Identità.** categoria telefono; Samsung Galaxy S25 Ultra, posseduto dall'utente, confermato l'8/10/2026; proprietario per ruolo da compilare

**Sistema.** Android, versione da compilare

**Rete cablata.** nessuna

**Wi-Fi.** Wi-Fi 7, 802.11a/b/g/n/ac/ax/be su 2,4, 5 e 6 GHz (S72); WPA3 da verificare nelle impostazioni

**Collocazione.** client fidato nella VLAN 10, SSID CASA

**Esposizione.** nessun servizio

**Fonte.** solo voce nella descrizione storica; per il Wi-Fi esiste un'analisi a parte di un problema con il Wi-Fi 7 citata nella pagina del Seven

### Sony Xperia III ………..

#### Analisi specifiche

#### Scheda MOB-02

**Identità.** categoria telefono; Sony Xperia, variante da compilare; proprietario per ruolo da compilare

**Sistema.** Android, versione e supporto da compilare

**Rete cablata.** nessuna

**Wi-Fi.** da compilare

**Collocazione.** da decidere dopo la verifica degli aggiornamenti

**Esposizione.** nessun servizio

**Fonte.** solo voce nella descrizione storica

### Samsung S20 FE 5G

#### Analisi specifiche

#### Scheda MOB-03

**Identità.** categoria telefono; Samsung Galaxy S20 FE 5G, posseduto dall'utente, confermato l'8/10/2026; proprietario per ruolo da compilare

**Sistema.** Android, versione e supporto da compilare

**Rete cablata.** nessuna

**Wi-Fi.** Wi-Fi 6, 802.11a/b/g/n/ac/ax dual band (S73); WPA3 da verificare

**Collocazione.** da decidere dopo la verifica degli aggiornamenti

**Esposizione.** nessun servizio

**Fonte.** solo voce nella descrizione storica

### Tablet Samsung Galaxy Tab S6 Lite (2022)

#### Analisi specifiche

#### Scheda TAB-01

**Identità.** categoria tablet; Samsung Galaxy Tab S6 Lite (2022), versione LTE con S Pen, 10,4 pollici, 4 GB di memoria e 64 GB espandibili, tablet di casa, confermato l'8/10/2026; attribuzione a TAB-01 confermata dall'utente il 09/10/2026. L'edizione 2022 LTE poggia sulla dichiarazione dell'8/10/2026 e non su una lettura dal dispositivo: dal 26/10/2026, quando TAB-02 è risultato un Tab S6 Lite del 2024, va confermata con la schermata Informazioni sul tablet di questo apparecchio, che è anche la sola fonte del rapporto di età fra i due

**Sistema.** Android 12 alla vendita, aggiornabile fino ad Android 14 (S71); versione installata e supporto agli aggiornamenti da verificare

**Rete cablata.** nessuna

**Wi-Fi.** Wi-Fi 5, 802.11a/b/g/n/ac dual band (S71); WPA3 da verificare

**Collocazione.** client della VLAN 10 se gli aggiornamenti sono ancora attivi, altrimenti VLAN 40

**Esposizione.** nessun servizio

**Fonte.** solo voce nella descrizione storica

### Tablet Samsung Galaxy Tab S6 Lite (2024)

#### Analisi specifiche

La schermata Informazioni sul tablet del 26/10/2026 ha chiuso l'identificazione e smentito due affermazioni precedenti, che si correggono qui invece di cancellarle. La prima è l'età: fino al 26/10 questo apparecchio era registrato come il più vecchio dei due, ma SM-P620 è il codice dell'edizione 2024 solo Wi-Fi (S191, S192, S193), mentre TAB-01 è registrato come edizione 2022. Il rapporto di età si decide sull'identità di TAB-01, oggi dichiarata e non letta. La seconda è l'attribuzione: il nome del dispositivo, «Tab S6 Lite di Persona-B», conferma la descrizione storica che lo assegnava a Persona-B, data per smentita il 09/10/2026. Il nome fissato nelle impostazioni dice chi ha configurato l'apparecchio, non chi lo usa oggi, e l'uso resta da confermare con l'utente.

#### Scheda TAB-02

**Identità.** categoria tablet; Samsung Galaxy Tab S6 Lite (2024), modello SM-P620 solo Wi-Fi, 10,4 pollici, Exynos 1280, 4 GB di memoria e 64 o 128 GB espandibili (S191); nome dispositivo «Tab S6 Lite di Persona-B»; numero di serie `<sn-tab-02>`, nel solo livello privato; tablet di casa, uno dei due confermati dall'utente; identificato dalla schermata del 26/10/2026

**Sistema.** Android 14 alla vendita, aggiornabile fino ad Android 15 con One UI 7 (S191); versione installata e livello delle patch di sicurezza da leggere nella voce Informazioni software

**Rete cablata.** nessuna

**Wi-Fi.** Wi-Fi 5, 802.11a/b/g/n/ac dual band (S191); WPA3 da verificare

**Collocazione.** client della VLAN 10 se le patch di sicurezza risultano correnti, altrimenti VLAN 40

**Esposizione.** nessun servizio

**Fonte.** schermata Informazioni sul tablet del 26/10/2026, archiviata nel solo livello privato; scheda tecnica S191

[^1]: È una scheda di rete Ethernet a 2,5 Gbit/s basata su chip Realtek RTL8125 (o variante). È integrata in molte motherboard “gaming”, ma è una normale NIC 2.5GbE, non ha nulla di speciale legato al gaming. Significa che il PC può negoziare fino a 2,5 Gbit/s se collegato a una porta 2.5G e con cavo adeguato (Cat5e di buona qualità o superiore).
