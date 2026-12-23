# Lezioni per il template

> Le lezioni nate in questo progetto che valgono oltre il progetto, cioè che passano le due domande della sezione 16 di `.claude/PROJECT-SYSTEM.md`: restano vere tolti i nomi propri, e non sono già nella testa di chi lavora bene. Una voce per lezione, creata con `python .claude/templates/tools/lezioni-template.py nuova` nel giro di lavoro in cui la lezione nasce. Lo stato non si scrive qui: una lezione è recepita quando il template la elenca in `.claude/templates/lezioni-recepite.json`, che arriva con l'allineamento.

Adottato il: 2026-10-20

## L-001 - 2026-10-20 - Il controllo delle colonne non rileva righe Markdown staccate dalla tabella

Nel lavoro sui backup il registro fonti aveva otto separatori vuoti fra gruppi di righe dello stesso corpo. Il controllo tools/lint-md-tables.py riportava zero difetti su dieci file, anche prima della correzione. Le righe dopo il vuoto non appartengono alla tabella in Markdown. La verifica manuale ha mantenuto tutte le 171 righe fonte e ha rimosso soltanto gli otto separatori: le righe S ora formano un blocco continuo sotto la stessa intestazione.

Riproduttore minimo verificato il 20/10/2026 con la copia istanziata: il comando `python tools/lint-md-tables.py _notes/backup-restore/prova-tabella-spezzata.md` esce 0 e dichiara un file e zero difetti sul contenuto seguente. Il file privato serve soltanto alla riproduzione; il contenuto e il comando bastano a ricrearlo altrove.

```markdown
| Fonte | Stato |
|---|---|
| A | letta |

| B | letta |
```

Proposta per la fonte del template: distinguere blocchi con intestazione e separatore dalle righe pipe isolate, segnalando una riga che somiglia a una riga dati ma resta fuori da una tabella. Conservare il caso negativo di una pipe legittima nel codice, così da non allargare il riconoscitore a ogni carattere pipe. Una coppia di prove deve distinguere il corpo continuo dalla riga staccata. Non è stato modificato il linter copiato nel progetto e non è stata aggiunta un'esclusione: la correzione dello strumento appartiene al template.

Il punto non è il numero di colonne, che era già corretto, ma il perimetro della garanzia. Un check verde sulle colonne non certifica che ogni riga fonte venga resa come tabella.


## L-002 - 2026-10-20 - La registrazione di una lezione appiattisce anche la struttura Markdown

La registrazione della lezione L-001 ha ricevuto --testo come stringa con paragrafi separati e un blocco Markdown recintato. Il comando ha restituito successo, ma il corpo scritto è un unico paragrafo: `" ".join(testo.split())` elimina anche gli a capo strutturali e il recinto diventa inline. La rilettura del file ha fatto fallire il confronto con il corpo originale e ha impedito di dichiararlo salvato correttamente. Proposta alla fonte: preservare le righe Markdown nel corpo e applicare la convenzione di un paragrafo per riga soltanto alla prosa, senza toccare codice, tabelle o separatori fra paragrafi; in alternativa dichiarare e validare esplicitamente un input di solo testo. La prova deve conservare un corpo con due paragrafi e codice o tabella; il solo caso a riga unica non misura il difetto. Nel progetto è stata corretta soltanto la voce L-001 già creata, senza modificare la copia dello strumento del template. La copia originale appiattita e il riproduttore sono conservati nel livello privato.

## L-003 - 2026-10-20 - Un riferimento condizionale a un file di configurazione opzionale blocca la chiusura

Dopo l'allineamento del 20/10/2026 il controllo lint-doc-references della chiusura si ferma su craft-apps, nel paragrafo --stile auto della sua skill: viene nominato il JSON di stile del progetto e il testo precisa che si usa soltanto se il progetto ne ha scelto uno. Nel repository quel file non esiste e non deve essere creato per usare il fallback documentato. Il controllo tratta invece il riferimento condizionale come un file vivo obbligatorio. La prova sullo stato reale e il suo output sono conservati nel livello privato del progetto. Proposta alla fonte: rendere esplicita nella skill la natura di percorso opzionale con una forma che il controllo riconosca, oppure aggiungere al riconoscitore una semantica di modello dichiarata e provata. Verificare entrambi i casi, riferimento realmente obbligatorio assente e configurazione opzionale assente. Il progetto non ha creato un file di stile fittizio, aggiunto esclusioni o modificato il linter copiato.

