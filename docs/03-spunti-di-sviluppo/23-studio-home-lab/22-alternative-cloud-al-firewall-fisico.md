# Alternative cloud al firewall fisico

Ritorno allo [studio](README.md). Studio del 22/12/2026, richiesto dal proprietario: il PC con OPNsense acceso in continuo costa troppo, e si cerca un servizio cloud, possibilmente gratuito, che svolga la stessa funzione. La proposta è adottata lo stesso giorno con ADR-051, su delega del proprietario. Nessun account è ancora creato e nessun apparato acquistato. I limiti dei piani gratuiti sono quelli letti sulle pagine ufficiali in questa data.

## La risposta breve

Nessun servizio cloud gratuito fra quelli letti sostituisce tutto OPNsense. Il cloud gratuito copre il filtro DNS, il filtro web dei dispositivi personali e l'accesso da fuori casa. Non copre la separazione fra le reti di casa, perché il traffico fra due VLAN non esce mai verso Internet e serve un apparato locale che lo smisti.

La soluzione è in due tempi. Subito, a costo zero, il firewall resta spento e i suoi compiti utili oggi passano al Seven, a NextDNS e a Tailscale. Chi separerà le VLAN quando arriveranno switch e access point è da decidere: la scelta del router dedicato è ritirata.

## Quanto costa oggi il PC firewall

Il costo è calcolato con il motore privato delle bollette della fornitura di casa: differenza fra il costo annuo con e senza la macchina, ore ripartite per fascia, prezzi medi da gennaio ad agosto 2026, che sono gli ultimi registrati nel motore, e tariffe regolate dell'ultimo trimestre disponibile. I 38 W sono la somma di valori ipotizzati per componente: il modello di i3, la scheda madre e l'alimentatore non sono censiti, quindi il costo è indicativo. Le festività infrasettimanali sono contate come giorni feriali. Le prove interne del motore sono passate.

La potenza di 38 W è invece una stima della [scheda OPNsense](../10-firewall-before-the-switch/02-soluzione-professionale-con-opnsense-25-7.md), non una misura alla presa. Il costo le è proporzionale, quindi la prima verifica utile è un wattmetro.

| Caso | kWh/anno | Euro/anno, condizioni attuali | Euro/anno, con contratto da residente |
|---|---|---|---|
| PC firewall 38 W, sempre acceso | 332,9 | 89,21 | 80,90 |
| PC firewall 38 W, spento dalle 0 alle 7 | 235,8 | 63,94 | 58,05 |
| PC firewall 38 W, acceso solo dalle 17 alle 24 | 97,1 | 26,61 | 24,18 |
| PC firewall se assorbisse 30 W, sempre acceso | 262,8 | 70,43 | 63,87 |
| PC firewall se assorbisse 45 W, sempre acceso | 394,2 | 105,64 | 95,80 |
| Router dedicato da 5 W, sempre acceso | 43,8 | 11,74 | 10,65 |

La vecchia stima di circa 3 euro al mese moltiplicava i kWh per il solo prezzo all'ingrosso, senza perdite, dispacciamento, trasporto, oneri e imposte. Il valore coerente con la bolletta è circa 7 euro al mese.

## Che cosa fa il firewall, e chi può farlo al suo posto

| Funzione prevista per OPNsense | Cloud gratuito | Chi la copre senza il PC |
|---|---|---|
| bloccare le connessioni in ingresso non richieste | non serve | il Seven, che fa già NAT e ha il proprio firewall |
| filtrare domini pericolosi e pubblicità | sì | filtro DNS cloud, impostato su ogni dispositivo |
| filtrare web e porte dei dispositivi personali | sì, con client installato | Cloudflare One Client su PC e telefoni |
| filtrare TV, console e IoT oltre il DNS | non confermato nel piano gratuito | niente, senza un apparato locale |
| entrare in casa da fuori | sì | Tailscale, con un nodo acceso in casa |
| separare client, IoT, ospiti, servizi e gestione | no | router locale; per i soli ospiti, la rete guest del Seven in sola navigazione |
| rilevare intrusioni con Suricata | no, fra i servizi letti | niente, senza una macchina che veda il traffico |

