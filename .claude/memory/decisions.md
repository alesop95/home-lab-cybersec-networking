# Registro delle decisioni

> Registro ADR-lite, append-only. Ogni voce fissa una decisione architetturale con il suo contesto, le alternative considerate e le conseguenze accettate. Una decisione non si cancella e non si riscrive: se cambia, si aggiunge una voce nuova che la supera e si annota la sostituzione nella voce vecchia. Le decisioni qui registrate sono ricostruite dal documento sorgente e dalle evidenze del progetto, non inventate; dove la fonte non permette di stabilire una data, il campo lo dichiara.

## ADR-001, il firewall sta a valle del modem dell'operatore

Data: fine febbraio 2026, consolidata con il ticket del 26/02 e la conferma del 28/02. Stato: accettata, non reversibile senza cambiare contratto o apparato.

Contesto. L'obiettivo iniziale era rendere il firewall l'apparato di frontiera, collegandolo direttamente all'ONT e riducendo il modem dell'operatore a punto di accesso wireless. Due evidenze indipendenti lo escludono: una prova condotta da un fornitore, che ha collegato il firewall direttamente all'ONT senza ottenere traffico, e la conferma esplicita dell'assistenza tecnica. La causa più probabile è che l'ONT sia vincolato all'indirizzo hardware del modem fornito in comodato, comportamento non standard ma adottato da alcuni operatori. Si aggiunge che l'interfaccia del modem non espone alcuna modalità bridge, né passthrough del protocollo di autenticazione, né passthrough di VLAN.

Alternative considerate. Collegare il firewall direttamente all'ONT, scartata perché non funziona. Attivare un modem di proprietà con la procedura dedicata dell'operatore, tenuta aperta come possibilità futura ma non perseguita perché comporta l'acquisto di un apparato e la riapertura del tema dei parametri di accesso.

Decisione. La catena è ONT, modem dell'operatore, firewall, switch, access point. Il modem termina la sessione con l'operatore e detiene l'indirizzo pubblico; il firewall è il router e il punto di sicurezza di tutte le reti interne.

Conseguenze accettate. Doppio NAT strutturale. La rete wireless del modem resta fuori dal perimetro del firewall finché non viene sostituita da access point a valle. I parametri di accesso alla rete dell'operatore, cioè protocollo e VLAN, diventano irrilevanti per la configurazione del firewall, perché restano interni al modem: è l'unica conseguenza positiva del vincolo.

## ADR-002, OPNsense come piattaforma firewall

Data: non databile con precisione dal sorgente, precedente all'installazione del 16/01/2026. Stato: accettata, attuata parzialmente.

Contesto. Serve una piattaforma firewall in grado di gestire 2,5 Gbps reali con traduzione di indirizzi con stato, VLAN e VPN, su hardware x86 riutilizzato.

Alternative considerate. Un mini-PC generico di importazione con firewall preinstallato, scartato per assenza di garanzie su firmware documentato, aggiornamenti di sicurezza e qualità della componentistica, che in un apparato di sicurezza sono il punto di rottura. pfSense, scartato per decisioni di licenza e una tabella di marcia meno aperta, pur restando tecnicamente valido. Una distribuzione Linux generica con filtro di pacchetti configurato a mano, scartata perché richiederebbe messa a punto profonda di tabelle, tracciamento connessioni, affinità degli interrupt e gestione manuale degli aggiornamenti, aumentando il rischio operativo. IPFire, confrontato voce per voce e scartato per prestazioni meno prevedibili in traduzione intensiva e per un'integrazione dei servizi meno ricca. NethSecurity, citata e non valutata.

Decisione. OPNsense 25.7, installazione bare-metal su macchina dedicata, con WAN e LAN su schede fisicamente separate e nessun servizio estraneo alla sicurezza in esecuzione su quella macchina.

Conseguenze accettate. Lo stack è FreeBSD, quindi la nomenclatura delle interfacce segue il driver e non la convenzione prevedibile di Linux, e la compatibilità delle schede va valutata sul supporto FreeBSD e non su quello Linux.

## ADR-003, tre interfacce fisiche per tre zone

Data: non databile con precisione, contestuale alla scelta dell'hardware. Stato: accettata, non ancora attuata.

Contesto. La macchina scelta ha una scheda gigabit integrata e due slot liberi, riempiti con due schede a 2,5 Gbps basate su chipset Realtek RTL8125B, per una spesa complessiva contenuta.

Decisione. Una scheda a 2,5 Gbps come WAN verso il modem, l'altra come LAN verso lo switch, la gigabit integrata come zona esposta. Le velocità non sono vincolate dal ruolo logico: la zona esposta sta sulla porta più lenta perché il servizio che ospiterà non ha bisogno di banda multigigabit.

Alternative considerate. Schede Intel della serie i225 o i226, riconosciute come più affidabili sotto lo stack FreeBSD, non acquistate per costo; le Realtek sono documentate come pienamente supportate dal driver nelle versioni recenti. Adattatori da USB a 2,5 Gbps, esclusi per latenza, instabilità sotto carico e comportamento imprevedibile.

Conseguenze accettate. Se in futuro emergesse instabilità sotto carico, la sostituzione delle due schede con equivalenti Intel è un intervento circoscritto che non tocca l'architettura.

## ADR-004, richiesta e adozione dell'indirizzo pubblico statico

Data: richiesta il 26/02/2026, sollecitata e confermata il 05/03/2026. Stato: accettata, attuata.

Contesto. Il progetto prevede di esporre almeno un servizio dalla zona esposta. Su linea residenziale l'indirizzo pubblico è tipicamente dinamico, e la sua variazione, pur non periodica, invalida sessioni attive, richiede aggiornamento del nome DNS con una finestra di incoerenza legata al tempo di vita della cache, e rompe qualunque autorizzazione basata su indirizzo presso terzi.

Decisione. Richiesta dell'indirizzo statico all'operatore, ottenuta senza costi aggiuntivi trattandosi di un profilo residenziale.

Conseguenze. Decade l'intera linea di implementazione della gestione endpoint basata su DNS dinamico, che resta nella documentazione come analisi dei limiti di un indirizzo dinamico e non come piano. Diventa praticabile la pubblicazione di servizi con inoltro di porte dalla zona esposta.

Nota di verifica. Al momento della lettura dell'interfaccia del modem in febbraio, la connessione attiva risultava essere quella mobile di riserva e non la fibra, quindi i parametri letti in quella occasione non sono quelli della linea in fibra. La rilettura a fibra attiva è fra le pendenze.

## ADR-005, switch gestito di livello 2 senza alimentazione via cavo

Data: non databile con precisione, successiva alla scelta del firewall. Stato: accettata, non ancora acquistato.

Contesto. Serve distribuzione a 2,5 Gbps con segmentazione, a valle di un firewall che è già l'unico punto di decisione di livello 3.

Alternative considerate. Uno switch non gestito, scartato perché non riconosce le etichette di VLAN e quindi rende impossibile la segmentazione. Un modello con routing di livello 3, scartato perché quella capacità non serve in una topologia dove nessun traffico fra VLAN deve evitare il firewall, e costa di più. Un modello di un vendor la cui gestione dipende da un controller esterno, scartato perché introduce una dipendenza infrastrutturale che una rete domestica non ha motivo di assumere, e senza il controller si comporta di fatto come un non gestito.

Decisione. Zyxel XMG1915-10E, otto porte a 2,5 Gbps più due porte ottiche a 10 Gbps per collegamenti futuri, gestione locale via interfaccia web senza software esterno, senza alimentazione via cavo.

Conseguenze accettate. L'access point al piano inferiore va alimentato con un iniettore separato, il cui modello è già individuato, perché lo switch non fornisce alimentazione sulle porte.

## ADR-006, il wireless passa dal firewall tramite access point a valle

Data: non databile con precisione, discende da ADR-001. Stato: accettata, non attuata.

Contesto. Con il firewall a valle del modem, la rete wireless generata dal modem è interna alla LAN del modem stesso e non attraversa il firewall.

Alternative considerate. Mettere il modem in bridge, preclusa dal firmware. Accettare il wireless scoperto, scartata perché è il segmento con la superficie d'attacco più ampia e i client meno controllabili.

Decisione. Tutto il wireless viene rifatto con access point collegati allo switch a valle del firewall, che agiscono come ponti di livello 2 e non fanno routing; la radio del modem viene spenta o ridotta a sola rete ospiti.

Conseguenze accettate. Serve portare un cavo al piano inferiore, che è la parte materialmente più difficile del progetto, e serve un iniettore per l'alimentazione.

## ADR-007, DNS interno come punto di controllo, non come servizio accessorio

Data: non databile con precisione. Stato: accettata, non attuata.

Contesto. Il traffico DNS precede qualunque connessione e ne rivela la destinazione. Lasciarlo a un resolver di terzi significa cedere visibilità e controllo su tutto ciò che la rete raggiunge.

Alternative considerate. Un solo motore di blocco pubblicitario che inoltra a un resolver pubblico, scartato perché è un filtro davanti a una dipendenza esterna, non un'infrastruttura DNS: mantiene l'esposizione delle interrogazioni e il punto singolo di guasto altrove. Un resolver ricorsivo nudo, scartato perché non offre policy.

Decisione. Motore di policy davanti a resolver ricorsivo completo con validazione crittografica delle risposte, su una macchina dedicata con indirizzo interno fisso. Il firewall consente traffico DNS in uscita soltanto da quell'indirizzo.

Conseguenze accettate. La regola di uscita sul firewall è parte integrante della decisione, non un'aggiunta: senza di essa qualunque client può aggirare la policy e la configurazione diventa decorativa. Non si distribuisce ai client alcun resolver esterno come secondario, perché molti stack ricadono sul secondario alla prima risposta negativa.

## ADR-008, la documentazione si genera, non si scrive due volte

Data: 24/08/2026. Stato: superata da ADR-010 il 25/08/2026. Resta valida la parte sull'ingestione iniziale, cioè che il contenuto è entrato nel repository per conversione deterministica e non per riscrittura; non vale più la parte sulla rigenerazione continua.

Contesto. La base documentale è un unico documento Word molto grande, che l'autore continua a modificare. Riscrivere a mano il suo contenuto nel repository creerebbe due verità destinate a divergere.

Alternative considerate. Riscrittura curata in una ventina di documenti tematici, scartata perché la completezza dipenderebbe dalla riscrittura invece che da un controllo meccanico, e perché ogni modifica al sorgente andrebbe riportata a mano. Solo albero generato senza layer curato, scartata perché un dump navigabile non dice quale sia lo stato del progetto né perché le scelte sono quelle.

Decisione. Conversione deterministica e ripetibile del sorgente in un albero versionato, con verifica automatica di completezza, più un layer curato scritto a mano che vive accanto all'albero e non dentro di esso. I file generati non si modificano mai a mano: si corregge il sorgente, oppure si aggiunge un banner nel sidecar delle annotazioni.

Conseguenze accettate. Chi clona il repository non può rigenerare l'albero, perché il sorgente non è versionato. La documentazione resta leggibile ma la sua rigenerazione dipende dal materiale locale dell'autore.

## ADR-009, anonimizzazione come regola di generazione, applicata anche ai titoli

Data: 24/08/2026. Stato: accettata, attuata.

Contesto. Il repository è destinato a un remoto pubblico e il materiale contiene l'indirizzo dell'abitazione, l'indirizzo pubblico statico della linea, identificativi di apparato, nomi macchina, numeri di serie, nomi di persona e riferimenti contrattuali. Presi insieme descrivono dove si trova una casa, come raggiungerla e che cosa c'è dentro.

Alternative considerate. Revisione manuale del testo generato, scartata perché verrebbe annullata alla rigenerazione successiva. Pubblicare solo il layer curato tenendo l'albero generato in locale, scartata perché il dettaglio fine non sarebbe più recuperabile da un clone.

Decisione. Le sostituzioni vivono in un sidecar privato applicato dal convertitore, i valori reali in una mappa privata, e un guard-rail eseguibile controlla tutti i file tracciati prima di ogni commit. La redazione si applica anche ai titoli, perché dal titolo discendono lo slug del file e il nome della cartella: senza questa estensione due nomi propri sarebbero finiti nei percorsi di file tracciati, dove nessuna redazione del corpo li avrebbe raggiunti. Il convertitore è stato modificato di conseguenza rispetto alla versione del pacchetto di origine.

Conseguenze accettate. Restano reali per decisione motivata i nomi di operatore e vendor, i modelli di apparato, il piano di indirizzamento privato, gli indirizzi di gestione di fabbrica, gli indirizzi pubblici di transito di un traceroute, i contatti istituzionali di un registro regionale e i prezzi di listino pubblici. Il razionale di ciascuna eccezione è scritto nella regola, perché un'eccezione non motivata diventa una crepa.

Aggiornamento del 25/08/2026. Con ADR-010 l'albero non si rigenera più, quindi il sidecar di redazione non viene più applicato a ogni corsa: il contenuto nuovo si scrive già anonimizzato. Il presidio resta il guard-rail eseguibile, che è sempre stato la parte che conta, perché il sidecar sostituiva i valori noti mentre il guard-rail verifica il risultato. Il sidecar si conserva come registro di ciò che è stato sostituito nella prima stesura, e va comunque tenuto allineato alla mappa insieme al file dei pattern.

## ADR-010, la fonte diventa il repository, non più il documento Word

Data: 25/08/2026. Stato: accettata, attuata. Supera ADR-008.

Contesto. Con la conversione completata e verificata, tenere il documento Word come fonte viva ha smesso di avere senso e ha cominciato ad avere costi. È un binario da ventun megabyte, non diffabile, modificabile solo dentro un elaboratore di testi fuori dalla portata dell'agente, che per essere letto richiede la disciplina della disclosure progressiva e che per essere aggiornato impone un ciclo di rigenerazione dell'intero albero. Il modo in cui il lavoro procede davvero, invece, è aprire una sessione nuova sul repository e continuare da dove si era rimasti.

