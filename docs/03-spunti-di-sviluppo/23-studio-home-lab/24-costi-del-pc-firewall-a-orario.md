# Quanto costa il PC firewall acceso a orario

Ritorno allo [studio](README.md). Conti del 23/12/2026 per il PC con OPNsense acceso dalle 7 alle 24 e spento di notte. Il risultato è 58-64 euro l'anno di corrente, contro 81-89 euro se resta sempre acceso.

## Da dove parte il conto

| Dato | Valore | Da dove viene |
|---|---|---|
| Potenza assorbita | 38 W costanti | stima dai componenti, non misurata |
| Ore accese | 17 al giorno, dalle 7 alle 24 | scelta da provare |
| Prezzo dell'energia per fascia | F1 0,13617, F2 0,15079, F3 0,13129 euro/kWh | medie del prezzo all'ingrosso, da gennaio ad agosto 2026 |
| Perdite di rete | 10% in più sul prezzo dell'energia | motore delle bollette |
| Dispacciamento | 0,02163 euro/kWh | media degli stessi mesi |
| Trasporto e oneri | 0,04788 euro/kWh | ultimo trimestre noto al motore |
| Accisa | 0,0227 euro/kWh | non dovuta con tariffa residente entro 150 kWh al mese e 3 kW |
| IVA | 10% | motore delle bollette |

Le quote fisse della bolletta non entrano nel conto, perché si pagano uguali con il PC acceso o spento.

## I conti, passo per passo

Il primo passo è l'energia: 38 W per 17 ore al giorno per 365 giorni, diviso 1000, fa 235,8 kWh l'anno. Le ore si distribuiscono così fra le fasce.

| Fascia | Ore a settimana | kWh all'anno | Prezzo con perdite, euro/kWh | Energia, euro |
|---|---|---|---|---|
| F1, giorni feriali dalle 8 alle 19 | 55 | 109,0 | 0,14979 | 16,32 |
| F2, feriali 7-8 e 19-23, sabato 7-23 | 41 | 81,2 | 0,16586 | 13,47 |
| F3, notti e domenica | 23 | 45,6 | 0,14442 | 6,58 |
| Totale | 119 | 235,8 | | 36,38 |

Il secondo passo aggiunge le altre voci che crescono con i kWh, poi l'IVA.

| Voce | Tariffa residente, euro | Tariffa non residente, euro |
|---|---|---|
| Energia | 36,38 | 36,38 |
| Dispacciamento, 235,8 x 0,02163 | 5,10 | 5,10 |
| Trasporto e oneri, 235,8 x 0,04788 | 11,29 | 11,29 |
| Accisa, 235,8 x 0,0227 | 0 | 5,35 |
| Somma senza IVA | 52,77 | 58,12 |
| IVA 10% | 5,28 | 5,81 |
| Totale all'anno | 58,05 | 63,94 |

Al mese sono circa 4,84-5,33 euro. I totali vengono dal motore delle bollette, che supera le proprie verifiche; le singole righe rifatte a mano possono scostarsi di un centesimo per gli arrotondamenti.

## Quanto cambia con l'orario

| Orario | kWh all'anno | Costo all'anno | Risparmio |
|---|---|---|---|
| Sempre acceso | 332,9 | 80,90-89,21 euro | nessuno |
| Dalle 7 alle 24 | 235,8 | 58,05-63,94 euro | 22,85-25,27 euro |
| Dalle 17 alle 24 | 97,1 | 24,18-26,61 euro | 56,72-62,60 euro |

## Quanto cambia con i watt veri

Il costo cresce in proporzione ai watt: con questo orario ogni watt vale 1,53-1,68 euro l'anno.

| Watt medi | Dalle 7 alle 24 | Sempre acceso |
|---|---|---|
| 20 | 30,55-33,65 euro | 42,58-46,95 euro |
| 25 | 38,19-42,07 euro | 53,22-58,69 euro |
| 30 | 45,83-50,48 euro | 63,87-70,43 euro |
| 38, stima usata qui | 58,05-63,94 euro | 80,90-89,21 euro |
| 44, stima più alta | 67,21-74,03 euro | 93,67-103,30 euro |

## Confronto con l'Omada ER707-M2

| | PC firewall dalle 7 alle 24 | Omada sempre acceso |
|---|---|---|
| Spesa iniziale | nessuna | circa 188 euro, più spedizione |
| Corrente all'anno | 58,05-63,94 euro | 15,12-16,67 euro, al massimo dichiarato di 7,1 W |
| Totale dopo 3 anni | 174-192 euro | 233-238 euro |
| Totale dopo 5 anni | 290-320 euro | 264-271 euro |

L'Omada costa 43-47 euro in meno l'anno di corrente, quindi recupera i suoi 188 euro in 4,0-4,4 anni. Fino ad allora il PC firewall costa meno.

## Che cosa il conto non comprende

I 38 W sono una stima e il numero vero può essere diverso. Le feste infrasettimanali sono contate come giorni feriali. Un PC spento ma collegato alla presa assorbe ancora qualcosa: ogni watt nelle 7 ore notturne costa circa 0,60-0,67 euro l'anno. I prezzi dell'energia coprono otto mesi del 2026 e cambieranno.

## Come si accende da solo la mattina

Lo spegnimento si programma in OPNsense, con un comando che tolga davvero l'alimentazione e non si limiti a fermare il sistema. Per l'accensione la sveglia del BIOS è una delle strade, non la sola.

| Strada | Che cosa serve | Costo |
|---|---|---|
| Sveglia del BIOS | la voce di accensione a orario, spesso chiamata RTC Alarm | nessuno |
| Presa con timer | la voce del BIOS che accende il PC quando torna la corrente, spesso chiamata Restore AC Power Loss | una presa con timer |
| Pulsante | niente | nessuno, ma va premuto ogni mattina |

Con la presa a timer l'ordine conta: prima OPNsense si spegne, per esempio a mezzanotte, e solo dopo la presa stacca, per esempio alle 0:30. La mattina la presa ridà corrente e il PC parte. Alla presa va collegato soltanto il PC firewall. Staccando la corrente sparisce anche il consumo da spento.

La scheda madre del PC non è ancora stata identificata, quindi nessuna delle due voci del BIOS è verificata. Finché non lo sono, l'accensione automatica resta possibile ma non confermata. La procedura è in [Verificare il BIOS del PC firewall](25-verifica-bios-del-pc-firewall.md).

## Che cosa si ferma di notte

Con il firewall spento restano senza Internet switch, access point, PC, NAS e server, e si fermano la VPN e il passaggio fra le VLAN. Restano attivi il modem, la sua Wi-Fi e la PS5. Il server è previsto sempre acceso: di notte continuerebbe a funzionare senza rete verso l'esterno.

Gli orari vanno accordati con il NAS, che è previsto acceso dalle 7:30 alle 23:30 e, il venerdì e il sabato, fino alle 2:30: in quelle due notti resterebbe irraggiungibile dalle altre reti dopo la mezzanotte.