Il Seven ha un limite che pesa sul filtro DNS. La sua pagina dice che il DNS si configura da sé e che, in alternativa, si imposta sui singoli dispositivi. Un apparato che non permette di cambiare DNS resta quindi fuori dal filtro. Spegnere il DHCP del Seven per distribuirne un altro è possibile, ma richiede di nuovo una macchina accesa.

## I servizi cloud letti

| Servizio | Piano gratuito al 22/12/2026 | Che cosa copre qui | Limite da conoscere |
|---|---|---|---|
| Cloudflare Zero Trust Free | 0 euro, 50 utenti, log per 24 ore, fino a 3 sedi DNS; filtri DNS, L4 e HTTP inclusi | la copertura più ampia: DNS per tutti, traffico web e porte dove c'è il client | i filtri di rete chiedono il client sul dispositivo; il collegamento di un'intera sede è un'aggiunta a contratto |
| NextDNS | 300.000 richieste al mese, dispositivi illimitati | filtro DNS con statistiche, il più semplice da provare | oltre la soglia continua a risolvere ma smette di bloccare; Pro a 1,99 euro al mese o 19,90 l'anno |
| Control D, DNS gratuiti | profili pronti: malware, pubblicità, famiglia; nessun tetto dichiarato nelle pagine lette | filtro DNS senza gestione | nessuna regola personale nei profili gratuiti |
| Quad9 | resolver con blocco malware e DNSSEC; la pagina letta non riporta prezzi | protezione minima, si cambia solo il DNS | nessuna personalizzazione |
| AdGuard DNS Starter | esiste come piano gratuito predefinito | filtro DNS | tetti di richieste e dispositivi non leggibili nella pagina recuperata |
| Tailscale Personal | 0 dollari, 6 utenti, dispositivi personali illimitati, 50 risorse con tag, uso non commerciale | accesso da fuori, già scelto con ADR-045 | non filtra la navigazione; il nodo in casa deve essere acceso quando serve |
| NetBird Free | 0 euro, 5 utenti, 100 macchine | alternativa a Tailscale | stesso limite |
| ZeroTier Personal | gratuito, 10 dispositivi, una rete | alternativa a Tailscale | tetto più basso degli altri |

La scelta è NextDNS impostato dentro Tailscale. Cloudflare filtra di più, ma per il filtro di rete vuole il proprio client, che è una VPN come Tailscale, e Android e iOS ne tengono attiva una sola alla volta: sul telefono si dovrebbe scegliere fra filtro e accesso a casa. NextDNS invece si imposta una volta nella console di Tailscale e vale per tutti i dispositivi collegati. Cloudflare resta possibile su un PC che non usa Tailscale. Il consumo mensile di richieste della casa non è misurato: se superasse la soglia gratuita, NextDNS smette di bloccare e il piano a pagamento costa 19,90 euro l'anno.

## Perché non un OPNsense in una macchina cloud gratuita

L'idea sarebbe tenere il firewall su una macchina virtuale gratuita e mandarle tutto il traffico di casa. Non conviene, per tre ragioni.

La prima è che in casa servirebbe comunque un apparato che apra il tunnel per tutti i dispositivi e separi le VLAN, cioè proprio il router che si voleva togliere. La seconda è la banda. Oracle Always Free offre istanze AMD fino a 50 Mbps verso Internet, contro una linea commerciale fino a 2,5 Gbit/s, e istanze Ampere da 2 OCPU e 12 GB in totale. Google include una sola e2-micro, in regioni degli Stati Uniti, con 1 GB al mese di traffico in uscita. La terza è la continuità: Oracle dichiara di poter riprendere le istanze gratuite inattive, e con loro cadrebbe la navigazione di tutta la casa. Resta anche l'onere di aggiornare un firewall esposto su Internet.

