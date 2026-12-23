---
covers-paths: ["docs/03-spunti-di-sviluppo/23-studio-home-lab/22-alternative-cloud-al-firewall-fisico.md"]
last-verified-commit: c5755f1
---

# Refactor 13 - Prima la funzione, poi la macchina

Scheda del 22/12/2026. Ritorno al [racconto](studio-didattico-master.md). Dettagli nello [studio 22](../../docs/03-spunti-di-sviluppo/23-studio-home-lab/22-alternative-cloud-al-firewall-fisico.md).

## Com'era e perché era fragile

Il progetto dava per scontato un PC con OPNsense sempre acceso. La sua scheda ne stimava il costo così: «27,36 kWh × 0,112 €/kWh ≈ 3,06 €/mese». I kWh erano plausibili, ma il prezzo era quello all'ingrosso, senza trasporto, oneri e imposte. Con la bolletta intera sono circa 7 euro al mese, spesi per una macchina a cui non era collegato nulla.

## Il salto e perché è meglio

Si è scomposto il firewall nelle sue funzioni e ci si è chiesti, per ciascuna, chi può svolgerla e se oggi serve. Filtro dei nomi e accesso remoto stanno nel cloud gratuito; il blocco degli ingressi lo fa già il Seven; solo la separazione fra VLAN chiede un apparato in casa, e serve quando ci sarà lo switch.

La stessa scomposizione ha corretto la prima proposta. Client Cloudflare e Tailscale andavano bene presi uno per volta, ma su un telefono non possono essere attivi insieme. Le funzioni si verificano anche in combinazione, sul dispositivo che le ospita.

## Aggiornamento del 23/12/2026: ciò che si ha già resta nel confronto

Lo studio aveva scartato presto l'accensione a orario e aveva cercato un apparato da comprare. Rimessi nella stessa tabella il PC esistente e l'alternativa, con lo stesso motore di calcolo, il PC acceso dalle 7 alle 24 costa 58-64 euro l'anno e l'Omada ne costa 188 all'acquisto e 15-17 l'anno: la spesa iniziale si recupera in circa quattro anni. La soluzione già posseduta è anche la più completa, al prezzo di una rete ferma di notte. I conti sono nel [documento dei costi](../../docs/03-spunti-di-sviluppo/23-studio-home-lab/24-costi-del-pc-firewall-a-orario.md).
