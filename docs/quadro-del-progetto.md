# Quadro del progetto

Fotografia del 23/12/2026, da leggere per prima. Raccoglie disegni, scelte e lavori aperti in un posto solo; i dettagli stanno nei documenti collegati, che fanno fede se una riga qui invecchia.

## A che punto siamo

La rete separata in VLAN è progettata e non ancora costruita. Il NAS funziona al banco, senza utenti né cartelle condivise. Il PC firewall ha OPNsense installato ma non configurato, è spento e non ha niente collegato. Il server è da montare o da confermare. Switch e access point sono scelti e da comprare.

## La rete

```mermaid
flowchart TB
  NET[Internet] --> ONT[ONT Fastweb]
  ONT -->|2,5 Gbps| SEVEN[Modem Fastweb Seven]
  SEVEN -->|1 Gbps| PS5[PS5, fuori dalla protezione]
  SEVEN -.-> WIFI[Wi-Fi del modem, fuori dalla protezione]
  SEVEN -->|LAN 4, 2,5 Gbps| FW[PC con OPNsense, preferito, acceso di giorno]
  FW -->|porta separata| DMZ[DMZ, vuota]
  FW -->|2,5 Gbps, tutte le VLAN| SW[Switch Zyxel XMG1915-10EP, da comprare]
  SW --> AP[Due access point: CASA, IOT, OSPITI]
  SW --> PC[PC di casa, VLAN 10]
  SW --> NAS[NAS, VLAN 30]
  SW --> SRV[Server Proxmox, VLAN 30, 60 e 99]
```

| VLAN | Chi ci sta | Che cosa può fare |
|---|---|---|
| 10 Casa | PC e telefoni | Internet e file del NAS |
| 30 Servizi | NAS e server | Internet, non apre connessioni verso la casa |
| 40 IoT | TV e dispositivi smart | solo Internet |
| 50 Ospiti | chi viene a casa | solo Internet |
| 60 Laboratorio | macchine di prova | isolata, Internet solo quando lo si apre |
| 99 Gestione | pannelli degli apparati | ci entrano solo la postazione di amministrazione e la VPN |

Porte, indirizzi e regole complete sono in [La rete completa e le VLAN](03-spunti-di-sviluppo/23-studio-home-lab/23-rete-completa-e-vlan.md).

## Le macchine

| Macchina | Hardware | A che cosa serve | Stato | Quando è accesa |
|---|---|---|---|---|
| PC firewall | i3 di settima generazione, 8 GB, SSD 120 GB | separare e proteggere la rete | OPNsense installato, spento | proposta: dalle 7 alle 24 |
| NAS | ASUS H170-PRO, i7-6700, 8 GB | conservare i file | TrueNAS al banco, condivisioni da fare | dalle 7:30 alle 23:30; venerdì e sabato fino alle 2:30 |
| Server | ASRock H270M Pro4, i7-7700, 16 GB | far girare i servizi | montaggio e Proxmox da confermare | sempre |
| Windows quotidiano | H97 Anniversary, i7-4790, 16 GB | il PC di tutti i giorni | in uso, da spostare su SSD 850 EVO | quando serve |
| Ubuntu Studio | ASUS H170-PRO, i7-6700, 16 GB | audio | in uso, non si tocca | quando serve |
| Scorte | ASUS B150-PRO con i7-6700, ASUS Z97-P con i7-4790 | ricambi | contenuto della seconda da riconfermare | spente |

Gli orari non sono ancora allineati. Il venerdì e il sabato il NAS resta acceso fino alle 2:30, ma con il firewall spento alle 24 non sarebbe raggiungibile dalle altre reti. Il server, sempre acceso, di notte resterebbe senza Internet. L'orario del firewall si sceglie insieme a quello del NAS. Le stime dei consumi sono in [Quanto costa il PC firewall acceso a orario](03-spunti-di-sviluppo/23-studio-home-lab/24-costi-del-pc-firewall-a-orario.md) e nella [finestra di accensione del NAS](03-spunti-di-sviluppo/02-storage-di-rete-nas/05-consumo-elettrico-e-finestra-di-accensione.md).