Il punto non è l'eleganza del formato ma dove vive la continuità. Se la fonte è il Word, una sessione nuova deve prima ricostruirsi il contesto da un binario; se la fonte è il repository, la continuità è già scritta nei file che la sessione legge comunque all'avvio, cioè l'indice di memoria, le schede di contesto e l'albero.

Alternative considerate. Tenere entrambe le fonti vive, scartata subito perché produrrebbe due verità destinate a divergere, che è esattamente il problema che ADR-008 voleva evitare. Continuare con il Word come fonte e usare il repository come sola vetrina, scartata perché è lo stato che si sta abbandonando. Reimportare occasionalmente da un Word aggiornato, scartata perché incompatibile con la manutenzione a mano: una reimportazione sovrascriverebbe il lavoro fatto nel frattempo.

Decisione. L'albero `docs/` passa a manutenzione manuale. Il documento Word resta in `_notes/sorgenti/` come archivio della prima stesura e prova di provenienza, non come fonte. Il convertitore resta nel repository perché è lo strumento che ha prodotto l'albero e la sua storia va conservata, ma non va più eseguito su `docs/`.

Attuazione. Il lucchetto non è una raccomandazione scritta ma un controllo nel codice: il convertitore scrive nella cartella di destinazione un timbro `.generato-da-docx`, e si rifiuta di scrivere in una cartella che contiene già documenti senza quel timbro. Congelare l'albero è consistito nel rimuovere il timbro. Chi dovesse insistere ha l'opzione esplicita `--forza`, che il messaggio di errore nomina insieme alla conseguenza. La ragione per cui serve un controllo e non una nota è che la procedura di rigenerazione era scritta in quattro file diversi, e una sessione futura che ne legge uno la eseguirebbe in buona fede.

Conseguenze. I marcatori che escludevano l'albero dalla normalizzazione Markdown sono stati rimossi e l'albero è stato normalizzato: non è più testo verbatim di una fonte esterna, è documentazione del progetto come tutto il resto. Il sidecar delle annotazioni non viene più applicato e i suoi banner sono ormai testo dentro i file. La coerenza dell'albero, che prima era garantita per costruzione dalla struttura dei titoli del sorgente, ora va verificata, e per questo esiste `tools/check-docs-tree.py`. I prefissi numerici di cartelle e file restano come nomi stabili e non si rinumerano più: per inserire qualcosa si usa il primo numero libero.

## ADR-011, il NAS non resta accesso sempre: finestra di accensione notturna

Data: 02/09/2026. Stato: accettata, non ancora attuata perché la macchina non è assemblata.

Contesto. L'analisi delle sei bollette mensili del 2026 ha prodotto un numero che ha cambiato la valutazione del progetto. Il costo marginale di un kilowattora su questa fornitura è di 0,256 euro, comprensivo di accisa e imposta, e va distinto dal prezzo medio apparente di 0,558 euro che si ottiene dividendo la spesa totale per i consumi: quel secondo numero è gonfiato dai costi fissi mensili divisi su un consumo domestico basso, scenderebbe da solo se il consumo aumentasse, e non serve a decidere niente. Con il costo marginale, un archivio di rete stimato a sessanta watt alla presa e acceso in continuo costa circa centotrentacinque euro all'anno.

Il dato che ha determinato la decisione non è però il valore assoluto ma il rapporto. L'abitazione consuma circa ottantasette kilowattora al mese, una frazione della media domestica nazionale, e la macchina ne consumerebbe quarantaquattro: un incremento di circa la metà del consumo elettrico di casa, che nei mesi estivi rilevati a sessanta e sessantadue kilowattora renderebbe l'archivio di rete il singolo apparato che consuma più di ogni altro. La ragione non è che sessanta watt siano molti, ma che il funzionamento è continuo mentre tutto il resto della casa consuma poco: è il tempo di accensione a determinare il costo, non la potenza.

Alternative considerate. Il funzionamento continuo, che è il default implicito di ogni progetto di archivio di rete e che si sarebbe adottato senza porsi la domanda. La sospensione dei dischi durante il funzionamento, scartata come misura principale perché produce cicli di avvio molto frequenti sui dischi meccanici e perché le verifiche periodiche li risvegliano comunque, quindi il risparmio è minore di quanto sembra e l'usura maggiore. La riduzione della memoria o la rinuncia a un disco a stato solido, scartate perché valgono pochi watt e costano funzioni che servono. L'acquisto di un alimentatore nuovo ed efficiente, che rientrerebbe in tre o quattro anni e resta marginale rispetto alla scelta fra quelli già disponibili.

Decisione. La macchina resta spenta nelle ore notturne, con due orari distinti fra i giorni lavorativi e il fine settimana, per un totale di cinquanta ore spente su centosessantotto, cioè il settanta per cento di tempo acceso. Il risparmio è di quaranta euro all'anno, cioè il trenta per cento del costo di esercizio, e riduce l'incremento sul consumo di casa dal cinquanta al trentacinque per cento.

Va detto che una valutazione preliminare, fatta ipotizzando quattro ore di accensione al giorno, indicava un fattore sei di risparmio. Con una finestra di sedici o diciassette ore quel fattore non si realizza e il risparmio reale è di un terzo: la differenza fra le due cifre è significativa e la registrazione della decisione la conserva, perché una decisione presa su un numero sbagliato va rivalutata quando il numero si corregge, e in questo caso la decisione regge comunque.

Attuazione. Servono due meccanismi distinti e non uno, ed è il punto in cui un piano approssimativo si rompe. Lo spegnimento si programma dal sistema operativo con un'attività pianificata, perché è l'unico meccanismo che distingue i giorni della settimana, e deve essere un arresto ordinato: il file system è transazionale e non si corromperebbe nemmeno con un taglio di corrente, ma le scritture in volo si perderebbero, e una macchina il cui scopo è custodire dati non si spegne strappando la spina. La riaccensione non può venire dal sistema, che a macchina spenta non gira, e viene dall'allarme dell'orologio in tempo reale del firmware, che il manuale documenta come capace di programmare giorni e ore. È preferibile al risveglio da rete, che la scheda pure supporta, perché non dipende da nessun apparato esterno.

L'allarme del firmware ammette un solo orario giornaliero mentre la decisione ne prevede due: si imposta sull'orario più precoce e si accetta che nel fine settimana la macchina si accenda un'ora e mezza prima del necessario, per un costo di meno di trenta centesimi al mese. Complicare la configurazione per recuperarli sarebbe un cattivo scambio.

Conseguenze. Le attività pianificate non girano a macchina spenta e non lo segnalano: ogni orario va ricollocato dentro la finestra di accensione, e deve avere il tempo di completarsi prima dello spegnimento. Il caso concreto è la verifica periodica dell'integrità del pool, che il sistema crea da sé a mezzanotte del sabato e che con questa finestra partirebbe due ore e mezza prima di uno spegnimento, venendo interrotta: va spostata alla mattina del sabato, subito dopo la riaccensione. I salvataggi automatici notturni da altri apparati non troverebbero la destinazione, ed è il conflitto più sostanziale perché essere destinazione dei backup della rete è uno degli usi principali di un archivio di rete: se quell'uso si concretizza, gli orari vanno portati dentro la finestra oppure la finestra va ripensata. L'impostazione di riaccensione dopo un'interruzione di corrente resta incondizionata, perché l'alternativa che ripristina lo stato precedente introduce un modo di fallire peggiore, cioè una macchina che resta spenta quando la si vuole accesa.

Un timore che non si realizza riguarda l'usura dei dischi: uno spegnimento al giorno significa circa trecentosessantacinque cicli all'anno contro tolleranze dichiarate di decine di migliaia, e non è una sollecitazione significativa.

## ADR-012, l'alimentatore si sceglie fra quelli disponibili, e più piccolo è meglio

Data: 03/09/2026. Stato: accettata, da attuare durante l'assemblaggio.

Contesto. Il progetto dispone degli alimentatori di tutte le macchine dismesse, e la scelta fra loro non è indifferente. Un alimentatore rende al meglio attorno al cinquanta per cento del carico nominale e perde rapidamente scendendo; la macchina assorbirà fra trenta e quarantacinque watt in continua, che su un alimentatore da cinquecento watt è il nove per cento del carico, cioè la zona peggiore della curva. La differenza di rendimento fra un alimentatore mal dimensionato e uno adatto, in quella zona, vale cinque a dieci watt continui, cioè da undici a ventidue euro all'anno su una macchina il cui costo di esercizio complessivo è di circa novantacinque.

Il fatto controintuitivo, e la ragione per cui questa decisione merita di essere registrata, è che un alimentatore più piccolo è migliore e non peggiore, purché copra il picco. La certificazione di efficienza più diffusa misura il rendimento al venti, al cinquanta e al cento per cento del carico e non dice nulla su cosa accade al dieci per cento, che è invece la condizione in cui questa macchina lavorerà per tutta la sua vita: soltanto il livello più alto della scala specifica anche quel punto. Un alimentatore da settecentocinquanta watt certificato, a quaranta watt di carico, può rendere peggio di uno da trecento non certificato.

Il picco da coprire non è il consumo a riposo. All'accensione i dischi meccanici assorbono da venti a venticinque watt ciascuno per qualche secondo mentre i motori raggiungono la velocità di regime, quindi il picco realistico dell'intera macchina sta fra centocinquanta e duecento watt.

Alternative considerate. L'acquisto di un alimentatore nuovo ed efficiente, che costerebbe fra cinquanta e settanta euro e rientrerebbe in tre o quattro anni: scartato come primo passo perché marginale, e riproponibile se la scelta fra quelli disponibili non desse un candidato adatto. Il confronto misurato alla presa fra i migliori candidati, che sarebbe il metodo più rigoroso perché la differenza fra due letture nella stessa condizione è direttamente la differenza di rendimento sul carico reale: scartato per proporzionalità, perché richiede di montare e smontare la macchina più volte per un guadagno che la lettura delle etichette approssima abbastanza bene.

Decisione. Si scelgono per lettura delle etichette, con criteri in ordine di importanza: la potenza nominale più bassa che copra duecento watt di picco, quindi un obiettivo fra trecento e quattrocento watt; poi la certificazione più alta a pari potenza; poi la data di fabbricazione più recente, perché i condensatori elettrolitici degradano con il tempo e con il calore e un alimentatore di dodici anni può avere capacità residua molto inferiore alla nominale; e infine la disponibilità dei connettori necessari, cioè ventiquattro pin per la scheda, otto pin per il processore e almeno quattro connettori per dischi.

Va verificata anche la corrente disponibile sulla linea a dodici volt, che è quella da cui si alimenta praticamente tutto in una macchina moderna e che su alimentatori vecchi o economici è molto inferiore a quanto il totale dichiarato suggerisce.

Conseguenze. La lettura delle etichette non si può fare con il censimento software, e non è una lacuna degli strumenti: un alimentatore ATX non ha nessuna interfaccia dati verso la scheda madre, quindi non esiste una classe da interrogare e l'etichetta è la sola fonte. Ne discende che questa attività appartiene alla fase di smontaggio, quando i case sono comunque aperti, e non alla preparazione: l'etichetta è spesso girata verso l'interno del case e può richiedere di sfilare l'alimentatore per leggerla.

## ADR-013, il pool dati nasce da quattro dischi recuperati da un QNAP dismesso, non da un acquisto

Data: 22/09/2026. Stato: superata il 07/10/2026 da ADR-014, perché i dischi non si libereranno. Il ragionamento sul lotto unico e sulla qualificazione resta valido come metodo per qualunque disco usato.

Contesto. La creazione del pool dei dati era l'unico passo del sottoscopo NAS che attendeva una decisione, dichiarata identica in tre documenti come acquisto di dischi meccanici a registrazione convenzionale. Diventano invece disponibili quattro dischi da 2 TB gratuiti provenienti da un QNAP TS-410U aziendale in dismissione, dove lavorano in RAID 5 da quattordici anni: tre Samsung HD204UI e un Toshiba DT01ACA200. Coprono esattamente le quattro porte SATA libere della base, il che invita a montarli tutti, ma lo SMART letto dall'interfaccia del QNAP dice una cosa che cambia la conclusione.

I riscontri che contano. Tutti e quattro hanno zero settori riallocati e temperature fra trenta e trentacinque gradi: meccanicamente non mostrano degrado. L'età è però fuori dalle curve pubblicate, perché i Samsung stanno a 125.339, 125.318 e 125.225 ore e il Toshiba a 104.496, mentre l'analisi Backblaze più ampia colloca il picco di guasto a dieci anni e tre mesi: qualunque stima di vita residua è un'estrapolazione oltre i dati e va dichiarata tale. Soprattutto, i tre Samsung hanno seriali consecutivi e ore identiche a meno di un millesimo, cioè sono dello stesso lotto con la stessa storia di carico: fra loro il guasto non è indipendente, e uno specchio composto da due di loro sarebbe ridondanza sulla carta e non nei fatti, perché il calcolo di ridondanza assume guasti scorrelati. Infine il firmware dei Samsung è 1AQ10001, la versione col difetto di corruzione su IDENTIFY/SMART durante NCQ, il cui correttivo non cambia il numero di versione: non si può stabilire per lettura se sono già corretti.

Alternative considerate. Due specchi con tutti e quattro i dischi, cioè 4 TB utili: scartata come forma predefinita perché il secondo specchio sarebbe di Samsung gemelli, e resta ammessa solo come esito condizionato al dimensionamento, con la dichiarazione esplicita che quella zona del pool ha ridondanza più debole. raidz2 su quattro dischi, che tollera due guasti qualsiasi: scartata perché la ricostruzione legge tutti i superstiti e dura molto più a lungo, stressando proprio i gemelli anziani nel momento peggiore. raidz1, 6 TB utili: scartata perché un solo guasto tollerato e nessuna parità residua a fronte di un errore di lettura durante la ricostruzione sono la combinazione peggiore su dischi di questa età. L'acquisto di dischi nuovi destinati all'uso continuo: rimandato, perché questi coprono il fabbisogno a costo zero, con una regola d'ingaggio severa.