## L-004 - 2026-10-20 - Le fixture TemporaryDirectory possono fallire nel runner Windows prima di misurare il codice

Nel progetto, con Python 3.13 e il runner Windows confinato, una TemporaryDirectory viene creata ma successive aperture o pulizia falliscono con Accesso negato; collocarla sotto il workspace non era bastato nelle prove CLI del calcolatore. Lo stesso problema ricompare nell'autotest del guard-rail: la scansione ordinaria passa, la prova sintetica si interrompe sul temporaneo. Rieseguito il vero autotest invariato tramite pytest con il prefisso di test già autorizzato: 20 casi, zero errori; output e hash della sorgente conservati. Le prove del calcolatore erano state rese eseguibili nel runner ordinario usando file univoci in una cartella di lavoro già accessibile, senza eliminare casi. Proposta per le fixture del template: provare il ciclo completo crea-riapri-pulisci sotto lo stesso token del runner e scegliere una gestione temporanea portabile, con verifica dei percorsi posseduti prima della pulizia. Un test verde fuori dal confinamento non dimostra che la fixture sia portabile al runner normale; un errore di accesso non va convertito in uno skip verde.

## L-005 - 2026-10-20 - Lo splatting PowerShell deve conservare un array anche con un solo argomento

Il controllo lezioni del comando di chiusura PowerShell non raggiunge il sottocomando previsto nei progetti istanziati. Nel log completo del 20/10/2026 compare argparse invalid choice: 'c', mentre l'invocazione diretta della utility con controlla funziona.

La copia ricevuta assegna il risultato di if a una variabile e poi la espande con splatting:

```powershell
$argLez = if ($bundle) { @("raccogli", "--solo-locali") } else { @("controlla") }
$uscitaLez = & $python $lezioni @argLez 2>&1
```

Il ramo con un elemento viene emesso dalla pipeline come stringa, non come array. Il riproduttore locale legge System.String e l'invocazione Python riceve i singoli caratteri di controlla. La verifica discriminante deve esercitare sia il ramo con un argomento sia quello con due e controllare gli argomenti effettivamente ricevuti dal processo, non soltanto il testo del file PowerShell. La correzione va alla fonte del template, conservando un array anche nel caso singolo. Le copie degli strumenti nel progetto non sono modificate. Evidenza: _notes/backup-restore/controlli-riaudit-2026-10-20.txt, sezione Lezioni per il template.

## L-006 - 2026-10-26 - Il marcatore di allineamento nasce con fine riga miste

allinea-tutti.ps1, riga 638, scrive .claude/allineamento-template.json come (ConvertTo-Json) più un LF nudo. Su Windows PowerShell 5.1 ConvertTo-Json separa le righe con CRLF, quindi il file nasce con sei CRLF e un LF finale, e check-eol dentro chiudi -SoloControlli lo blocca al primo commit dopo l'allineamento. Osservato il 26/10/2026 sul marcatore del commit c1f6eb0, normalizzato a mano a CRLF. Rimedio nello strumento: accodare [Environment]::NewLine, oppure normalizzare la stringa a un solo fine riga prima di Scrivi-Testo.

## L-007 - 2026-10-26 - L'allineamento non vede gli strumenti nella radice di un pacchetto