## Le scelte di progetto

| Tema | Scelta | Stato | Decisione |
|---|---|---|---|
| Posizione del firewall | dietro il modem dell'operatore, che resta obbligatorio | accettata | ADR-001 |
| Firewall | PC con OPNsense acceso a orario; Omada ER707-M2 di riserva | preferito, da confermare con la verifica del BIOS | ADR-002, ADR-051, ADR-052 |
| Velocità | oltre 1 Gbps, con porte da 2,5 Gbps in entrata e in uscita | accettata, da provare | ADR-052 |
| Switch | Zyxel XMG1915-10EP | scelto, da comprare | ADR-017, ADR-023, ADR-029 |
| Access point | due Zyxel NWA130BE, ai piani 3 e 2, cavi già posati | scelti, da comprare | ADR-018, ADR-024 |
| PS5 | sul modem, fuori dalla protezione | accettata | ADR-018 |
| Amministrazione | solo da tre ingressi, verso la VLAN 99 | accettata, da configurare | ADR-025 |
| NAS | TrueNAS, spento di notte | accettata, in parte attuata | ADR-011, ADR-026 |
| Server | Proxmox sulla ASRock H270M Pro4, con i due NVMe | accettata, da montare | ADR-030, ADR-033 |
| Monitoraggio | Wazuh con Suricata, Netdata per le metriche | accettata, dopo il server | ADR-028, ADR-036 |
| Accesso da fuori e filtro dei siti | WireGuard per la gestione, Tailscale e NextDNS per i dispositivi | da riprendere nella fase di rete | ADR-025, ADR-045, ADR-051 |

Il testo completo, con le alternative scartate, è nel [registro delle decisioni](../.claude/memory/decisions.md).

## L'ordine dei lavori

```mermaid
flowchart LR
  A[1. Windows su SSD 850 EVO] --> B[2. NAS: disco, utenti, cartelle]
  B --> C[3. Firewall: rete e prova di velocità]
  C --> D[4. Switch e access point]
  D --> E[5. Server e servizi]
  V[Verifica del BIOS, quando si può] --> C
```

La verifica del BIOS non dipende dagli altri lavori e si può fare in qualunque momento: i passi sono in [Verificare il BIOS del PC firewall](03-spunti-di-sviluppo/23-studio-home-lab/25-verifica-bios-del-pc-firewall.md). Il [piano di lavoro](03-spunti-di-sviluppo/23-studio-home-lab/04-piano-di-lavoro.md) contiene l'elenco completo, da P01 a P31.

## Che cosa si compra

| Oggetto | Prezzo letto | Quando |
|---|---|---|
| Switch Zyxel XMG1915-10EP | circa 291 euro, ottobre 2026 | dopo aver confermato il firewall |
| Due access point Zyxel NWA130BE | 188,62-213,99 euro l'uno, ottobre 2026 | con lo switch |
| Timer digitale da presa | non cercato | solo se il BIOS non ha la sveglia |
| Omada ER707-M2 | circa 188 euro, dicembre 2026 | solo se il PC non va bene come firewall |

## Che cosa manca

| Che cosa | Chi | Che cosa sblocca |
|---|---|---|
| Foto del BIOS del PC firewall | proprietario | firewall, acquisti, censimento |
| Adattatore da M.2 SATA a SATA per l'SSD 850 EVO | proprietario | spostamento di Windows, poi il disco da 1 TB per il NAS |
| Foto delle due schede madri di scorta | proprietario | inventario dei ricambi |
| Orario comune di firewall e NAS | proprietario, dopo la verifica del BIOS | accensione e spegnimento programmati |
| Velocità e watt reali del PC firewall | al banco | conferma definitiva |
| Revisione del codice già scritto | agente, a lotti | qualità degli strumenti del progetto |

Tutte le voci, anche minori, stanno nel [registro delle pendenze](pendenze-aperte.md).