Decisione. Nel pool dati entra un solo specchio, che accoppia il Toshiba con un Samsung: è l'unica coppia del gruppo i cui elementi non condividono lotto, marca, generazione, velocità e storia di carico, quindi l'unica con ridondanza reale. Un secondo Samsung resta nella macchina come riserva a caldo sulla porta SATA libera. Il terzo Samsung esce dal NAS e va alla scorta con la sola rete Intel, che l'inventario descrive come l'unica a cui manca soltanto un disco, sciogliendo il vincolo dichiarato dei zero dischi in magazzino e sbloccando il secondo nodo di laboratorio. Prima di montarli i dischi si qualificano con badblocks -wsv seguito da smartctl -t long, con scarto su qualunque valore diverso da zero negli attributi 5, 197, 198 e 199: la cancellazione con shred o con la pulizia integrale non si fa, perché cancella senza verificare e lo scopo qui è scoprire un disco marcio mentre è ancora vuoto. Il dimensionamento resta l'unico nodo aperto e si chiude misurando l'occupato del QNAP prima di creare il pool: sotto i 2 TB la forma descritta basta, sopra rientra il terzo Samsung come secondo specchio.

Conseguenze. La decisione sull'acquisto dei dischi, prima pendenza del sottoscopo NAS, si chiude. L'inventario delle scorte perde il suo vincolo dominante dichiarato, cioè i zero dischi in magazzino. Il conteggio dei connettori SATA dell'alimentatore sale da quattro a cinque, e il picco allo spunto va ricalcolato con tre dischi in rotazione, restando dentro l'obiettivo dei trecento-quattrocento watt. Il consumo stimato passa da una spesa annua di circa novantacinque euro a circa centodieci sulla finestra di ADR-011, recuperabili in parte mettendo in sospensione la sola riserva a caldo. Restano due dati fisici da rilevare a case aperto, il numero di alloggiamenti da 3,5 pollici della gabbia e l'etichetta dell'alimentatore, e nessun dato la cui unica copia sia su questi dischi può abitarli, perché restano supporti da tavolo a fine vita.

## ADR-014, i dischi del QNAP non arriveranno: il pool dati torna senza dischi

Data: 07/10/2026. Stato: accettata. Decisione dell'utente. La strada fra le tre elencate nelle conseguenze è stata scelta lo stesso giorno in ADR-015: partenza senza dischi meccanici.

Contesto. ADR-013 aveva costruito il pool dati sui quattro dischi da 2 TB del QNAP aziendale in dismissione, presupponendo che si liberassero. L'utente ha comunicato il 07/10/2026 che nessuno di quei dischi è libero e che non lo sarà.

Decisione. ADR-013 decade per intero nella sua parte attuativa: niente specchio Toshiba più Samsung, niente riserva a caldo, niente Samsung alla scorta, niente Passo 4.4 di qualificazione su quei dischi. Il magazzino torna a zero dischi meccanici, che è il vincolo dominante dichiarato dall'inventario prima del 22/09.

Conseguenze. La provenienza dei dischi del pool dati torna una decisione aperta, con tre strade che non si escludono nel tempo: acquisto di due dischi CMR da uso continuo in specchio; avvio del NAS senza pool dati, con il solo pool applicazioni sui due NVMe da 1 TB in specchio a ospitare anche i dati finché bastano; oppure un singolo NVMe per le applicazioni e l'altro per i dati, senza ridondanza, che si sconsiglia. La scorta con la sola rete Intel torna senza disco. Le stime che ADR-013 aveva alzato, cioè cinque connettori SATA invece di quattro, il picco con tre dischi in rotazione e la spesa annua di circa centodieci euro, tornano ai valori con due dischi o con nessuno, secondo la strada scelta. I documenti pubblici della cartella NAS e la guida privata vanno riallineati: finché non lo sono, descrivono un pool che non verrà costruito.

## ADR-015, il NAS parte senza dischi meccanici: i due NVMe in specchio sono il pool dati e applicazioni

Data: 07/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. Con ADR-014 il pool dati è rimasto senza dischi, e nel magazzino non ce ne sono altri: le quattro macchine del consolidamento portano al NAS due SSD SATA e due NVMe da 1 TB, nessun disco meccanico. ADR-014 lasciava tre strade: acquistare due dischi CMR in specchio, partire con i soli NVMe, oppure dividere i due NVMe fra applicazioni e dati senza ridondanza.

Alternative considerate. L'acquisto di due dischi CMR da uso continuo in specchio, che resta la forma bersaglio descritta nell'analisi: rimandato, non scartato, perché l'utente non ha dischi da mettere e la macchina può partire senza. La divisione dei due NVMe in due pool da un disco ciascuno: scartata, perché toglie la ridondanza a entrambi per separare due carichi che sugli stessi due dischi i dataset separano già.

Decisione. Il NAS parte con l'insieme di avvio in specchio sui due SSD SATA e con un solo pool in specchio sui due NVMe, il P2 nell'alloggiamento M.2 della scheda e il P3 sull'adattatore da PCIe a M.2, che ospita dati e applicazioni separati per dataset. Se l'adattatore non è arrivato al momento della creazione del pool, il pool nasce sul solo P2 senza ridondanza dei dati, lo si dichiara a chi ci scrive sopra, e il P3 si aggancia come seconda metà dello specchio a pool vivo quando l'adattatore arriva. Due dischi CMR in specchio restano un'aggiunta futura come secondo pool, senza reinstallare: i dataset di massa vi si spostano con invio e ricezione ZFS e gli NVMe restano alle applicazioni.

Conseguenze. La capacità utile è di circa 1 TB, da pianificare attorno agli 800 GB per la regola dell'ottanta per cento. I connettori SATA di alimentazione necessari scendono a due, quelli dei due SSD, e il picco all'accensione non ha più motori da avviare: stimato sotto i 120 W, non misurato. Il consumo di riferimento torna alla riga senza dischi meccanici della scheda 05, stima centrale 48 W alla presa, e con la finestra di ADR-011 la spesa annua stimata scende da circa 95 euro (60 W) a circa 76, con lo stesso costo marginale di 0,256 euro per kilowattora; il perimetro del calcolo è dichiarato nella scheda. Il Passo 4.4 di qualificazione dei dischi del QNAP decade, la sezione del pool e i Passi 7.x della guida privata sono riscritti, la scheda 07 diventa storica. La scorta con la sola rete Intel torna senza disco. L'uso degli NVMe per i dati resta lo spreco di velocità che l'analisi descrive quando lo si sceglie: qui è accettato perché è l'unica forma possibile con i pezzi disponibili, ed è reversibile.

## ADR-016, l'alimentatore del NAS resta quello della base, con quattro controlli di accettazione

Data: 07/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. ADR-012 chiedeva di scegliere fra gli alimentatori disponibili, preferendo il più piccolo. Le etichette lette il 07/10/2026 danno quattro unità fra 500 e 600 W, nessuna con certificazione stampata: tutte circa dieci volte sopra il fabbisogno del NAS senza dischi meccanici, quindi la potenza non le distingue in modo utile. Le distinguono qualità ed età: la base monta un'unità modulare di marca di fascia alta, prodotta con buona probabilità nel 2006 secondo il seriale; la prima macchina di scorta ne monta una economica di circa il 2022.

Alternative considerate. Spostare nella base l'unità più recente e mettere l'altra nella macchina di scorta: scartata dall'utente per il lavoro che richiede, a fronte di un rischio che si può verificare invece di supporre. L'unità da 500 W, la più piccola: scartata perché di marca generica economica, cioè il componente che più probabilmente cede in una macchina che custodisce dati.

Decisione. Resta l'alimentatore già montato nella base, a quattro condizioni di accettazione: ispezione visiva senza condensatori gonfi, macchie o odore, eseguita dall'utente il 07/10/2026 con esito positivo; ventola senza rumori al primo avvio; tensione a +12 V fra 11,4 e 12,6 V letta dal firmware; test della memoria di una notte senza errori né riavvii. Se una condizione fallisce si passa all'unità più recente, che resta montata nella macchina di scorta e si scambia in mezz'ora.

Conseguenze. Nessuno spostamento di alimentatori. L'età resta un rischio dichiarato e non nascosto: l'invecchiamento dei condensatori dipende dalle ore di funzionamento e dal calore, che per questa unità non sono noti. Un guasto, su questa architettura, spegne la macchina senza perdita di dati, grazie al file system transazionale e ai dischi in specchio.


## ADR-017, switch con PoE integrato e due access point

Data: 07/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. La scelta dello switch dipendeva dal numero di access point: uno solo rendeva sensato lo XMG1915-10E con un iniettore PoE a 2,5 GbE, due o tre rendevano più ordinato lo XMG1915-10EP. Il rilievo fisico della casa non è ancora stato fatto, ma l'utente ha fissato il fabbisogno: uno switch PoE e due access point.

Decisione. Lo switch è lo Zyxel XMG1915-10EP, otto porte 2,5 GbE PoE++ con budget di 130 W e due SFP+. Gli access point sono due, entrambi alimentati dallo switch e collegati in trunk; il terzo AP non è previsto e la porta 4 che gli era riservata passa a un client cablato. Il modello degli AP resta aperto fra NWA130BE, che porta 802.1X/RADIUS e SNMP, e NWA50BE Pro, più economico. Con due NWA130BE l'assorbimento di targa è 48 W, ampiamente dentro il budget.

Conseguenze. L'iniettore PoE esce dalla lista degli acquisti. La posizione dei due AP, e quindi la lunghezza e il percorso dei cavi, resta legata al rilievo della casa. Spenta la radio del Seven dopo il collaudo dei due AP, tutto il wireless di casa passa da OPNsense: è la differenza dichiarata rispetto al modello di Autore-LinkedIn-B, che tiene la casa sul modem.

## ADR-018, AP cablati ai piani centrali, PS5 sul Seven, niente FRITZ!Box

Data: 07/10/2026. Stato: accettata. Decisioni dell'utente.

Contesto. Dopo ADR-017 restavano da fissare la collocazione fisica degli AP, il posto dei dispositivi che non hanno bisogno del perimetro e l'eventuale acquisto di un router di terze parti. La casa si sviluppa su quattro piani, con Seven e switch al piano più alto.

Decisione. I due AP stanno al terzo e al secondo piano, collegati ciascuno con un cavo già posato a una porta dello switch, da cui prendono l'alimentazione PoE; il requisito di mesh si realizza come roaming fra due AP cablati, non come collegamento radio fra AP. La PS5 si collega a una porta LAN da 1 GbE del Seven, fuori dal perimetro, con un NAT solo. Non si acquista un FRITZ!Box. Il NAS resta nella VLAN 30 a 1 GbE, con una scheda da 2,5 GbE come aggiunta facoltativa futura. La Wi-Fi del Seven può restare accesa come rete esterna dichiarata; la decisione definitiva è rimandata.

Alternative considerate. Mesh radio con un solo AP cablato: inutile, i cavi ci sono. PS5 sullo switch nella VLAN IoT con UPnP o NAT statico su OPNsense: scartata dall'utente, perché la console non naviga, non le serve il perimetro e occuperebbe una porta dello switch. FRITZ!Box dietro o al posto del Seven: terza traduzione nel primo caso, configurazione libera della linea non validata nel secondo.

Conseguenze. La porta 4 dello switch va a un client cablato. La copertura del piano terra dall'AP del secondo piano va misurata. Sul Seven, per la PS5, si preferiscono inoltri statici verso l'indirizzo della console a UPnP, che aprirebbe porte a ogni dispositivo del Seven. Il ragionamento didattico è in `docs/03-spunti-di-sviluppo/23-studio-home-lab/07-doppio-nat-dietro-modem-in-comodato.md`.

## ADR-019, `docs/` unica fonte: eliminati i testi dell'autore già ingeriti

Data: 07/10/2026. Stato: accettata. Decisione dell'utente, eseguita dopo verifica.

Contesto. ADR-010 aveva tolto al documento Word il ruolo di fonte di rigenerazione ma lo aveva tenuto come archivio in `_notes/sorgenti/`, insieme agli appunti e ai collegamenti da cui erano nati alcuni documenti. L'utente ha chiesto una sola fonte di verità: ingerire tutto nel punto giusto e poi cancellare i testi scritti da lui, conservando immagini e materiale di contesto.

Decisione. Verificato il contenuto del Word contro `docs/` per paragrafi, note a piè di pagina, immagini e collegamenti, e corretta la lacuna trovata, cioè le 53 note mai convertite, sono stati spostati nel Cestino di Windows il documento Word, `privacy pack.txt`, `Diagram/Notes.txt`, i due file `.url` e `quickprint.docx`. Restano in `_notes/sorgenti/` le 31 fotografie originali, lo schema PNG del monitoraggio e il whitepaper OPNsense. L'output DxDiag, tenuto in un primo momento perché non era testo dell'utente, è stato spostato nel Cestino lo stesso giorno su sua indicazione; la parte utile era già nel censimento.

Conseguenze. `docs/` è l'unica fonte di quel contenuto, e un errore lì non si corregge più risalendo al Word. La ricostruzione della mappa di anonimizzazione resta possibile da `tools/redactions.json`, che non dipendeva dal Word. Il Cestino è l'ultima via di recupero finché non viene svuotato. Il metodo e i numeri della verifica sono in `docs/fonti-e-materiali.md`.

## ADR-020, i documenti dell'autore si riscrivono al loro posto, con verifica di copertura

Data: 07/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. La trasformazione della documentazione dell'autore in documentazione tecnica di progetto poteva produrre un documento nuovo accanto all'originale, come è stato fatto per il Seven, oppure riscrivere l'originale. Con ADR-019 l'utente ha chiesto una sola fonte di verità.