allinea-dal-template.py, passo 3 (riga 623), aggiorna una copia in tools/ del progetto solo se nel template il file sta in .claude/templates/<pacchetto>/tools/<nome>. Tre script di codice stanno invece nella radice del pacchetto: doc-ingest/doc-ingest.py, doc-ingest/cache-storage.py e docx-to-docs/docx-to-md.py. Le loro copie istanziate non si aggiornano mai e l'esito dell'allineamento non le nomina, quindi nessuno se ne accorge. Misurato il 26/10/2026 sui progetti in E:: doc-ingest.py differisce dal template in diy-2way-monitors-home, e-scooter-diagnosys, harmony-book e spanish-learning, cache-storage.py in harmony-book, docx-to-md.py in e-scooter-diagnosys e sony-xperia-1-III-customization (in home-lab-cybersec-networking è archiviato per scelta, ADR-010). Due copie di doc-ingest.py non avevano --esclusi, entrato nel template il 07/10/2026 con 4f4f9d0: diy-2way-monitors-home, intatta e quindi sostituita il 26/10 dopo che chiudi falliva su --autotest, e spanish-learning, adattata con l'OCR eng+spa e da fondere. È la regola documenti-personali che resta senza attuazione nello strumento, cioè proprio dove la regola dice che deve stare. Non è emersa nessuna conversione senza esclusione dopo il 07/10, perché converti-fonti.py esclude da sé e le cache sono più vecchie; la falla era latente. Il secondo difetto è che test-documenti-personali.py prova il pacchetto nel template e non la copia istanziata nel progetto, quindi niente segnala una copia senza --esclusi finché chiudi non chiama --autotest. Rimedio nel template: nel passo 3 mappare anche i file di codice nella radice di un pacchetto, oppure spostarli in <pacchetto>/tools/ con una rinomina registrata; elencare nell'esito dell'allineamento le copie in tools/ senza origine riconosciuta; fare verificare a test-documenti-personali.py, in ogni progetto che abbia tools/doc-ingest.py, che l'opzione --esclusi esista. Poi riallineare tutti i progetti e fondere a mano la copia di spanish-learning.

## L-008 - 2026-10-29 - Il controllo Codex deve verificare anche AGENTS.md

Il progetto aveva wrapper Codex allineati e controllo verde, ma mancava AGENTS.md nella radice: la sessione non riceveva automaticamente il rinvio a CLAUDE.md. Un controllo di adattatori non verifica l'intera catena di avvio. Il modello era già distribuito sotto .claude/templates/AGENTS.md, ma la passata ordinaria non lo mappava alla radice.

La correzione deve stare a monte: controllare il ponte nei progetti del sistema, creare il solo file mancante dal modello senza sovrascrivere una personalizzazione, includerlo nel normale report di allineamento e nel perimetro ammesso da allinea-tutti. Non adottare Codex nei progetti che non lo usano. Le regressioni devono partire da wrapper già corretti, rimuovere soltanto il ponte e verificare check rosso senza scritture; devono inoltre esercitare la passata, un ponte personalizzato e un progetto solo Claude.

Correzione preparata nel template il29/10/2026 in sync-codex-skills.py, allinea-dal-template.py, allinea-tutti.ps1 e tests/test_codex_bridge.py. Otto prove positive; su copie isolate rimettere il difetto nel generatore causa tre fallimenti e toglierlo dalla passata ne causa due. Impronte dei sorgenti reali invariate dalla prova di mutazione. Il progetto riceve subito AGENTS dal modello; la distribuzione agli altri segue commit manuale e passata ufficiale, senza falsificare il marcatore di allineamento.

## L-009 - 2026-10-30 - Gli adattatori generati devono rispettare i controlli del progetto

Una skill esterna in inglese viene copiata verbatim nel livello canonico ed esclusa dai correttori tipografici, ma la sua descrizione può comparire anche nel wrapper Codex generato. Nel progetto il trattino em della descrizione ISO27001 rendeva rosso fix-dashes, pur con wrapper coerente e skill canonica correttamente esclusa. La proprietà da controllare riguarda tutte le superfici prodotte, non solo il file sorgente.

Il template ora normalizza i trattini nella sola descrizione generata, preserva il sorgente e prova entrambe le proprietà. L'installatore GRC registra inoltre le esclusioni dei propri adattatori quando Codex è presente e ripara le esclusioni mancanti anche alla reinstallazione, senza duplicarle né modificare la copia canonica. Le prove coprono installazione ripetuta e conservazione dei terminatori dell'elenco. Non si corregge a mano un wrapper che il generatore riscriverebbe.

## L-010 - 2026-10-30 - Una fixture negata dalla sandbox non misura il comportamento

Un autotest terminava con PermissionError prima di completare la fixture temporanea nella sandbox Windows. Il risultato non misurava il comportamento del guard-rail e non provava un difetto funzionale del controllo. Eseguito nell'ambiente consentito, con approvazione del runtime, conclude22 casi con0 errori. Le prove su copie temporanee dell'allineatore avevano incontrato lo stesso vincolo.

