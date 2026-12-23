# Progetto rete domestica

> Home della documentazione. Dal 25/08/2026 questo albero è scritto e manutenuto a mano: non si rigenera più dal documento Word, che è stato eliminato il 07/10/2026 dopo la verifica di ADR-019: questo albero è l'unica fonte. Si modifica direttamente qui, si verifica con i controlli descritti in `../.claude/context/deployment.md`, si committa. Il razionale della scelta è in ADR-010, `../.claude/memory/decisions.md`.

Per il punto operativo corrente si parte dal [piano complessivo del lab](03-spunti-di-sviluppo/23-studio-home-lab/04-piano-di-lavoro.md): hardware, topologia, pendenze e skill. `DEVELOPMENT.md` spiega i percorsi di lettura; `pendenze-aperte.md` mantiene stato e cronologia del lavoro residuo.

## Documenti trasversali

- [Quadro del progetto](quadro-del-progetto.md), da leggere per primo: disegni, scelte e lavori aperti
- [La rete completa e le VLAN](03-spunti-di-sviluppo/23-studio-home-lab/23-rete-completa-e-vlan.md), il dettaglio della rete
- [Studio integrato home lab: servizi, diagrammi, acquisti Zyxel e inventario](03-spunti-di-sviluppo/23-studio-home-lab/README.md)
- [Registro unico delle fonti](../SOURCES.md)
- [Mappa e note di lettura](fonti/index-fonti.md)
- [Guida alla documentazione del lab](DEVELOPMENT.md)
- [Pendenze aperte](pendenze-aperte.md)
- [Verbale dell'installazione di OPNsense](verbale-installazione-opnsense.md)
- [Fonti e materiali del progetto](fonti-e-materiali.md)
- [Fonti web consultate, per sessione](fonti-web-consultate.md)
- [Alternative rispettose della privacy](alternative-privacy-oriented.md)
- [Segni del testo generato](anti-slop/indice.md)
- [Report della conversione iniziale](_CONVERSION-REPORT.md)

## Aree

- [Introduzione](01-introduzione/README.md)
- [FTTH Fastweb](02-ftth-fastweb/README.md)
- [[TBC] Spunti di sviluppo e implementazione](03-spunti-di-sviluppo/README.md)
- [Concetti generali](04-concetti-generali/README.md)
- [Analisi tecniche specifiche del caso](05-analisi-del-caso/README.md)
- [PROGETTO rete domestica effettivamente implementato](06-progetto-rete-domestica-effettivamente-implementato/README.md)

## Come si aggiunge qualcosa

Un nuovo elemento di studio è un file dentro l'area pertinente, quasi sempre sotto `03-spunti-di-sviluppo/`, aggiunto all'indice della sua cartella. Un nuovo dispositivo dell'inventario è un sottotitolo dentro `05-analisi-del-caso/01-tbc-studio-dispositivi-domestici.md`, senza creare file. Un intervento eseguito davvero è un documento trasversale nuovo, sul modello del verbale di installazione, collegato qui sopra.

I prefissi numerici delle cartelle e dei file vengono dalla generazione iniziale e ora sono soltanto nomi stabili: non vanno rinumerati per inserire qualcosa in mezzo, si usa il numero successivo libero. Dopo ogni modifica, `python tools/check-docs-tree.py` verifica che non restino file scollegati né collegamenti rotti.