Decisione. Ogni documento dell'autore si riscrive al suo posto come documento tecnico. Dopo ogni riscrittura si verifica con il confronto paragrafo per paragrafo che ogni contenuto dell'autore sia ancora presente, oppure tolto con una ragione scritta nel work-log. Il documento sul Seven scritto come file separato si riassorbe nel censimento delle voci di menu. L'utente chiede che tutto sia tracciato: ogni riscrittura passa da work-log, pendenze, fonti e snapshot nello stesso giro.

Conseguenze. Nessun documento tecnico duplica un originale. La copertura diventa una misura dichiarata per ogni area, con il suo perimetro.

## ADR-021, scheda dispositivo a campi fissi e raccolta in sola lettura

Data: 07/10/2026. Stato: accettata. Decisione dell'utente.

Decisione. Ogni dispositivo della rete ha una scheda con gli stessi campi: identità (codice segnaposto, categoria, proprietario per ruolo), sistema (sistema operativo, versione, supporto), rete cablata (chip, velocità massima), Wi-Fi (standard, bande, WPA3, 802.1X), collocazione (cablato o Wi-Fi, piano, porta o SSID, VLAN) ed esposizione (servizi offerti, inoltri, sensibilità dei dati). I dati si raccolgono con uno script PowerShell di sola lettura su Windows, con `ip`, `ethtool` e `lshw` su Linux, e a mano dalle schermate di impostazione per telefoni, televisori e console. I dati grezzi stanno in `_notes/`; nel repository va la sola scheda anonimizzata. Si parte dal censimento esistente in `docs/05-analisi-del-caso/`.

## ADR-022, il template è l'autorità: adozione dei pacchetti con il gate, aggiornamento con l'allineamento

Data: 07/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. Sedici riferimenti di regole e skill puntavano a strumenti `tools/...` che il progetto non aveva istanziato, quindi i presidi di prosa, tipografia, tabelle, ripresa e schede non giravano.

Decisione. Il template è l'autorità e il progetto ne eredita le funzionalità; non si propongono modifiche al template per adattarlo al progetto. Si adottano tutti gli strumenti del template utili a questo progetto, compresi quelli di prosa e tipografia, istanziandoli dai pacchetti secondo i loro README; da lì in poi li aggiorna `allinea-dal-template.py`. Restano fuori gli strumenti che servono solo al template o a funzioni che il progetto non usa.

Conseguenze. Il 07/10/2026 l'allineamento ha aggiornato nove file e ne ha aggiunto uno, senza conflitti. Il guard-rail di anonimizzazione del progetto, in `scripts/`, non è sostituibile alla cieca: legge chiavi del file dei pattern (seriali, ubicazione, organizzazioni private, importi ammessi, telefoni reali) che la versione del template non conosce, mentre gli manca `--autotest`, che `chiudi` ora richiede. Il 08/10/2026, su scelta dell'utente, la riconciliazione è fatta: `tools/Test-Anonymization.py` è la versione del template con sei estensioni del progetto marcate nel codice, registrata come risolta in `.claude/allineamento-risolti.json`, e la copia in `scripts/` è tolta.

## ADR-023, lo switch è lo XMG1915-10EP anche al confronto dei prezzi

Data: 08/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. ADR-017 aveva scelto lo XMG1915-10EP. L'utente ha chiesto di riaprire la scelta con un solo criterio: spendere il meno possibile lasciando invariato il progetto, cioè otto porte 2,5 GbE gestite con VLAN, alimentazione PoE per due AP e uplink verso il firewall.

Alternative considerate, con i prezzi raccolti l'8/10/2026 (S59-S63), indicativi e non preventivi. XMG1915-10E senza PoE con due iniettori 2,5 GbE: circa 251-307 euro più 2 x 28-31 euro, quindi circa 310-370 euro, con due alimentatori in più. TP-Link SG2210XMP-M2: circa 303-353 euro. Switch di marca generica 8 x 2,5 GbE PoE+ gestito, tipo Sodola: circa 170-200 euro, cioè l'unico risparmio reale, scartato perché firmware e aggiornamenti hanno provenienza poco documentata su un apparato che trasporta tutte le VLAN di un laboratorio di sicurezza.

Decisione. Zyxel XMG1915-10EP, da comprare al prezzo più basso disponibile, circa 291 euro alla ricerca dell'8/10/2026.

Conseguenze. Il risparmio sugli acquisti di rete, se serve, si cerca nel modello degli access point, che è ancora aperto.

## ADR-024, due NWA130BE: la soluzione più completa al costo minore

Data: 08/10/2026. Stato: accettata. Criterio dell'utente, scelta conseguente.

Contesto. Il modello degli AP era aperto fra NWA50BE Pro, NWA90BE Pro, NWA130BE e una combinazione. L'utente ha dato il criterio: la soluzione più completa possibile al costo minore. Completa, per questo progetto, significa tre bande in contemporanea, autenticazione 802.1X/RADIUS e SNMP su entrambi gli AP, perché una rete aziendale di prova che esistesse su un solo piano non avrebbe roaming e non sarebbe completa.

Alternative considerate, con i prezzi raccolti il 22/09 e l'8/10/2026 (S24, S25, S64, S68-S70), indicativi. Due NWA50BE Pro, circa 205 euro: non hanno 802.1X né SNMP, e trasmettono su 2,4 GHz più una sola fra 5 e 6 GHz. Due NWA90BE Pro, circa 270-390 euro: 802.1X sì, SNMP no, due radio. Un NWA130BE e un NWA50BE Pro, circa 300 euro: completo su un piano solo. Ubiquiti U7 Pro, circa 220 euro IVA inclusa: richiede il controller UniFi, la stessa dipendenza per cui lo switch Ubiquiti era stato escluso. TP-Link EAP772: prezzo italiano non trovato e SNMP in modalità autonoma non verificato.

Decisione. Due Zyxel NWA130BE, da comprare al prezzo più basso disponibile: 188,62 euro il 22/09 e 213,99 euro l'8/10/2026 presso un rivenditore italiano, cioè circa 380-430 euro in tutto.

Conseguenze. Spesa di rete indicativa con lo switch (ADR-023): circa 670-720 euro, esclusi cavi e posa, già fatta. L'assorbimento di targa dei due AP è 48 W, dentro i 130 W dello switch. Lo stesso costruttore per switch e AP permette la gestione unificata Nebula, che resta facoltativa. Il prezzo del NWA130BE oscilla di decine di euro fra settimane: conviene controllarlo al momento dell'ordine.

## ADR-025, amministrazione solo da tre ingressi, verso indirizzi della VLAN 99

Data: 08/10/2026. Stato: accettata. Decisione dell'utente.

Decisione. Firewall, switch, access point e NAS si amministrano soltanto dalla workstation designata della VLAN 10 (alias ADMIN), dalla porta di recupero della VLAN 99 e dal tunnel WireGuard, la cui rete è `192.168.98.0/24`. Le interfacce di amministrazione ascoltano solo su indirizzi della VLAN 99; il NAS ha a questo scopo un secondo indirizzo nella VLAN 99. Si aggiungono utente amministratore personale, TOTP sull'interfaccia web del firewall, SSH solo con chiavi, HSTS, credenziali di fabbrica cambiate, registro dei blocchi. Il dettaglio, con l'ordine di attivazione per non chiudersi fuori e il collaudo, è in `docs/03-spunti-di-sviluppo/23-studio-home-lab/09-accesso-amministrativo.md`.

Conseguenze. Il punto debole dichiarato è l'identità della workstation, riconosciuta dall'indirizzo: è coperta dalla seconda barriera e, se servisse, da 802.1X sulla porta dello switch. Il laboratorio non ha uscita predefinita verso Internet e si apre con due regole preparate e disattivate, attivate a tempo con una pianificazione, come descritto in `08-regole-fra-le-zone.md`; anche questo è approvato dall'utente.

## ADR-026, il NAS resta su TrueNAS SCALE

Data: 08/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. L'utente ha chiesto di valutare OpenMediaVault. La valutazione, in `docs/03-spunti-di-sviluppo/02-storage-di-rete-nas/08-valutazione-openmediavault.md`, ha mostrato che OpenMediaVault porta ZFS solo con un plugin legato al kernel e non prevede l'avvio in specchio dall'installatore.

Decisione. Resta TrueNAS SCALE, con l'avvio in specchio sui due SSD SATA e il pool ZFS in specchio sui due NVMe (ADR-015). L'analisi dell'hardware vecchio continua con le foto dell'interno di altri due PC, per riallocare le risorse se serve.

## ADR-027, eliminati i contenuti sugli strumenti di monitoraggio scartati

Data: 08/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. Il piano unificato ha verificato che dello schema di monitoraggio della prima stesura MozDef è archiviato, OSSIM e Apache Metron sono ritirati, Sagan è fermo, Snort non è integrato in OPNsense ed ELK separato duplica l'indicizzatore di Wazuh. L'utente ha chiesto di cancellare dal progetto ciò che riguarda questi componenti.

Decisione. Tolte le sezioni dello studio SIEM su OSSIM, ELK con Elasticsearch, Apache Metron, MozDef, Sagan e Snort; tolta l'immagine dello schema dall'albero e lo schema PNG dal materiale privato, nel Cestino; tolta dalla scheda del monitoraggio la trascrizione dello schema. Restano, perché sono il registro della scelta e non contenuto sugli strumenti, le righe del piano unificato e delle decisioni che dicono perché ciascun componente è scartato, con le fonti. Resta la sezione su Splunk Free, non valutata come scarto e marcata come non open source.

Conseguenze. È un'eccezione dichiarata ad ADR-020: contenuto dell'autore tolto per decisione dell'autore, con la ragione scritta. La storia git conserva il testo eliminato.

## ADR-028, il flusso di monitoraggio adottato: Wazuh con Suricata in OPNsense

Data: 08/10/2026. Stato: accettata. Decisione dell'utente.

Decisione. Wazuh, con server, indicizzatore e dashboard sulla stessa macchina virtuale del server Proxmox, è il centro del monitoraggio. Suricata, integrato in OPNsense, rileva sul traffico, prima in sola rilevazione. Il plugin os-wazuh-agent porta a Wazuh i log del firewall e gli allarmi di Suricata; switch, AP e NAS mandano syslog; i PC hanno l'agente. La dashboard ascolta nella VLAN 99. La risposta attiva resta spenta all'inizio. Il dettaglio tecnico, con porte, regole, ripiego e ordine di messa in opera, è in `docs/03-spunti-di-sviluppo/23-studio-home-lab/11-monitoraggio-wazuh-suricata.md`.

Conseguenze. Snort è sostituito da Suricata. La pendenza sull'integrazione fra Suricata e Wazuh è chiusa dal plugin, il cui supporto limitato è il punto fragile, con un ripiego via syslog.

## ADR-029, si resta sul XMG1915-10EP; porte in più con moduli SFP, solo se servono

Data: 09/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. Con il nodo di laboratorio proposto il 09/10/2026 le otto porte in rame del 10EP risultano tutte assegnate. L'utente ha chiesto quanto costi in più il modello a 16 porte.

Alternative considerate. XMG1915-18EP, circa 474-750 euro secondo il venditore (S99), cioè circa 180-460 euro più del 10EP di ADR-023, con le stesse otto porte PoE e otto porte senza PoE. Moduli SFP in rame nelle due gabbie SFP+ del 10EP, pochi euro ciascuno, compatibilità e velocità da verificare sulla documentazione Zyxel.

Decisione. Resta lo XMG1915-10EP (ADR-023). Se servono prese cablate in più, per primo il nodo di laboratorio, si aggiungono moduli SFP in rame nelle gabbie SFP+.

Conseguenze. Prima dell'acquisto dei moduli si verifica la compatibilità con lo switch. Il modello a 16 porte si riconsidera solo se i dispositivi cablati superano le dieci prese, per esempio con telecamere cablate in PoE, oggi non previste. La postazione da cui l'utente lavora al progetto non fa parte della rete di casa e non conta fra le prese.

## ADR-030, il server Proxmox è `linux-desktop-A`

Data: 09/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. Il piano unificato dell'8/10/2026 proponeva `linux-desktop-A` come host di servizio sempre acceso, con la riserva che le foto dei due PC in più potessero cambiare il quadro. Le foto del 09/10/2026 hanno aperto una seconda candidata reale: la ASUS Z97-P di PC-03 portata a 32 GB con i due kit DDR3 di PC-03 e di `linux-desktop-B`, cioè il doppio della memoria a costo zero.

Alternative considerate, con i dati del 09/10/2026. `linux-desktop-A`, ASRock H270M Pro4 con i7-7700: CPU Mark 8.640 e single thread 2.441 contro 7.257 e 2.226 dell'i7-4790, cioè circa il 19% in più; TDP 65 W contro 84 W (S100); rete Intel I219-V, la famiglia che gli ipervisori open source trattano meglio; 16 GB DDR4 oggi, fino a 64 GB comprando moduli (S98). Z97-P a 32 GB: 32 GB oggi e 32 GB per sempre, perché è il tetto della scheda e la DDR3 non si compra più volentieri; rete Realtek; piattaforma Haswell del 2014. Entrambe hanno VT-x, EPT e VT-d (S101), quindi la virtualizzazione non discrimina.

Decisione. Il server Proxmox è `linux-desktop-A`. La Z97-P di PC-03 a 32 GB diventa il nodo di laboratorio e il banco di analisi dei campioni, acceso a richiesta.

Ratio. I criteri sono stati pesati per il modo d'uso e non in astratto. Una macchina sempre accesa paga il consumo ogni ora dell'anno e deve reggere il monitoraggio senza sorprese di driver: lì contano consumo, rete e processore, e su tutti e tre vince `linux-desktop-A`. Il solo vantaggio della Z97-P, la memoria, è l'unico recuperabile con una spesa, perché la H270M Pro4 sale a 64 GB mentre gli svantaggi della Z97-P non si tolgono con nessun acquisto. Il carico che chiede memoria, cioè il laboratorio e la sandbox di analisi, è anche quello che non sta acceso di continuo: assegnarlo alla macchina con 32 GB e consumo alto mette ciascun vincolo dove costa meno. Ne segue anche una separazione utile per la sicurezza, perché il banco su cui si eseguono campioni sospetti è una macchina fisica diversa da quella che ospita il sistema di monitoraggio.