Si distingue esecuzione impedita dall'ambiente da prova funzionale fallita. Si conserva comando e punto di arresto e si riesegue nel contesto consentito; niente esclusioni generiche o verde presunto. Un'esecuzione fuori sandbox non ripara o prova la sandbox originaria. Il caso e la prescrizione sono ora nel riferimento della skill prove-che-misurano del template.

## L-011 - 2026-11-16 - Uno stato incerto non annulla le altre proprietà accertate

Un inventario aveva già documentato l'esistenza di un componente; una nota successiva chiedeva soltanto dove fosse stato riposto. Il recap ha presentato quel componente come non disponibile. Nello stesso giro ha richiamato un lotto escluso definitivamente, come se fosse ancora un'opportunità futura. Entrambe le conclusioni richiedevano una correzione del proprietario, pur essendo le evidenze già su disco.

La proprietà incerta non si propaga alle proprietà già accertate: possesso, ubicazione, salute, assegnazione e montaggio sono campi distinti. Un componente censito ma non localizzato non diventa inesistente o da acquistare. Una decisione di esclusione definitiva non torna in un recap di possibilità, salvo nuova istruzione esplicita del proprietario. Prima di consigliare acquisti o trasferimenti si riscontra il campo preciso su cui poggia la proposta.

Il principio si applica anche a documenti acquisiti ma non letti, servizi installati ma non verificati e prove disponibili ma non rieseguite. Non duplica la prescrizione di cercare i fatti: precisa quale conclusione è lecita una volta trovate evidenze riferite ad attributi diversi.

## L-012 - 2026-11-16 - Un carattere di controllo non ne dimostra la causa

Il controllo dei caratteri non stampabili segnalava otto U+0000 in due report hardware importati e spiegava che nascevano da una barra rovesciata interpretata come escape. La lettura delle righe reali mostra invece campi DriveLetter senza lettera nelle tabelle PowerShell delle partizioni. Il rilevatore aveva misurato correttamente i byte, ma il messaggio dichiarava una causa che non aveva verificato.

Una diagnostica distingue rilevamento e attribuzione: un carattere di controllo può essere un errore di scrittura oppure appartenere alla fonte importata. Il controllo resta bloccante e non esclude intere cartelle per ottenere verde. Prima di correggere una fonte se ne conserva una copia byte per byte con SHA-256; se serve una copia testuale leggibile, i caratteri si rappresentano esplicitamente e la trasformazione si verifica invertendola contro l'originale.

Nel caso reale sono stati archiviati i due originali, resi visibili quattro NUL per copia come sequenza letterale e verificata l'identità della ricostruzione. Nessun byte originale perduto, nessuna guardia allentata. La correzione generalizzabile nel template riguarda il messaggio causale, non una nuova eccezione al controllo.

## L-013 - 2026-11-18 - Il verde dei controlli non prova la chiusura della consegna

Un controllo completo di chiusura terminava con «Controlli verdi», ma la chiusura reale si fermava prima di mettere file in stage: il presidio che separa l'allineamento dal lavoro applicativo era chiamato soltanto dopo il ritorno di SoloControlli. La verifica aveva provato i correttori, non l'ammissibilità della milestone. La riproduzione in sola lettura è: eseguire SoloControlli e poi verifica-milestone.py sullo stesso albero con una consegna in sospeso; nel caso del18/11 il primo usciva0 e il secondo1. Stage e HEAD sono rimasti invariati.

La consegna aveva inoltre usato allinea-dal-template.py --applica in modo puntuale: il rapporto originale e il presidio locale erano aggiornati, il registro centrale letto da chiudi-allineamento era rimasto alla passata precedente. La sua anteprima intercettava5 dei12 file consegnati;7 restavano fuori. Rilanciare direttamente la chiusura dal template non avrebbe chiuso la consegna. Un rapporto di nessuna differenza, preso dopo l'applicazione, non ricostruisce quali file sono stati scritti: occorre conservare il rapporto dell'applicazione.

Rimedio applicato al caso: conservati i rapporti originali di applicazione e verifica, ricostruita la corsa mancante copiandoli senza cambiarne gli esiti e verificando le impronte dei12 file; registrazione corrente attraverso allinea-tutti limitato al progetto; anteprima chiudi-allineamento prima della proposta manuale. Nessuna cancellazione del presidio locale e nessun commit eseguito dall'agente.

