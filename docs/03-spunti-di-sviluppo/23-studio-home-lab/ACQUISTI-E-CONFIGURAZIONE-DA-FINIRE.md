# Acquisti e preparazione del lab

Stato al 18/11/2026. Il [piano complessivo](04-piano-di-lavoro.md) e l’[allocazione hardware](12-allocazione-dell-hardware.md) prevalgono sulle alternative storiche sotto. Nessun prezzo di ottobre viene presentato come preventivo attuale.

| Priorità | Oggetto | Stato e condizione |
|---|---|---|
|adesso|adattatore M.2 SATA 2280 verso SATA per 850 EVO|probabilmente non posseduto; verificare prima di acquistare; serve supporto SATA, alimentazione e fissaggio|
|adesso|RAM Windows/NAS e pezzi recuperati|prima scegliere fra16/24/32 GB Windows e verificare moduli; obiettivoNAS 16 GB richiede altri 8 GB DDR4 affidabili; nessun acquisto RAM già deciso|
|dopo migrazione|secondo SSD adeguato al mirror futuro|BX500 1 TB candidato dopo rilascio da Windows; il secondo membro resta da definire, nessun pool ricreato|
|rete|Zyxel XMG1915-10EP e due NWA130BE|scelti, non acquistati secondo i documenti; attendere/confrontare preventivo, budget porte/PoE e supporti; niente iniettori nella scelta corrente|
|successivamente|UPS, eventuale NIC NAS 2,5 GbE e moduli SFP rame|UPS su consumi/autonomia; NIC e moduli solo se servono e risultano compatibili|
|studio|SBC/miniPC, GPU e schede MCU|prototipo e misure prima di scegliere o acquistare; nessun hardware già assegnato|

I cavi ai due AP sono già posati. Il Samsung850 EVO è ritrovato, l’HDD Windows resta per i corsi e la Sandbox nativa è confermata dal proprietario. Resta il collegamento dell’SSD e la migrazione verificata. Booster da disattivare solo dopo collaudo dei due AP e risposta dell’operatore sulla restituzione.

---

## Memo storico

Le righe seguenti conservano confronto e prezzi datati;10E/iniettori e terzoAP non sono le scelte correnti.

## Topologia di riferimento

```text
ONT -> Fastweb Seven -> WAN OPNsense -> LAN OPNsense -> switch Zyxel -> due AP ai piani 3 e 2
Fastweb Seven -> LAN 1 GbE -> PS5, fuori dal perimetro
```

La Wi-Fi del Seven resta fuori da OPNsense finché gli access point a valle non sono installati. Non collegare OPNsense direttamente all'ONT come baseline: sulla linea concreta il percorso non è stato validato.

## Acquisti

| Priorità | Acquisto | Scelta attuale | Nota |
|---|---|---|---|
| 1 | switch gestito multigigabit | Zyxel XMG1915-10E | 8 porte 2,5 GbE e 2 SFP+; per un AP usare un iniettore PoE 2,5 GbE 802.3at |
| 1 alternativa | switch con PoE | Zyxel XMG1915-10EP | preferibile se si comprano subito due o tre AP; PoE centralizzato |
| 2 | access point | Zyxel NWA130BE | tre radio, 2 porte 2,5 GbE, 802.1X/RADIUS e SNMP; verificare firmware |
| 2 economica | access point | Zyxel NWA50BE Pro | costo minore, ma 2,4 GHz più una sola fra 5/6 GHz e funzioni enterprise più limitate |
| 3 | alimentazione AP | iniettore 2,5 GbE 802.3at | necessario con XMG1915-10E; non usare un iniettore Gigabit se serve il link 2,5 GbE |
| 4 | cablaggio | Cat6/Cat6A, etichette e patch | misurare il percorso verso il piano inferiore prima della posa |
| 5 | continuità | UPS dimensionato | valutare dopo aver rilevato consumi reali |

Non comprare ora i dischi NAS: il loro inserimento è previsto non prima dell'inizio 2027. Facoltativa e senza urgenza: una scheda di rete Intel da 2,5 GbE per il NAS, che oggi lavora a 1 GbE. Non si acquista un FRITZ!Box: non migliora la topologia, il ragionamento è nel [documento sul doppio NAT](07-doppio-nat-dietro-modem-in-comodato.md).

## Prima dell'ordine

Il numero di AP è deciso il 07/10/2026: due, alimentati dallo switch XMG1915-10EP, quindi le righe dello XMG1915-10E e dell'iniettore restano solo come storia della scelta. Lo switch è confermato l'8/10/2026 anche al confronto dei prezzi (ADR-023): XMG1915-10EP, circa 291 euro al prezzo più basso trovato, perché il 10E con due iniettori costa di più e l'unica alternativa più economica è uno switch di marca generica con firmware poco documentato. Gli AP sono decisi l'8/10/2026 con il criterio della soluzione più completa al costo minore (ADR-024): due NWA130BE, con tre bande, 802.1X/RADIUS e SNMP su entrambi i piani, a 188,62-213,99 euro l'uno secondo la data. Le alternative più economiche rinunciano a una di queste funzioni o portano un controller esterno. Spesa di rete indicativa: circa 670-720 euro fra switch e AP. L'8/10/2026 è stata preparata una richiesta di preventivo di una pagina per il fornitore dell'utente, con i codici XMG1915-10EP-EU0101F e NWA130BE-EU0101F, i requisiti per un'eventuale alternativa equivalente e le domande su prezzo, disponibilità, garanzia, supporti di montaggio e licenze; il preventivo ricevuto va confrontato con i prezzi di mercato di questa pagina. Prima dell'ordine vanno ancora rilevati numero di piani, percorso cavi, posizione dei due AP, numero di client cablati, disponibilità di prese e budget.

## Sequenza di configurazione

1. Annotare subnet e gateway del Seven ed esportare OPNsense.
2. Collegare Seven LAN 2,5 GbE a OPNsense WAN e collaudare una sola LAN piatta.
3. Collegare OPNsense LAN 2,5 GbE allo switch e verificare DHCP, DNS e Internet.
4. Attivare VLAN 10, 30, 40, 50, 60 e 99 progressivamente, mantenendo il routing su OPNsense.
5. Installare un AP con uplink trunk e iniettore PoE, quindi migrare gli SSID.
6. Spegnere o restringere la Wi-Fi del Seven solo dopo il collaudo degli AP.

La guida operativa completa è [qui](05-guida-configurazione-opnsense-in-casa.md).

## Prima di comprare lo switch, 22/12/2026

Switch 10EP e due access point restano la scelta e si comprano. Dal 23/12/2026 il firewall preferito è il PC con OPNsense già pronto, da confermare con la [verifica del BIOS](25-verifica-bios-del-pc-firewall.md); la riserva è Omada ER707-M2. I criteri sono in [La rete completa e le VLAN](23-rete-completa-e-vlan.md). Dettaglio nello [studio 22](22-alternative-cloud-al-firewall-fisico.md).