Conseguenze. I due SSD SATA recuperati dai due PC vanno in specchio su `linux-desktop-A`, se superano la verifica SMART e se l'alloggiamento M.2 della H270M Pro4 accetta un disco SATA; altrimenti si compra un SSD. Il conto della memoria del piano unificato resta quello di 16 GB, cioè circa 4 GB per il laboratorio sull'host di servizio, e questa è la ragione per cui il nodo di laboratorio separato non è un lusso ma la contropartita della scelta. Il consumo delle due macchine non è misurato: si misura con una presa wattmetrica quando sono assemblate, e il numero va scritto nel documento sui consumi.

## ADR-031, PC-02 si svuota e si smaltisce

Data: 09/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. La sezione sullo smontaggio del piano unificato lasciava due strade coerenti per PC-02: tenerlo intero come scorta, oppure prelevare i pezzi utili e smaltire scheda, processore e case insieme. L'utente ha scelto la seconda, chiedendo di aggiornare il da farsi di conseguenza.

Decisione. Da PC-02 si prelevano i due dischi, l'alimentatore Tecnoware FAL550FS12, le slitte e gli adattatori dei dischi, i cavi dati SATA, l'unità ottica, la minuteria e la scheda grafica dedicata; i due moduli Kingston si conservano in una busta etichettata. Scheda madre di serie P55, processore LGA1156 e case vanno al conferimento dei rifiuti elettronici. PC-02 esce dal parco macchine e dal magazzino delle scorte.

Ratio. La piattaforma LGA1156 è del 2010, non è candidata a nessun ruolo del progetto, e una scheda madre senza case non si rimette in servizio senza ricomprare proprio il pezzo che si butterebbe; tenere la scheda e smaltire il case sarebbe la combinazione che conserva la parte priva di valore. I moduli Kingston fanno eccezione alla logica dello smaltimento perché non occupano spazio e perché restano l'unico ricambio di memoria del nodo di laboratorio, a capacità ridotta, se un modulo Corsair si guastasse. Il processore segue la scheda perché il suo socket non esiste su nessun'altra macchina di casa.

Conseguenze. Il magazzino perde una scheda madre e un processore e guadagna due dischi, un alimentatore con la targa nota e la minuteria. Le scorte tornano a essere tre, cioè `PC-DESKTOP-B` per il NAS, `linux-desktop-B` per il nodo di laboratorio e i pezzi sciolti. La scheda grafica va guardata prima del conferimento, perché il suo modello non si legge nelle foto ed è l'unico pezzo di PC-02 che potrebbe servire al nodo di laboratorio. Nessun dato lascia la casa, perché i tre dischi restano e vengono riscritti dall'installazione; scheda e case non contengono dati.

## ADR-032, la memoria DDR4 si ridistribuisce: NAS a 16 GB, server Proxmox a 24 GB

Data: 12/10/2026. Stato: accettata. Decisione dell'utente.

Contesto. I 32 GB del NAS vengono dall'analisi del 01/09/2026, quando il NAS doveva tenere un pool di dischi meccanici da più terabyte e anche applicazioni e macchine virtuali. Dopo ADR-015 il pool è di 1 TB su due NVMe, e dopo ADR-030 applicazioni e servizi stanno sul server Proxmox `linux-desktop-A`, che ha 16 GB in quattro moduli da 4 GB e, secondo il piano unificato, lascia al laboratorio circa 4 GB. Le schede del NAS e del server sono entrambe di serie 100 e 200 con DDR4, quindi i moduli si scambiano. La guida hardware di TrueNAS (S102) chiede almeno 8 GB fino a otto dischi e memoria in più solo per deduplicazione, L2ARC, applicazioni e macchine virtuali, nessuna delle quali è prevista sul NAS. L'utente ha chiesto di accelerare l'assemblaggio e di verificare che la configurazione fosse la migliore con i pezzi disponibili. Il dubbio sulla DDR3 di PC-02 riguardava un'altra idea, quella dell'8/10/2026 di prendere memoria per il server da PC-02 o PC-03, già esclusa dalle foto: qui si spostano soltanto moduli DDR4.

Alternative considerate. Piano invariato, NAS a 32 GB e server a 16 GB: lascia la memoria dove non serve. Scambio completo, i quattro moduli da 8 GB nel server e i quattro da 4 GB nel NAS: server a 32 GB, ma un passo di montaggio in più sul NAS e nessun modulo DDR4 di scorta. Una macchina sola per NAS e Proxmox su `linux-desktop-A`, che ha due alloggiamenti M.2 e rete Intel: risparmia adattatore e scheda Intel e una macchina accesa, ma mette le copie delle macchine virtuali sulla macchina che le esegue e rovescia ADR-026 e ADR-030.

Decisione. Il NAS tiene i suoi due moduli da 8 GB già montati, cioè 16 GB, e il Passo 2.2 della guida si salta. I due moduli da 8 GB prelevati da `PC-DESKTOP-B` vanno nel server insieme a due dei suoi quattro moduli da 4 GB, cioè 24 GB, con un modulo da 8 e uno da 4 per canale; i due moduli da 4 GB avanzati diventano scorta DDR4. Lo scambio si fa al passo 8 della sequenza del da farsi al banco, quando il server è già aperto per i dischi.

Conseguenze. Al laboratorio sul server restano circa 12 GB invece di circa 4. Il test della memoria del NAS dura circa la metà, e quello del server diventa necessario come per il NAS, perché i moduli arrivano da macchine diverse. Il server fa girare i moduli alla frequenza comune, da leggere nel firmware. La scorta gemella del NAS resta senza memoria, come già era. Le schede pubbliche della cartella NAS, l'inventario delle scorte e il piano unificato sono riallineati nello stesso giorno.

## ADR-033, i due NVMe vanno al server Proxmox; il NAS si fa con gli SSD SATA

Data: 12/10/2026. Stato: accettata. Proposta dell'agente su richiesta esplicita dell'utente di scegliere al suo posto, accettata.

Contesto. ADR-015 aveva messo i due NVMe da 1 TB nel NAS perché erano l'unica forma possibile con i pezzi disponibili, e la stessa analisi del NAS dichiarava lo spreco: su rete a 1 Gbit un SSD SATA basta, e gli NVMe rendono sui carichi a scrittura casuale di applicazioni e macchine virtuali. ADR-030, tre giorni dopo, ha creato il server Proxmox, che porta proprio quei carichi, a cominciare dall'indicizzatore di Wazuh, e ha lasciato il suo disco appeso a due condizioni: lo SMART di due SSD recuperati e il supporto SATA dell'M.2, con il V300 debole per le scritture continue. La H270M Pro4 del server ha due alloggiamenti M.2 NVMe x4 (S103). Il NAS, con gli NVMe, doveva aspettare l'adattatore e partire senza specchio dei dati.

Alternative considerate. NVMe al NAS come in ADR-015: 1 TB sul NAS, adattatore da comprare, server su due SSD SATA da circa 240 GB con il V300 sotto Wazuh. Scelta dell'utente in base al volume dei dati: l'utente ha chiesto di decidere al suo posto.

Decisione. Il server monta P2 e P3 nei suoi due alloggiamenti M.2, in specchio ZFS per sistema e macchine virtuali. Il NAS monta il Kingston V300 come disco di avvio singolo e i due SSD SATA SanDisk e WD Blue in specchio come pool dei dati. Il Samsung 850 EVO resta nel nodo di laboratorio, dove si trova. L'adattatore da PCIe a M.2 non si compra. L'allocazione completa, con la ragione di ogni pezzo, è in `docs/03-spunti-di-sviluppo/23-studio-home-lab/12-allocazione-dell-hardware.md`, che diventa la fonte canonica.

Ratio. Ogni disco va dove il suo punto forte conta: gli NVMe sulla macchina sempre accesa che scrive di continuo, gli SSD SATA sani in specchio sui dati del NAS, il disco più debole sull'avvio del NAS, dove un guasto non tocca i dati e si ripara con una reinstallazione. Il NAS si monta subito e completo, con i dati in specchio dal primo giorno, invece di partire su un disco solo in attesa di un pezzo.

Conseguenze. Superati in parte ADR-015, per la forma del pool del NAS; ADR-026, per l'avvio in specchio, che diventa avvio singolo con esportazione della configurazione; ADR-030, per i dischi del server. Il NAS parte con circa 223 GB utili, circa 180 pianificabili: bastano per documenti e copie delle macchine virtuali, non per un archivio multimediale, e i due dischi meccanici CMR restano l'aggiunta futura come secondo pool. Il problema delle slitte rotte di PC-02 si sposta dal server al NAS e riguarda il solo V300. L'ordine dei gesti al banco è riscritto nel documento canonico e mette per prime le due macchine che non richiedono pasta termica.

## ADR-034, il modello linguistico locale va sul nodo di laboratorio, sul solo processore

Data: 13/10/2026. Stato: accettata. Proposta dell'agente, confermata dall'utente con le parole «Ok, segnatelo. Corretto».

Contesto. Fino al 12/10/2026 il piano trattava il modello linguistico locale come un'idea fuori dalla roadmap che chiedeva una macchina dedicata con GPU. L'utente ha segnalato colibri, un motore che esegue modelli *mixture of experts* sul solo processore, tenendo in memoria la parte sempre usata e leggendo dal disco il resto (S104), e ha chiesto se i 16 o 32 GB componibili in casa bastino e dove metterlo.

Alternative considerate. Il server Proxmox, che ha il processore più veloce e i dischi NVMe ma dopo Wazuh e Proxmox lascia circa 12 GB, sotto i 20 che il modello consigliato chiede per girare dalla memoria, e che ospita il monitoraggio. Il NAS, a 16 GB e senza applicazioni per ADR-032. Le due scorte, che non hanno memoria. La postazione di lavoro dell'utente, che ha più risorse di tutte ma non fa parte della rete di casa. Una macchina dedicata con GPU, da comprare.

Decisione. colibri va sul nodo di laboratorio, la Z97-P di PC-03 a 32 GB DDR3, nella VLAN 60, acceso solo quando serve, sul solo processore, con Qwen3.6-35B-A3B come modello di partenza. Si alterna all'analisi dei campioni, non convive con essa. Si tiene solo se la misura descritta nello studio supera la soglia fissata in anticipo: almeno 2 token al secondo in decodifica e meno di tre minuti di attesa su un prompt di prova. Un'espansione con una GPU sarà oggetto di uno studio a parte, deciso dall'utente nello stesso giorno, senza data.

Ratio. È l'unica macchina di casa con 32 GB, la soglia a cui i modelli medi girano dalla memoria; è accesa a richiesta, quindi un carico che occupa tutti i core non pesa sul server che sorveglia la rete, lo stesso principio di ADR-030; la VLAN 60 è senza uscita salvo aperture a tempo (ADR-025), quindi i dati che il modello legge non lasciano la casa; e non costa nulla, perché il nodo si assembla comunque.

Conseguenze. La roadmap non cambia ordine: la misura è un pomeriggio facoltativo, il passo 12 dell'allocazione, dopo il passo 10. Il processore del nodo deve avere AVX2, da controllare con il primo comando della procedura; se non lo ha, si monta l'i7-4790 di `linux-desktop-B`. L'interfaccia si espone solo con la chiave impostata e solo verso la postazione di amministrazione. Studio, glossario, procedura e domande dello studio futuro sulla GPU sono in `docs/03-spunti-di-sviluppo/23-studio-home-lab/13-modello-linguistico-locale-su-cpu.md`.

## ADR-035, il Tecnoware di PC-02 resta alimentatore di scorta

Data: 15/10/2026. Stato: accettata. Decisione dell'utente, con le parole «tanto farà l'alimentatore di backup non complicarti la vita».

Contesto. Il passo 9 dell'allocazione prevedeva di scegliere per il nodo di laboratorio l'alimentatore migliore fra l'Atlantis di PC-03 e il Tecnoware FAL550FS12 da 550 W di PC-02, che il 15/10/2026 è uscito dalla macchina con i suoi cavi fissi.

Decisione. Il Tecnoware non entra in nessuna macchina: resta in magazzino come alimentatore di scorta. Il nodo di laboratorio tiene il proprio Atlantis, e non si contano i connettori del Tecnoware.

Ratio. Un alimentatore di scorta serve il giorno di un guasto, e quel giorno si guarda che cosa deve alimentare; contarne oggi i connettori è lavoro che non cambia nessuna scelta.

Conseguenze. Il passo 9 dell'allocazione non confronta più i due alimentatori. Resta utile leggere la targa dell'Atlantis, perché è l'alimentatore che il nodo di laboratorio userà davvero.

## ADR-036, Netdata è il raccoglitore di metriche

Data: 15/10/2026. Stato: accettata. Decisione dell'utente, con le parole «Netdata va bene, su una macchina linux».

Contesto. La riga delle metriche di switch, access point e host era l'unica voce di monitoraggio non decisa dal piano unificato dell'8/10/2026. Lo studio del 15/10/2026 ha proposto Netdata con la forma descritta in `docs/03-spunti-di-sviluppo/23-studio-home-lab/14-metriche-con-netdata.md`.

Decisione. Netdata è il raccoglitore di metriche: parent sul server Proxmox, che è una macchina Linux, nella VLAN 30; agenti sugli host; switch, access point e firewall letti via SNMP dal parent; dashboard raggiungibile dalla sola VLAN 99; uscita verso il servizio del produttore negata.