Da recepire nel template: il preflight deve esercitare anche verifica-milestone prima del verde, conservando la seconda verifica dopo la conferma umana; il percorso di applicazione puntuale deve chiarire e garantire come venga registrata la relativa consegna per chiudi-allineamento. La regressione deve verificare esito nonzero e stage/HEAD invariati con consegna attiva, e l'anteprima deve includere tutti i file del rapporto applicato lasciando fuori il lavoro applicativo. Registrazione e prova non equivalgono ad attuazione: la correzione del preflight è ancora aperta, non segnare la lezione recepita prima di averla applicata e verificata.

## L-014 - 2026-12-22 - Una ripresa che salta passi deve dirlo

Il 22/12/2026 una sessione ha eseguito la skill riprendi senza il controllo delle schede, senza quello delle fonti a monte e senza leggere la cronologia del file di ripresa, e il recap non lo diceva: il proprietario se n'è accorto dai pezzi mancanti. La procedura è un testo lungo e niente ne verifica i passi. Proposta: un solo comando che esegue tutti i controlli di ripresa e stampa un esito per ciascuno, compresi quelli saltati e il design system del progetto, da riportare nel recap.

## L-015 - 2026-12-22 - La rimappatura delle ancore deve scendere nelle sottocartelle

Dopo la riscrittura della storia di dicembre 2026 le ancore delle schede sono state riportate sui commit nuovi in context/, ma non in context/diagrams/ né nella tabella di memory/index.md. Due schede puntavano a un commit inesistente e chiudi si fermava due settimane dopo, su un lavoro che non c'entrava. La rimappatura va fatta su tutti i file che citano un hash e verificata con verifica-schede.py nello stesso giro.

## L-016 - 2026-12-22 - AGENTS.md del template ferma chiudi nei progetti senza instradamento

Il modello AGENTS.md nomina .claude/instradamento-modelli.json, che è facoltativo. Nei progetti che non lo hanno lint-doc-references.py lo segnala come riferimento da correggere e chiudi si ferma. Qui è stato aggiunto il marcatore ref-assente alla riga, registrato in allineamento-risolti.json: va messo nel modello, così la variante locale sparisce.

## L-017 - 2026-12-22 - Il marcatore di consegna resta attivo dopo il commit se un file consegnato viene ritoccato

Il 22/12/2026 la passata era già committata per intero, ma il marcatore allineamento-in-sospeso.json in .git elenca i file per nome: una modifica successiva e legittima ad AGENTS.md lo ha fatto sembrare ancora in attesa e verifica-milestone fermava chiudi. Proposta: registrare l'impronta di ogni file consegnato e considerare conclusa la voce quando HEAD contiene quel contenuto. Inoltre chiudi -SoloControlli dovrebbe eseguire anche verifica-milestone, perché dice «Controlli verdi» su un albero che poi rifiuta (stesso buco di L-013).

## L-018 - 2026-12-23 - Il confronto comincia da ciò che si possiede già

Il 22 e 23/12/2026, dovendo ridurre il costo di una macchina, l'agente ha scartato presto l'uso ridotto di quella esistente e ha proposto in successione tre apparati da comprare, passando da un tipo di componente a un altro senza spiegare il perché. Il proprietario ha chiesto più volte come si fosse arrivati lì, e la soluzione preferita è risultata la macchina già posseduta, accesa a orario. Proposta: in uno studio di sostituzione la prima riga della tabella è sempre ciò che c'è già, anche usato meno; i vincoli che escludono candidati, come velocità e tetto di spesa, si chiedono prima di confrontare prodotti; una proposta che cambia tipo di componente dichiara la catena di esclusioni che porta lì.

## L-019 - 2026-12-23 - Gli orari di macchine dipendenti si confrontano fra loro

Il 23/12/2026 è stato proposto un orario di accensione per il firewall calcolandone soltanto il costo. Una decisione di tre mesi prima teneva acceso il NAS due notti a settimana oltre lo spegnimento del firewall da cui dipende per essere raggiunto. Nessun controllo lo segnalava e la discrepanza è emersa rileggendo tutte le decisioni per il quadro d'insieme. Proposta: quando si fissa una finestra di accensione o di manutenzione si cercano nella memoria le finestre già decise per le macchine che ne dipendono, e si scrivono nella stessa tabella.