## Accenderlo a orario

Lo spegnimento notturno dalle 0 alle 7 toglie circa 25 euro l'anno su 89. L'accensione dalle 17 alle 24 ne toglie circa 63. Il risparmio è reale, ma ha un prezzo diverso da quello del NAS. Quando il NAS è spento manca un servizio; quando è spento il firewall manca Internet a tutto ciò che gli sta dietro, access point compresi, insieme alla VPN e all'instradamento fra le VLAN.

L'accensione a orario ha quindi senso per un firewall usato come laboratorio, con la casa collegata al Seven. Non è adatta a un firewall da cui dipende la rete di casa.

Aggiornamento del 23/12/2026. Il proprietario valuta comunque il PC acceso dalle 7 alle 24, sapendo che di notte la rete dietro il firewall si ferma. Conti e modi di accensione in [Quanto costa il PC firewall acceso a orario](24-costi-del-pc-firewall-a-orario.md).

## Quando servirà separare le reti

Il progetto prevede sei VLAN, e per filtrarne il traffico serve un punto di controllo locale. Le strade lette sono tre.

| Strada | Consumo | Che cosa si perde |
|---|---|---|
| router dedicato, per esempio MikroTik hEX S 2025: 5 W massimi senza accessori, 69 dollari di listino | circa 11-12 euro l'anno | porte Ethernet a 1 Gbit/s, con 2,5 Gbit/s solo sulla SFP; niente Suricata; configurazione RouterOS da imparare |
| OPNsense come macchina virtuale sul futuro server Proxmox | da misurare; conviene solo se il server resta comunque acceso | firewall e servizi cadono insieme; servono le schede di rete adatte |
| routing fra VLAN sullo switch XMG1915-10EP | nessun apparato in più | la scheda tecnica elenca il routing ma non filtri per indirizzo IP: instraderebbe fra le zone senza poterle separare |

Il router dedicato era stato scelto ed è stato ritirato lo stesso giorno: la decisione è aperta. Rispetto al PC sempre acceso toglie fra 70 e 77 euro l'anno, quindi si ripaga in circa un anno se il prezzo al dettaglio, IVA compresa, resta in quell'ordine. Il prezzo in Italia non è stato verificato. La terza strada va esclusa per la separazione fino a prova contraria sul manuale completo.

Aggiornamento dello stesso giorno. Il proprietario vuole superare 1 Gbps e scarta per il prezzo UniFi Cloud Gateway Max. Restano esclusi per la velocità Cloud Gateway Ultra e hEX S. Il confronto aggiornato è in [La rete completa e le VLAN](23-rete-completa-e-vlan.md).

## La soluzione adottata

Nel primo tempo non si compra niente. Il PC firewall resta spento: il proprietario conferma il 22/12/2026 che non gli è collegato nulla e che lo switch è ancora da comprare. Il Seven continua a bloccare gli ingressi, NextDNS filtra i dispositivi personali e Tailscale li collega fra loro. Si evitano gli 81-89 euro l'anno stimati per il funzionamento continuo.

Nel secondo tempo arrivano lo switch XMG1915-10EP e i due NWA130BE, e la rete è quella già progettata: stesse VLAN, zone e regole. Il proprietario conferma che comprerà lo switch. Resta aperto quale macchina separa le VLAN: il PC OPNsense, OPNsense sul server Proxmox, che il piano prevede sempre acceso, oppure un router dedicato. Si decide guardando insieme quali macchine restano accese. Il proprietario vuole riusare le due TX201 in un PC fisso. L'OPNsense fisico rimane disponibile come laboratorio, da accendere quando lo si studia.

## Messa in opera del primo tempo