Ratio. Copre la sola voce pendente senza servizi esterni né abbonamenti, e l'utente ne ha già provato a mano l'installazione su una macchina Linux di un altro progetto, nella configurazione che lo studio raccomanda: pacchetto statico verificato, dashboard sul solo indirizzo locale, nessun collegamento al servizio del produttore.

Conseguenze. La messa in opera viene dopo Proxmox e Wazuh. Restano le quattro verifiche a cose accese del registro delle pendenze: plugin di OPNsense o SNMP, profili SNMP dello switch e degli access point, memoria e disco reali del parent dopo una settimana, sovrapposizione degli allarmi con Wazuh.

## ADR-037, strumenti scelti per bisogno e Cloudflare come esperimento applicativo facoltativo

Data: 23/10/2026. Stato: accettata. L'utente approva le raccomandazioni dello studio con le parole «Approvo tutto e le tue raccomandazioni».

Contesto. La valutazione Cloudflare Zero Trust Free ha distinto protezione della rete locale, DNS, collegamento remoto, accesso per identità a un'applicazione e monitoraggio. Il progetto ha già ADR-007 sul DNS locale, ADR-025 sull'amministrazione e ADR-032 sul NAS senza applicazioni. Nessun servizio Cloudflare è stato configurato.

Decisione. Si mantengono OPNsense e VLAN per la separazione, AdGuard Home davanti a Unbound ricorsivo per il DNS, WireGuard su OPNsense per accesso amministrativo e file del NAS con le regole previste. Tailscale e NetBird restano alternative studiate, non strumenti da installare insieme. Cloudflare Access e Tunnel rimangono un possibile esperimento successivo per una singola applicazione web non critica e isolata, senza interfacce amministrative, nuove rotte generali o cambio del DNS della casa.

Ratio. Il punto che decide l'accesso deve corrispondere al bisogno: percorso cifrato, regola di rete, identità applicativa, permesso del file e osservazione di un evento sono controlli distinti. Il piano gratuito rende una prova accessibile ma non sostituisce la segmentazione e introduce dipendenze da valutare. Le fonti e i limiti datati sono nello studio 15, S178-S185; la matrice tecnica corrente è il documento 16 dello studio home lab.

Conseguenze. Nessuna installazione, account o modifica di rete deriva dalla sola approvazione. Un eventuale Gateway come resolver domestico o Access davanti alla gestione richiederebbe rivedere ADR-007 o ADR-025. La rilettura della bozza 08 riallinea PORTE_CONDIVISIONE al solo TCP 445: HTTPS per applicazioni NAS non più previste viene tolto dall'alias generale, mantenendo la gestione nella VLAN 99. La correzione è documentale; le regole e il binding delle interfacce andranno collaudati nella fase di rete.

## ADR-038, documentazione tecnico-didattica evolutiva basata su bisogni e riscontri

Data: 23/10/2026. Stato: accettata. Richiesta esplicita dell'utente di espandere la spiegazione nei livelli tecnico e tecnico-didattico e di documentare gli sviluppi successivi per capire le differenze.

Contesto. La tabella dei bisogni è risultata utile per capire perché VPN, DNS, accesso applicativo e monitoraggio non siano equivalenti. La sola chat non garantisce che il ragionamento sopravviva alla sessione o accompagni la futura configurazione.

Decisione. Il riferimento tecnico conserva bisogno, strumento, punto di applicazione, confini, stato e prove. Il racconto .claude/context/studio-didattico-master.md cresce per voci cronologiche, ciascuna con contesto, forma precedente, principio adottato e rimando a una scheda refactor-NN. Ogni scheda è autoconsistente e usa estratti reali dei documenti, delle configurazioni o del codice presenti nel repository, senza chiamare eseguito un esempio progettuale. Si parte dal 23/10/2026; non si ricostruisce retroattivamente tutto il progetto.

Conseguenze. CLAUDE.md rende la pratica un'istruzione delle prossime sessioni. Ogni sviluppo aggiorna il registro operativo e le fonti pertinenti; una scelta o distinzione significativa aggiorna anche il racconto e il dettaglio. Da questo giro il work log dichiara Didattica con il rimando o nessuna con motivazione. Le letture puntuali non generano da sole una nuova scheda. Le prove future registrano anche i casi negati e i limiti. La prima voce è refactor-01-bisogni-controlli-e-flussi.md. Nessun nuovo controllo automatico semantico, configurazione di rete o servizio è dichiarato realizzato da questa adozione.

## ADR-039, NAS16 GB come obiettivo e prova della coppia RAM-03/A2 più RAM-01/B2

Data:26/10/2026. Stato:accettata come obiettivo e prova da eseguire, non attestazione di funzionamento. L'utente chiede almeno un'altraRAM8 GB nel NAS, gli altri due moduli come scorta e autorizza ulteriori test necessari per procedere.

Contesto. Il NAS monta ancora solaRAM-03 inA2,8192 MB cioè8 GB, con circa22 ore senza fail riferite. RAM-01/02 hanno fallito individualmente A1/A2 eRAM-04 da solaA2. Non ci sono due moduli già promossi. Il vecchio piano NAS16/server24 con dueCrucial liberi non rappresenta la disponibilità attuale.

Decisione. Obiettivo NAS16 GB senza sottrarre i quattroCrucial4 GB al server. Prossima configurazione da provare: RAM-03 restaA2 eRAM-01 viene aggiuntaB2, ultimo slot dalla CPU. RAM-02/04 sono conservate come scorte fisiche con errori registrati. Verifica BIOS16384 MB,2133 MHz,XMP disabilitato; Memtest86+8.10,quattro passaggi completi senza errori o stop al primo errore. Nessuna prova o installazione della coppia è ancora osservata.

Ratio. Questa coppia e disposizione non risultano già provate; misura direttamente se il sistema desiderato16 GB funziona, mantenendo il modulo senza fail nella posizione già usata. Non ripete la coppia03/A2+04/B2 già fallita. S204 conferma8 GB come minimo base della release25.10, utile a spiegare l'avvio attuale ma distinto dall'obiettivo 16 GB dell'utente.

Conseguenze. Stato fisico ancora NAS8 GB e server16 GB Crucial censiti. I vecchi errori dei moduli non scompaiono dalla documentazione, né le scorte sono dichiarate ricambi funzionanti. Nessun acquisto, trasferimento Crucial o smaltimento eseguito. Il precedente server24 GB è sospeso. Le alternative12/12 e16/8 discusse prima non sono adottate.

## ADR-040, preparare il NAS sulla rete temporanea mantenendo distinta la rete domestica

Data:27/10/2026. Stato:linea operativa nel perimetro della preparazione richiesta dall'utente; indirizzamento temporaneo e accesso web ancora da verificare, rete domestica non applicata.

Contesto. Il NAS ha completato il primo boot del sistema installato ma la console non mostra un indirizzo web. L'utente conferma che è sulla rete aziendale e chiede di proseguire con le attività che non dipendono dalla collocazione definitiva. La prima lettura della scheda enp3s0 mostra già ipv4_dhcp Yes.

Decisione. Leggere prima stato e indirizzi dell'interfaccia esistente, senza assegnare IP domestici nella rete temporanea. Dopo accesso, preparare localizzazione, verifica del boot-pool e configurazione esportata; applicare il piano domestico di indirizzamento e accesso quando il NAS viene trasferito. DHCP resta lo strumento per ottenere un indirizzo coerente con la rete disponibile, senza affermare che un lease sia già arrivato. Nessun cambiamento di gateway, DNS, switch, VLAN o servizi aziendali è compreso nell'attuazione attuale.

Ratio. L'indirizzo dipende dal luogo, mentre molte impostazioni della macchina restano utili al trasferimento. Separare le due verifiche consente di avanzare e conserva chiaro che primo boot, raggiungibilità web e rete definitiva sono stati diversi.

Conseguenze. Web e indirizzo ancora da osservare; prossimo comando di sola lettura ip -br address show enp3s0. Pool dati attende il chiarimento dei file SanDisk;16GB resta l'obiettivo aperto di ADR-039, nessun nuovo test RAM identico. Gli export con secret seed restano privati e si rinnovano dopo il trasferimento. Fonti S210-S212 e S158, pratica didattica già adottata in ADR-038.

## ADR-041, destinatario Proton e raccolta Log NAS

Data:27/10/2026. Stato:preferenza espressa dall'utente e preparazione richiesta; configurazione e prova di consegna non ancora eseguite.

Contesto. Il NAS è raggiungibile nella GUI sulla rete temporanea e l'utente propone l'invio di email, con preferenza per Proton e Gmail come alternativa, da classificare come Log NAS. Chiede di vedere più avanti il concetto generale di server interno domestico che invia posta.

Decisione. Destinazione preferita `<email-destinatario-nas>` su Proton, alternativa `<email-alternativa-nas>` su Gmail. Predisporre le notifiche del NAS e la raccolta Log NAS; scelta del servizio di spedizione, configurazione e test restano aperti. Gmail OAuth è una proposta di trasporto, non un'autorizzazione già concessa o una preferenza cambiata. Non è stata richiesta duplicazione o attivazione di fallback automatico. Lo studio generale della posta dei server interni viene rinviato.

Ratio. Destinatario, identità di spedizione e classificazione nella casella sono scelte distinte. Separarle permette di rispettare la preferenza Proton senza presupporre che lo stesso account offra il servizio SMTP da configurare. Log NAS raccoglie avvisi e rapporti e si affianca alla futura conservazione dei log completi.

Conseguenze. Valori reali solo in mappa privata e pattern di blocco; nessuna password ricevuta. Destinatari nelle impostazioni Email Recipients di TrueNAS25.10, servizio alert e filtro della casella da configurare; test di posta e alert chiusi solo con ricezione effettiva. Nessun mail server, relay o regola sulla rete aziendale configurati. Fonti S214-S216; pendenza esplicita e sviluppo della scheda didattica03.

Attuazione parziale di ADR-041,27/10/2026: l'utente ha selezionato GMail OAuth nel pannello e confermato di procedere, chiedendo della continuità fra browser e reti. Il metodo nel modulo è scelto; consenso Google, salvataggio e consegna sono ancora da osservare. Proton resta destinatario preferito e Gmail alternativa di destinazione. La validità del collegamento e la raggiungibilità remota del NAS sono proprietà separate; nessuna VPN o ingresso remoto attivato. Destinatari ancora da individuare nella GUI locale, fonte S214 da confrontare con i campi effettivi e S217 per il rinnovo OAuth.

## ADR-042, account Google personale per i servizi della rete domestica

Data:27/10/2026. Stato:perimetro proposto dall'utente e raccomandato per la preparazione richiesta; account e collegamenti ancora da realizzare.

Contesto. La GUI richiede il login Gmail per gli avvisi del NAS. L'utente precisa che il mittente dovrebbe essere un account dei servizi, che non possiede una casella dedicata e che vorrebbe un normale account Google personale utilizzabile anche per altre esigenze private della rete domestica.

Decisione. Preparare un normale account Google Per uso personale con Gmail, identificato come `<email-servizi-casa>`, per i servizi domestici. Primo uso previsto: mittente del NAS tramite GMail OAuth. Il perimetro consente altri servizi compatibili valutati singolarmente, senza creare qui un account per ogni dispositivo o adottare servizi ulteriori. Proton rimane destinatario preferito degli avvisi; il Gmail personale già censito resta soltanto alternativa di destinazione, ADR-041. Il nome visualizzato del NAS è proposto come NAS domestico.

Ratio. Tipo di account del provider e ruolo operativo sono due proprietà diverse: un account Google personale può svolgere il ruolo di identità dei servizi domestici. Non è il service account IAM di Google Cloud. Un solo account mantiene semplice la gestione iniziale, con il compromesso di concentrare le autorizzazioni future in un'identità; funzioni e permessi si valutano per applicazione. Fonti S214 e S218-S220.

Conseguenze. Account da creare in locale, nessun indirizzo reale o segreto ricevuto. Prima di collegare il NAS, individuare la nuova casella, autenticare quella, salvare e verificare destinatario e ricezione. From Email, From Name e destinatario hanno ruoli distinti. Mappatura reale e pattern di blocco si aggiungono quando l'indirizzo esiste; i dati di recupero restano privati. Nessun progetto Google Cloud, account Workspace o relay domestico creato, nessun account personale Google già autorizzato accreditato. Il tema generale dei server interni che inviano posta rimane in roadmap.

Avanzamento di ADR-042,27/10/2026: indirizzo `<email-servizi-casa>` scelto dall'utente e confermato dalla schermata di riepilogo Google. Il flusso è proseguito oltre il QR di verifica; email e contatto di recupero sono compilati con il precedente Gmail personale, senza conferma di attivazione o accettazione dell'invito. Completamento dell'account e Gmail OAuth NAS ancora da osservare. Il ruolo dei servizi domestici e Proton destinatario restano invariati; valori reali solo in mappa privata e pattern di blocco.

Attuazione osservata di ADR-042,27/10/2026: account Google personale `<email-servizi-casa>` creato, Home autenticata visibile dopo scelta delle preferenze e condizioni. Scelte nel flusso: attività web/app e cronologia YouTube non salvate, annunci generici, promemoria privacy attivi. Protezione e recupero finale ancora da leggere; raccomandati verifica in due passaggi e codici di backup, senza considerarli già configurati o imposti tecnicamente da Gmail OAuth. Collegamento NAS e recapito ancora da eseguire; nessun altro servizio adottato.

Aggiornamento operativo di ADR-042,27/10/2026: Authenticator aggiunto con conferma visibile, attivazione2FA ancora richiesta dal pulsante Turn on 2-Step Verification. L'utente chiede di limitare i passaggi e proseguire; codici di backup spiegati come scorta in caso di perdita del telefono e rinviati, senza bloccare il NAS. Non si dichiarano generati o custoditi. Prossimo attivare2FA con il pulsante già disponibile, poi Gmail OAuth NAS; nessun nuovo test o secondo metodo imposto.

