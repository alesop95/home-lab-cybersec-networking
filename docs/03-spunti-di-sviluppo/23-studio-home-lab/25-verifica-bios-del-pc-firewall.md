# Verificare il BIOS del PC firewall

Ritorno allo [studio](README.md). Procedura del 23/12/2026, da eseguire dal proprietario. Dice se il PC con OPNsense può accendersi da solo la mattina e, nella stessa occasione, quale hardware contiene. I costi dell'accensione a orario sono in [Quanto costa il PC firewall acceso a orario](24-costi-del-pc-firewall-a-orario.md).

## Che cosa serve

Il PC firewall, un monitor, una tastiera via cavo e un telefono per le foto. Non serve la rete e di solito non serve aprire il PC.

## I passi

| Passo | Che cosa fare | Che cosa si deve ottenere |
|---|---|---|
| 1 | collegare monitor e tastiera, poi accendere premendo subito Canc più volte; se parte OPNsense, spegnerlo dal suo menu e riprovare con F2 | la schermata del BIOS |
| 2 | fotografare la prima schermata | modello della scheda madre, processore, quantità di RAM |
| 3 | se la schermata è semplificata, passare alla modalità avanzata con il tasto indicato a video, spesso F7 o F2 | i menu completi |
| 4 | cercare nei menu Advanced, Power, APM o ACPI la sveglia: RTC Alarm, Power On By RTC, Resume By Alarm, Wake Up Event | foto della voce, se c'è |
| 5 | cercare negli stessi menu l'accensione al ritorno della corrente: Restore AC Power Loss, Restore on AC Power Loss, AC Back | foto della voce, se c'è |
| 6 | cercare i dati della RAM, spesso nella pagina principale o in quella della memoria | DDR3 o DDR4, numero di moduli |
| 7 | uscire senza salvare: Discard changes, oppure Exit without saving | nessuna impostazione cambiata |

I nomi delle voci cambiano da una scheda madre all'altra. Se non si trova niente basta la foto del passo 2: con il modello si cerca il manuale.

## Che cosa si decide con il risultato

```mermaid
flowchart TB
  B[Foto del BIOS] --> S{Ha la sveglia?}
  S -->|sì| R[Sveglia del BIOS, nessun acquisto]
  S -->|no| A{Si accende quando torna la corrente?}
  A -->|sì| T[Timer digitale da presa]
  A -->|no| M[Pulsante ogni mattina, oppure Omada di riserva]
  R --> P[Prova: spento, poi acceso da solo dopo pochi minuti]
  T --> P
  P --> C[PC con OPNsense confermato come firewall]
```

## Che cosa chiude questa verifica

| Questione aperta | Che cosa la chiude |
|---|---|
| Il PC firewall si accende da solo? | passi 4 e 5, poi la prova |
| Quale scheda madre, processore e RAM ha? | passi 2 e 6 |
| La sua RAM potrebbe servire al NAS, a cui mancano 8 GB? | passo 6: solo se è DDR4. Toglierla lascerebbe però il firewall senza memoria, quindi vale soltanto se il PC non resta il firewall |
| Serve comprare un firewall? | no, se la prova riesce e la velocità basta |

Restano fuori, e si provano dopo, la velocità oltre 1 Gbps e il consumo reale in watt.