1. Creare un account NextDNS e un profilo, attivando le protezioni di sicurezza e un elenco di blocco della pubblicità.
2. Creare la rete Tailscale personale e installare il client su PC e telefoni.
3. Nella console Tailscale, pagina DNS, aggiungere NextDNS come nameserver globale con l'indirizzo IPv6 del profilo, poi attivare *Override DNS servers*.
4. Sui dispositivi senza Tailscale che permettono di cambiare DNS, come alcune TV, impostare a mano un resolver con blocco malware, per esempio Quad9.
5. Eseguire le prove della tabella finale, compresa quella con Tailscale disconnesso.

Per filtrare la navigazione non serve nessuna macchina accesa in casa. Un nodo acceso serve solo per raggiungere da fuori NAS e altri apparati, e si sceglie quando le condivisioni del NAS saranno pronte. Per impostazione predefinita Tailscale comunica a NextDNS nome, sistema e identificativo dei dispositivi; l'attributo `nextdns:no-device-info` lo evita.

## Decisioni che cambiano

ADR-051 rivede quattro punti. OPNsense su macchina dedicata, ADR-002, passa da firewall di casa a laboratorio. Il DNS interno e ricorsivo di ADR-007 è sospeso finché non esiste una macchina adatta sempre accesa: nel frattempo NextDNS vede i nomi richiesti, ed è il prezzo di riservatezza di questa scelta. L'accesso con WireGuard su OPNsense di ADR-025 e ADR-037 è sospeso insieme al firewall, e per l'accesso remoto vale Tailscale, già indicato da ADR-045. Suricata su OPNsense, ADR-028, è sospesa; Wazuh resta in programma.

## Verifiche da eseguire

| Prova | Che cosa stabilisce |
|---|---|
| stesso dominio con Tailscale disconnesso | se il filtro cade quando il client è spento; la documentazione letta non lo dice |
| richieste NextDNS dopo un mese | se la soglia gratuita basta alla casa |
| wattmetro sul PC firewall, solo se lo si riaccende stabilmente | se i 38 W stimati sono reali |
| dominio di prova bloccato e dominio normale consentito, da PC e telefono | che il filtro DNS agisca davvero |
| stessa prova dopo aver riportato il DNS a quello automatico | che il blocco dipenda dal filtro e non da altro |
| accesso con Tailscale da rete mobile, con un dispositivo ammesso e uno no | che l'accesso da fuori funzioni e che neghi chi deve negare |

Nessuna di queste prove è stata eseguita.

## Fonti

Pagine ufficiali lette il 22/12/2026, registrate in [SOURCES.md](../../../SOURCES.md) alle voci S297-S308, con Zyxel in S10 e Tailscale in S183: [piani Cloudflare Zero Trust](https://www.cloudflare.com/plans/zero-trust-services/), [tabella dei piani SASE](https://www.cloudflare.com/plans/sase-zero-trust.md), [criteri di rete Gateway](https://developers.cloudflare.com/cloudflare-one/traffic-policies/network-policies/), [NextDNS](https://nextdns.io/pricing), [Control D](https://controld.com/free-dns), [AdGuard DNS](https://adguard-dns.io/en/license.html), [Quad9](https://quad9.net/service/service-addresses-and-features/), [ZeroTier](https://www.zerotier.com/pricing/), [NetBird](https://netbird.io/pricing), [Oracle Always Free](https://docs.oracle.com/en-us/iaas/Content/FreeTier/resourceref.htm), [Google Cloud gratuito](https://docs.cloud.google.com/free/docs/free-cloud-features), [MikroTik hEX S 2025](https://mikrotik.com/product/hex_s_2025) e [funzioni Zyxel XMG1915](https://www.zyxel.com/global/en/products/switch/xmg1915-series/features). Per [Tailscale](https://tailscale.com/pricing) la voce esiste già nel registro. Per la messa in opera, voci S309-S311: [NextDNS dentro Tailscale](https://tailscale.com/kb/1218/nextdns), [convivenza con altre VPN](https://tailscale.com/kb/1105/other-vpns) e [router di sottorete](https://tailscale.com/kb/1019/subnets). La valutazione Cloudflare precedente è nello [studio 15](15-cloudflare-zero-trust-e-alternative.md).