Riscontro ulteriore di ADR-042,27/10/2026: l'attivazione2FA non si conclude con il solo pulsante; Google mostra richiesta di un metodo come telefono o passkey pur avendo Authenticator registrato. Proposto il percorso Go back e Phone number, senza numero o nuovo metodo già osservato, senza diagnosi della causa e senza garanzia dell'esito. Non si modifica l'identità dei servizi casa né il destinatario Proton. Codici di backup rinviati; nessun requisito tecnico2FA aggiunto a Gmail OAuth NAS.

Steering operativo di ADR-042,27/10/2026: dopo rifiuto della verifica di identità, nuovo accesso Chrome e rifiuto ripetuto nel profilo corretto, l'utente richiede di completare2FA ora. La proposta di rinvio dell'agente è superata. Prossimo percorso da app Google/Gmail sul telefono e lettura dell'esito; S228 descrive eventuali restrizioni sulle azioni sensibili senza provare una scadenza specifica del caso. Non si dichiara completata la protezione. Codici di backup ancora rinviati come già deciso; ruolo della nuova identità e Proton destinatario invariati.

Avanzamento osservato di ADR-042,27/10/2026: nel profilo Google mostrato sul Samsung il telefono di recupero è confermato e una passkey del Galaxy è presente, non sincronizzabile e non ancora usata secondo la schermata. Attivazione2FA globale non esplicitamente osservata; prossimo leggere la barra2 verification methods, non aggiungere ulteriori metodi. Numero solo in mappa/pattern privati, email completa del profilo non visibile in queste immagini. Codici di backup rinviati e OAuth NAS ancora non autorizzato.

Avanzamento operativo ADR-041/042 del28/10/2026: Gmail OAuth del nuovo account servizi domestici autorizzato e salvato sul NAS, mittente e nome visualizzato confermati. Nessuna mail NAS ricevuta: test fermo perché manca il recapito nell’amministratore locale. Il telefono mostra2FA off, da completare ora come già richiesto; codici backup rinviati. La direttiva di tracciare ogni passaggio è ribadita: aggiornamento nello stesso giro, archivio privato verificato e punto di ripresa; ripristino tecnico non dichiarato disponibile finché manca export configurazione con seed. Nessuna nuova scelta di provider o metodo e nessun segreto pubblicato.

Avanzamento ADR-042 del28/10/2026: verifica in due passaggi della nuova identità Google attivata, con conferma nel dialogo e nel corpo dell’email. La precedente richiesta di completarla ora è soddisfatta. Codici backup rinviati, verifica email recupero ancora aperta. Direttiva aggiuntiva dell’utente: tracciare gli orari degli avvisi per ritrovarli; indice nel livello privato, con campo ricezione non valorizzato se l’header non è visibile. Nessun automatismo di invio o accesso alla posta introdotto.

Chiarimento ADR-026 del28/10/2026, su richiesta esplicita dell’utente: la motivazione corrente è la gestione integrata di ZFS e delle attività di protezione in TrueNAS per archivio e copie del server. OMV può usare lo stesso ZFS con plugin e relativo percorso kernel, incluse attività di snapshot/scrub/replica: non viene presentato come incapace o privo automaticamente di integrità. ADR-033 ha superato il vantaggio dello specchio di avvio; la memoria reale è8GB con obiettivo 16GB, non32GB. Il confronto08 e la scheda didattica05 sono riallineati, anche correggendo la generalizzazione su Btrfs. La decisione TrueNAS resta invariata e OMV rimane rivalutabile se prevalgono base più leggera e manutenzione modulare consapevole. Nessun nuovo acquisto, benchmark o migrazione autorizzati o eseguiti da questa spiegazione.

## ADR-043, le personalizzazioni TrueNAS devono sopravvivere alla macchina

Data:28/10/2026. Stato: accettata, requisito esplicito dell’utente.

Contesto. Dopo la prima mail di test ricevuta su Proton, l’utente chiede che tutte le configurazioni siano salvate anche per guasto o sostituzione hardware e richiama i backup Veeam Linux già collaudati.

Decisione. Export nativo TrueNAS con Password Secret Seed, copie versionate fuori dal NAS e aggiornamento delle copie dopo le modifiche di configurazione. Si acquisisce ora il primo file della tappa corrente; dati dei dataset e materiali esterni hanno copertura separata. Si riusa il materiale veeam-linux già nel template per il percorso delle macchine Linux e per l’eventuale protezione della cartella export, verificando che il file e la destinazione siano realmente inclusi. Non si installa un agente sul NAS per questa acquisizione.

Conseguenze. Il cambio di hardware passa da installazione compatibile, recupero configurazione, verifica rete/dischi e servizi. Ogni tappa distingue modifica, file acquisito, copia esterna protetta e ripristino provato. Il primo export è ancora da scaricare: nessuna copertura NAS o recupero su altro hardware già dimostrati. Codici Google backup restano rinviati; nessun pool dati creato o disco cancellato da questa decisione.

Avanzamento ADR-043 del28/10/2026: primo export nativo TrueNAS25.10.7 acquisito dal download dell’utente e archiviato fuori NAS nel livello privato del PC. SHA-256 originale/copia identici, database SQLite valido al quick_check, seed presente e campi della tappa confermati tramite confronti booleani senza pubblicare valori. Originale conservato. Acquisizione conclusa per la tappa corrente; download e copia sono sul medesimo client. Seconda destinazione indipendente, inclusione Veeam e ripristino su installazione sostitutiva restano non verificati; aggiornare le generazioni dopo le future modifiche.

Avanzamento operativo di ADR-033 del28/10/2026: alla domanda sui dati ancora da conservare su SanDisk240GB e WD Blue250GB l’utente conferma di avere già salvato ciò che serve e che i vecchi dati non occorrono più. La condizione di conservazione è risolta per entrambi; si prosegue con il pool dati in specchio già previsto dopo identificazione dei due SSD nella GUI. Kingston di avvio escluso. Questa dichiarazione non attesta un collaudo del backup e non equivale a pool già creato o cancellazione già eseguita. Non riproporre la medesima domanda in assenza di nuovi fatti.

Avanzamento operativo di ADR-033/043 del28/10/2026: nel wizard sono ora osservati Name tank, Encryption None e Layout Mirror; un unico VDEV MIRROR ancora vuoto nella selezione manuale. Si indica di usare nello stesso VDEV soltanto WD sda e SanDisk sdc, Kingston di avvio escluso. La raccomandazione S240 è mantenere non cifrato il dataset radice del pool e valutare separatamente la cifratura dei dataset figli con la loro custodia dei materiali di sblocco. Nessuna cifratura già applicata, pool creato o scelta definitiva sui dataset attribuita all’utente. Nuovo export configurazione dopo la creazione effettiva, conservando il precedente.

Attuazione osservata di ADR-033 del28/10/2026: dopo conferma di cancellazione e formattazione il pool tank è creato sul singolo mirror dei due SSD dati selezionati, SanDisk e WD. Dashboard1xMIRROR2wideMixed Capacity, Online no errors e213.19GiB utilizzabili; Kingston di avvio escluso. L’obiettivo 16GB resta aperto, NAS con RAM-03/A2 da8GB. ADR-043 richiede ora una nuova generazione dell’export con seed, mantenendo il file precedente; nuova acquisizione non ancora osservata. Dataset, condivisioni e prove dei backup restano passi distinti, nessuna copertura dati già attribuita alla sola creazione.

Raccordo operativo di ADR-040/043 del29/10/2026: l’export post-pool acquisito e verificato il28/10 chiude la copia della nuova tappa; prima generazione conservata, seconda destinazione indipendente e restore aperti. La domanda dell’utente sui pannelli avanzati viene collegata alle dipendenze: preparazione dei dataset e permessi locale; rete e accesso amministrativo da completare nella topologia domestica; syslog con ricevitore disponibile; parametri speciali solo con bisogno concreto. Non sono autorizzate o dichiarate modifiche massive. Global2FA TrueNAS Disabled è distinta dalla2FA Google attiva; ora e recupero vanno verificati prima dell’eventuale configurazione NAS. Prossimo leggere Datasets, non riaprire i flussi Google o i test hardware.

## ADR-044, il NAS deve crescere mantenendo struttura e configurazione

Data:29/10/2026. Stato: accettata, requisito esplicito dell’utente.

Contesto. Prima di creare i dataset utente, l’utente richiede che il lavoro rimanga scalabile con SSD di taglia maggiore, RAM e configurazione complessiva. Il NAS attuale ha un mirror piccolo e 8 GB; queste sono misure del banco, non limiti permanenti del disegno.

Decisione. Separare struttura logica e componenti: nomi del pool, dataset e ruoli dei contenuti stabili; accessi e condivisioni collegati a quelle identità; quote e conservazione rivedibili con la capacità reale. Crescita dello stesso mirror tramite sostituzione dei membri uno per volta, resilver completato prima del successivo ed espansione finale, con copie e configurazione recuperabili. L’aumento di RAM compatibile non richiede ricreazione dei dataset; compatibilità e stabilità si verificano al relativo intervento, senza riaprire ora i test della configurazione attuale. Cambio completo della macchina tramite ADR-043 e verifiche di rete/dischi/servizi, non ricreazione indiscriminata del pool.

Conseguenze. Guida NAS11 e scheda didattica08 descrivono il percorso, fonti S243-S246. Dataset creati per funzione, senza nomi legati a SSD240GB o RAM8GB; preset e cifratura scelti prima della creazione. Nessun acquisto, sostituzione disco, modifica RAM o espansione eseguiti qui. Il requisito di crescita non è una garanzia di conversione automatica verso qualsiasi topologia. Backup dati, seconda copia indipendente della configurazione e restore restano aperti.

Attuazione progettata di ADR-043/044,29/10/2026: l’utente sceglie Key automatica consigliata per il primo dataset documenti. La GUI avanzata letta mostra ancora Inherit(non-encrypted), quindi cifratura non applicata e dataset non creato. Guida NAS12 registra tutti i campi; prima del Save verificare Name documenti, preset SMB, Encryption Key/Generate Key e ACL Type NFSv4. Dopo creazione chiave esterna e nuova generazione export con seed; seconda copia indipendente e restore restano aperti. La scelta non va chiesta nuovamente.

## ADR-045, assistente personale residente e memoria portabile

Data:29/10/2026. Stato: direzioni di studio accettate su richiesta esplicita; implementazione e scelta hardware aperte.

Contesto. L’utente richiede il filone assistente a consumo minimo con Hermes, Nix/NixOS e Tailscale, consegna un handoff locale e aggiunge il futuro impianto brain dal template, con Obsidian e Claude Opus5.5. Chiede di raggruppare quanto già presente e approfondire. Nel chiarimento successivo rinvia l’identificazione di Jev alla recezione di quella capacità nel template e chiede di ricordarglielo.

Decisione. Studio17 come punto unico di raccordo; host sempre acceso da scegliere confrontando energia misurata, disponibilità e compatibilità. Hermes come direzione agente, Nix/NixOS come percorso dichiarativo da verificare, modello inizialmente remoto come ipotesi dell’handoff; archivio personale portabile e privato, consultabile con Obsidian e separato dalla memoria canonica del lab. Riutilizzare i pacchetti hermes-agent e knowledge-wiki già censiti, senza istanziarli automaticamente né duplicare la knowledge base esistente. Chiedere l’identificazione di Jev quando il template avrà recepito il brain.

Raccordo di rete. Tailscale passa da sola alternativa a direzione richiesta per raggiungere casa e assistente; questo supera la precedente esclusione assoluta di ADR-025/037 per tale filone. WireGuard resta nel disegno amministrativo esistente. Peer, subnet router ed eventuale nuovo ingresso di gestione vanno dettagliati e collaudati nelle policy prima dell’applicazione. Nessuna autorizzazione indiscriminata alle VLAN o amministrazione automatica affidata all’agente.

Conseguenze. Nessun acquisto, installazione, account, bot, provider a pagamento, route o modifica del template eseguiti da questa decisione. Nix/Hermes Tier2 richiede una revisione funzionante fissata e provata; rollback ambiente e backup dello stato sono distinti. Fonti S250-S260; scheda didattica09. Restano da misurare consumo e qualità del compito, costi e compatibilità del modello, recupero dello stato e rifiuto degli accessi non ammessi.

Avanzamento ADR-043 del29/10/2026: tank/documenti cifrato creato; chiave JSON separata e terzo export con seed acquisiti e verificati fuori NAS. Il nuovo database contiene il record tank/documenti con campo chiave non vuoto, assente nel precedente; share non ancora creata. Due generazioni precedenti preservate. Presenza del seed e dei record non equivale a sblocco/ripristino provato; copia indipendente e inclusione Veeam restano aperti. ACL Mode finale va letto nella GUI, non desunto da questa acquisizione. Nessuna nuova decisione di prodotto o test hardware.

## ADR-046, account VPN commerciale fuori dal perimetro domestico

Data:29/10/2026. Stato: vincoli recepiti su richiesta esplicita dell’utente e dal rapporto locale; attuazione sugli endpoint da verificare.

Contesto. L’utente chiede di aggiornare il progetto con il rapporto VPN locale per il non utilizzo di quella VPN e le cautele. Il rapporto corrente distingue NordVPN spenta a casa da uso personale eventuale su reti estranee ed esclude Meshnet sull’account condiviso.

Decisione. Non introdurre il tunnel commerciale nella navigazione domestica prevista o sul router dell’intera casa; non usare Meshnet con l’identità condivisa per collegare dispositivi o aprire la LAN. Credenziali, vault e dati personali rimangono separati dall’account di gruppo. Conservare auto-connect e blocco fuori VPN come impostazioni da verificare sul profilo concreto, senza confonderle con l’accesso domestico. WireGuard del disegno amministrativo e Tailscale di ADR-045 restano percorsi distinti e da collaudare.

Conseguenze. Studio18 e scheda didattica10 raccordano S261-S268; nessuna modifica al rapporto sorgente, all’account, al telefono, al router o alle rotte. La lettura del rapporto non dimostra il servizio domestico già attivo. Non si importano come verità le frasi VPN unica protezione, Meshnet unica via di compromissione o equivalenza fra VPN sempre attiva e blocco connessioni. Il riferimento del rapporto al solo WireGuard non annulla il nuovo requisito Tailscale. Non è un divieto generalizzato di ogni VPN o una nuova adozione di prodotti di sicurezza.

## ADR-047, nodi Wi-Fi piccoli e host Linux per l’assistente

Data:29/10/2026. Stato: mandato di studio e preferenza di collegamento recepiti; hardware e configurazioni non scelti definitivamente.

Decisione. Conservare Learn ESP32 e Learn Arduino come spunti, studiare Wokwi/CircuitJS e propagare il filone al template. Separare MCU per sensori/attuatori da Linux per Hermes, Nix e Tailscale. Preferire Wi-Fi sui piccoli nodi con SSID associato alla zona IoT, host dell’assistente nella zona servizi con permessi propri. Misurare energia alla presa e disponibilità sullo stesso compito prima di scegliere hardware; nessuna doppia allocazione del Pico citato nello studio audio.

Conseguenze. Studio19, didattica11, nessun acquisto, nessuna porta/VLAN già configurata. Il prototipo su host disponibile precede l’acquisto dedicato. Restano Jev da chiedere alla tappa concordata e il brain futuro del template.

## ADR-048, sicurezza domestica governata da rischi e prove

Data:29/10/2026. Stato: filone richiesto e istruito; attuazione progressiva.

Decisione. Usare ISO27001 come metodo volontario proporzionato e valutare il GDPR sul trattamento reale, con fonti primarie e senza dichiarare certificazione o obblighi aziendali automatici. Istanziate dal template le sole skill iso27001 e gdpr-compliance. Aggiornare OPNsense alla Production mantenuta prima dell’attivazione domestica; al29/10 la fonte corrente è26.7.7 con hotfix PHP8.5.12 successivo. Prima leggere macchina/configurazione reali e predisporre recupero; non ordinare una reinstallazione cieca.

Conseguenze. Studi20/21, didattica12, registro rischi iniziale e prove future di recupero, isolamento e patch. Nessun audit, upgrade o test di rete già eseguito; la rete aziendale temporanea resta fuori dal filone. La versione va riconfermata al momento dell’intervento.

## ADR-049, procedure comuni e comunicazione fra Claude e Codex

Data:30/10/2026. Stato: requisito esplicito, implementazione del template preparata e collaudo progressivo; distribuzione dal commit ancora manuale.

Decisione. Codex-account1/2/3 devono avere la stessa pulizia automatica dal launcher comune. Claude e Codex leggono istruzioni, memoria e procedure canoniche comuni, con cassetta condivisa nel solo perimetro esplicito aggiuntivo per scambiare evidenze. L’avvio deve mostrare quando il template è avanti e la passata lascia una ricevuta leggibile; esclusioni temporanee con scadenza o condizione, senza rimozione automatica. Le differenze interne dei runtime sono documentate e non giustificano una procedura persa in uno dei due agenti.

Conseguenze. Nessun protocollo privato del demone usato come bus e nessun comando ricevuto eseguito automaticamente. La cassetta richiede lettura ai giri di lavoro e non notifica una sessione inattiva. Le sessioni già aperte ripartono dal nuovo launcher per acquisire il perimetro. L-039/L-040 e la nota della sessione esterna sono integrate nel template; commit e passata restano al proprietario.


## ADR-050, riallocare l’hardware prima delle condivisioni NAS

Data:16/11/2026. Stato: priorità richiesta; combinazione finale da scegliere.

Decisione. L’utente sospende il seguito utenti/ACL/share per rivalutare l’hardware disponibile. PC-02/Xubuntu e PC-03/AnduinOS sono smembrati. Il PC Windows quotidiano rimane Windows e utilizzabile; può ricevere SSD più piccolo per liberare il BX500 1 TB verso il NAS. L’aumento DDR3 a32GB è un’ipotesi, non un montaggio deciso.

Conseguenze. Inventario e allocazione registrano recuperati Atlantis e kit Corsair2x8GB di PC-03, senza doppio conteggio. PC-07 aggiunto, report e foto acquisiti privatamente con hash; originale report eliminato dopo lettura completa e verifica della copia. Studio e alternative nella ricognizione hardware13. Restano scelta RAM e ruolo laboratorio, identificazione degli SSD liberi, SMART completo, migrazione e secondo membro del mirror. Non si prelevano implicitamente DDR4 del server né si ricrea tank.


### Precisazione di ADR-050 del16/11/2026

L’utente esclude definitivamente i quattro HDD del QNAP da ogni piano futuro. Propone il Samsung850EVO M.2 SATA250GB già censito come disco del Windows quotidiano, per destinare il BX500 1 TB al NAS dopo migrazione verificata. La vecchia nota sull’ubicazione non equivale a componente non posseduto. Destinazione proposta, nessun montaggio o trasferimento già attestato.

### Riscontro di ADR-050 del 18/11/2026

Il proprietario ha ritrovato l’SSD di AnduinOS; due nuove viste identificano Samsung 850 EVO M.2 SATA 250 GB, modello MZ-N5E250. Si chiude la sola ubicazione. La direzione già proposta resta Windows sull’850 EVO e BX500 1 TB verso NAS dopo migrazione e avvio indipendente verificati. Disponibilità dell’adattatore M.2 SATA verso SATA, salute SSD, scelta RAM e secondo membro del mirror restano aperti. La mappa aggiornata della ricognizione 13 è una proposta e non registra nuovi montaggi o approvazioni implicite.

### Precisazione di ADR-050 del 18/11/2026 sui dati e sulle fonti

L’utente richiede di conservare nel progetto le specifiche oggettive e le fonti hardware per riusarle senza ricerca ripetuta. Sei PDF archiviati privatamente con impronte; metadati versionati, copie storiche dichiarate. Il riuso riguarda modello e revisione; occupazione, salute e stato operativo restano misure datate. Il ruolo finale dell’HDD Windows è ancora da scegliere. Il report 15/11 mostra140,49 GiB su C: e275,28 GiB su G:, non trasferibili insieme sull’850 EVO250 GB; neppure il NAS attuale213,19 GiB riceve il solo G:. Nessuna scelta di cancellazione, conferimento o riutilizzo come backup unico è acquisita. Dettaglio tecnico nella scheda 14.

### Chiarimento di ADR-050 del 18/11/2026: HDD locale per i corsi

Il proprietario precisa che il Samsung HD502HJ 500 GB di PC-07 contiene corsi di cybersecurity da aprire soltanto in un ambiente Windows 11 sandboxato e propone di mantenerlo nel PC. Il piano adotta questo orientamento per la riallocazione:850 EVO 250 GB per Windows e programmi, HDD 500 GB per i corsi, BX500 1 TB candidato NAS dopo migrazione del sistema. Superata la precedente raccomandazione dell’agente di liberare e poi scollegare l’HDD. I 275,28 GiB di G: non devono essere trasferiti sul NAS per liberare il BX500. Salute, copie e isolamento effettivo restano da verificare; funzione Windows Sandbox o VM non assunte come configurate. Nessun contenuto dei corsi letto o eseguito.

### Precisazione di ADR-050: Windows Sandbox nativa probabile

Il proprietario ritiene già installata Windows Sandbox nativa sul Windows quotidiano. Registrata come indicazione probabile della tecnologia, non come installazione o isolamento verificati. Report Windows 11 Pro con hypervisor presente, senza stato della funzionalità opzionale; nessuna deduzione di sandbox attiva da questi campi. Piano HDD locale per corsi e migrazione del solo sistema invariato. Primo riscontro proposto: avvio vuoto dal menu Start sul PC quotidiano.

### Raccordo di ADR-050 e conferma Windows Sandbox,18/11/2026

Il proprietario conferma presenza e avvio della Sandbox nativa e richiede un punto complessivo su hardware, topologia, pendenze, skill e progettazione futura. Riscontro di avvio registrato come conferma dell’utente; configurazione e isolamento restano da provare. Il piano 04 aggrega lo stato corrente senza adottare nuovi prodotti: prima riallocazione hardware, poi NAS/recuperabilità, firewall/switch/AP e servizi per dipendenze. La conferma non autorizza installazioni, acquisti, configurazioni o riattivazione di precedenti mandati autonomi.

## ADR-051, firewall fisico spento; chi separa le VLAN è da decidere

Data: 22/12/2026. Stato: accettata su delega del proprietario, che ha lasciato la scelta all'agente; da attuare.

Contesto. Il PC con OPNsense acceso in continuo costerebbe 81-89 euro l'anno con il motore delle bollette, su 38 W stimati. Il proprietario conferma che non gli è collegato nulla e che lo switch è ancora da comprare, quindi oggi quella spesa non proteggerebbe niente.

Alternative considerate. Accensione a orario, scartata perché a firewall spento cade la rete che gli sta dietro. OPNsense su macchina cloud gratuita, scartata perché serve comunque un router in casa e per banda e continuità. Cloudflare Zero Trust come filtro principale, scartata perché il suo client e Tailscale non possono essere attivi insieme su Android e iOS. Routing sullo switch, scartato perché la scheda tecnica non elenca filtri per indirizzo IP.

Decisione. PC firewall spento e destinato a laboratorio. NextDNS dentro Tailscale per i dispositivi personali, Seven come barriera verso Internet. La rete progettata resta quella registrata: switch XMG1915-10EP, due NWA130BE, stesse VLAN, zone e regole. Il proprietario conferma che comprerà lo switch. Cambia un solo apparato: al posto del PC, a separare le VLAN sarà un router dedicato da pochi watt, il cui modello si sceglie nello studio della rete.

Conseguenze accettate. ADR-002 vale per il laboratorio e non per la casa; ADR-007, gli ingressi WireGuard di ADR-025 e ADR-037 e la parte Suricata di ADR-028 sono sospesi fino al secondo tempo. NextDNS vede i nomi richiesti, TV e IoT restano quasi senza filtro, le VLAN non si attivano senza il nuovo punto di controllo. Dettaglio nello [studio 22](../../docs/03-spunti-di-sviluppo/23-studio-home-lab/22-alternative-cloud-al-firewall-fisico.md).

### Correzione di ADR-051 del 22/12/2026: ritirato il router dedicato

Il proprietario contesta il passaggio da firewall a router, scelto dall'agente. La parte sul router è ritirata. Resta valido che il PC firewall è spento, perché non gli è collegato nulla. La macchina che separerà le VLAN si decide nel quadro complessivo delle macchine sempre accese: il piano ne prevede due, firewall e server Proxmox, più il NAS a orario. Le due TX201 sono destinate dal proprietario a un PC fisso. NextDNS e Tailscale restano studiati e si attivano nella fase di rete, non ora.

## ADR-052, firewall oltre 1 Gbps e vault di progetto

Data: 2026-12-22. Stato: accettata per il requisito, aperta per il modello.

Contesto. La linea arriva a 2,5 Gbps in ricezione e il proprietario vuole usarla oltre 1 Gbps. Switch e firewall sono ancora da comprare.

Decisione. Il firewall deve avere ingresso e uscita a 2,5 Gbps. UniFi Cloud Gateway Ultra e MikroTik hEX S sono esclusi per la velocità, UniFi Cloud Gateway Max per il prezzo. Il progetto adotta il pacchetto `vault-di-progetto`, prima rimandato, e toglie dalla documentazione i sette file rimasti vuoti dalla conversione. La versione impaginata della rete si genera nel livello privato, perché i valori del design system non entrano nel repository pubblico.

Conseguenze. Restano da confrontare OPNsense sul PC esistente, OPNsense sul server e un mini PC a basso consumo. Il documento di partenza per la rete diventa `docs/03-spunti-di-sviluppo/23-studio-home-lab/23-rete-completa-e-vlan.md`.

### Aggiunta ad ADR-052 del 22/12/2026: proposta per il modello

Stato: proposta, non accettata. TP-Link Omada ER707-M2, circa 188 euro, 7,1 W massimi dichiarati senza USB, 1,5 Gbps in TCP con il blocco attacchi. Il mini PC N100 costa almeno altrettanto secondo i prezzi letti, consuma di più e nell'unica misura trovata scende a circa 500 Mbps con Suricata. Confronto e punti da chiarire in [La rete completa e le VLAN](../../docs/03-spunti-di-sviluppo/23-studio-home-lab/23-rete-completa-e-vlan.md).

### Aggiunta ad ADR-052 del 23/12/2026: PC firewall a orario

Stato: orientamento del proprietario, da confermare dopo la verifica del BIOS. Il PC con OPNsense acceso dalle 7 alle 24 è la strada preferita, TP-Link Omada ER707-M2 la riserva. Costo 58-64 euro l'anno su 38 W stimati; l'Omada recupera il prezzo in 4,0-4,4 anni. Supera lo scarto dell'accensione a orario scritto in ADR-051, accettando che di notte la rete dietro il firewall si fermi. Le due TX201 resterebbero nel PC firewall. Conti in [Quanto costa il PC firewall acceso a orario](../../docs/03-spunti-di-sviluppo/23-studio-home-lab/24-costi-del-pc-firewall-a-orario.md).

### Precisazione di ADR-052 del 23/12/2026: verifica e orari

Il proprietario conferma che eseguirà la verifica del BIOS e la considera prioritaria. L'accensione automatica può venire dalla sveglia del BIOS o da un timer da presa con l'accensione al ritorno della corrente. L'orario va accordato con la finestra del NAS di ADR-011. Se il PC è confermato, cade la sospensione di WireGuard e Suricata su OPNsense scritta in ADR-051. Procedura in [Verificare il BIOS del PC firewall](../../docs/03-spunti-di-sviluppo/23-studio-home-lab/25-verifica-bios-del-pc-firewall.md).
